#!/bin/bash
# apps/claude/mcp.jsonに書いたMCPサーバー定義を、Claude Codeのユーザースコープに登録する。
#
# ユーザースコープの定義は~/.claude.jsonに保存されるが、このファイルはdotfilesで直接は管理しない。
# Claude Codeが起動のたびに書き換える状態ファイルであり、アカウント情報や各プロジェクトの履歴も
# 含まれているため、シンボリックリンクにすると差分が絶えず生じる。
# そこで定義だけをmcp.jsonに置き、`claude mcp add-json`で~/.claude.jsonに反映する。
#
# 実行するたびに同名のサーバーを削除してから登録し直すので、何度実行しても結果は同じになる。
#
# SlackのMCP（mcp.slack.com）とGoogle DriveのMCP（drivemcp.googleapis.com）は、ここでは登録できない。
# どちらも動的クライアント登録に対応しておらず、Claude Code単体ではOAuthのクライアントIDを取得できないためである。
# Slackはclaude.ai側で登録済みのコネクタを使う。
#
# あわせて、GitHubで公開されているskillを`gh skill install`でユーザースコープに入れる。
# SKILL.mdをdotfilesに複製せず配布元から取得するので、`gh skill update`で更新を追える。
# `--force`で既存のものを上書きするので、すでに入っていても失敗しない（その時点の最新版になる）。

set -eu

# 初回のmake installでは、直前に入れたclaudeの場所がまだPATHに無いため、ここで通す
export PATH="$HOME/.local/bin:$PATH"

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
DOT_DIRECTORY=$(cd "$SCRIPT_DIR/.." && pwd)
MCP_FILE="$DOT_DIRECTORY/apps/claude/mcp.json"

GREEN='\033[0;32m'
NC='\033[0m'

printf "Registering user-scope MCP servers from %s...\n" "$MCP_FILE"

for name in $(jq -r '.mcpServers | keys[]' "$MCP_FILE"); do
  json=$(jq -c --arg n "$name" '.mcpServers[$n]' "$MCP_FILE")
  claude mcp remove -s user "$name" >/dev/null 2>&1 || true
  claude mcp add-json -s user "$name" "$json" >/dev/null
  printf "  %s\n" "$name"
done

printf "${GREEN}MCP servers registered. Run 'claude mcp list' to check auth status.${NC}\n"

printf "Installing user-scope skills via gh skill...\n"

# <リポジトリ> <リポジトリ内のskillのパス>
# パスで指定すると、cli/cliのような大きいリポジトリでもツリー全体を探索せずに済む
while read -r repo path; do
  gh skill install "$repo" "$path" --agent claude-code --scope user --force >/dev/null </dev/null
  printf "  %s (%s)\n" "$(basename "$path")" "$repo"
done <<'EOF'
cli/cli skills/gh
github/gh-stack skills/gh-stack
EOF

printf "${GREEN}Skills installed.${NC}\n"
