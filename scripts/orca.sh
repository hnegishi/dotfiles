#!/bin/bash
# Orcaのskillとpluginを入れる。
#
# Orcaの設定本体（テーマやエージェントの既定値、automations、botsなど）はdotfilesでは管理しない。
# どれもprofile-state.dbというSQLiteに保存されており、書き出しや読み込みのCLIも無いためである。
#
# skillはOrcaに同梱された版を~/.agents/skillsに置き、検出したエージェント（Claude Codeなど）の
# skillsフォルダにリンクする。ネットワークもOrcaの起動も要らない。
#
# pluginのうちテーマ2つはOrcaに同梱されているので、公式のcatalogから入れたものだけをここで入れる。
# plugin installは起動中のOrcaに対して行うので、Orcaが起動していなければスキップする。
# 同じ版が入っていれば何も変わらないので、何度実行してもよい。

set -eu

GREEN='\033[0;32m'
NC='\033[0m'

printf "Installing Orca skills...\n"
orca skills install --skill orca-cli --skill orca-computer-use --skill orchestration

if [ "$(orca status --json 2>/dev/null | jq -r '.result.runtime.reachable // false')" = "true" ]; then
  printf "Installing Orca plugins...\n"
  for plugin in stablyai.orca-material-icons; do
    orca plugin install "$plugin" >/dev/null
    printf "  %s\n" "$plugin"
  done
else
  printf "Orca is not running, so plugins were skipped. Start Orca and run 'make orca' again.\n"
fi

printf "${GREEN}Orca setup complete.${NC}\n"
