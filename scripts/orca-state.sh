#!/bin/bash
# Orcaの状態（設定、automations、botなど）をGoogle Driveにバックアップし、別のPCで復元する。
#
#   scripts/orca-state.sh backup           バックアップを1つ作る（Orcaの起動中でもよい）
#   scripts/orca-state.sh restore [<dir>]  最新（または指定した）バックアップを復元する
#
# Orcaの設定本体はprofile-state.dbというSQLiteに入っており、書き出しや読み込みのCLIが無い。
# そこでDBそのものをコピーする。Orcaの内部形式に頼る非公式なやり方なので、Orcaのバージョンが
# 大きく変わると復元できない可能性がある。
#
# バックアップ先はGoogle Drive for desktopの同期フォルダにする。そのパスには会社のメールアドレスが
# 含まれるので、ここには書かずに~/Library/CloudStorage/GoogleDrive-*から探す。
# 見つからない場合や別の場所に置きたい場合は、ORCA_BACKUP_DIRで指定する。
#
# ログイン情報（Orcaアカウント、Slackなどとの連携、エージェントのアカウント）はDBとは別のファイルに
# 暗号化され、Keychainに紐づいているので対象にしない。新しいPCではログインし直す。

set -eu

ORCA_SUPPORT="$HOME/Library/Application Support/orca"
ORCA_APP="/Applications/Orca.app"
KEEP=10

die() {
  printf "Error: %s\n" "$1" >&2
  exit 1
}

profile_dir() {
  local index="$ORCA_SUPPORT/orca-profile-index.json" id
  [ -f "$index" ] || die "Orca has never been started on this machine. Start Orca once, sign in, then quit it."
  id=$(jq -r '.activeProfileId' "$index")
  printf "%s\n" "$ORCA_SUPPORT/profiles/$id"
}

backup_root() {
  if [ -n "${ORCA_BACKUP_DIR:-}" ]; then
    printf "%s\n" "$ORCA_BACKUP_DIR"
    return
  fi
  local drives=() d name
  for d in "$HOME"/Library/CloudStorage/GoogleDrive-*/; do
    [ -d "$d" ] && drives+=("$d")
  done
  [ "${#drives[@]}" -eq 1 ] || die "Expected exactly one Google Drive account under ~/Library/CloudStorage, found ${#drives[@]}. Set ORCA_BACKUP_DIR."
  # 表示名は環境によって「マイドライブ」になるので両方を見る
  for name in "My Drive" "マイドライブ"; do
    if [ -d "${drives[0]}$name" ]; then
      printf "%s\n" "${drives[0]}$name/orca-backup"
      return
    fi
  done
  die "My Drive folder not found in ${drives[0]}. Set ORCA_BACKUP_DIR."
}

orca_version() {
  plutil -extract CFBundleShortVersionString raw "$ORCA_APP/Contents/Info.plist" 2>/dev/null || printf "unknown\n"
}

cmd_backup() {
  local profile db root dest tmp f
  profile=$(profile_dir)
  db="$profile/profile-state.db"
  [ -f "$db" ] || die "$db not found."
  root=$(backup_root)
  dest="$root/$(date +%Y%m%d-%H%M%S)"

  tmp=$(mktemp -d)
  # tmpは関数のローカル変数で終了時には参照できないので、値をこの時点で埋め込む
  trap "rm -rf '$tmp'" EXIT

  # Orcaの起動中でも壊れていないコピーを取るため、ファイルのコピーではなくSQLiteのbackupを使う。
  # -readonlyで開くと、WALの共有メモリファイル（-shm）が無いときに開けないので通常どおり開く
  sqlite3 "$db" ".backup '$tmp/profile-state.db'"
  [ "$(sqlite3 "$tmp/profile-state.db" 'PRAGMA integrity_check')" = "ok" ] || die "Integrity check failed for the copied database."

  tar -C "$HOME/.orca" -czf "$tmp/bots.tar.gz" bots
  if [ -d "$ORCA_SUPPORT/bot-memory-history" ]; then
    tar -C "$ORCA_SUPPORT" -czf "$tmp/bot-memory-history.tar.gz" bot-memory-history
  fi
  orca_version >"$tmp/orca-version.txt"

  # 書きかけのファイルが同期されないよう、手元で揃えてからまとめて置く。
  # 検査でDBを開いたときにできる-wal・-shmは要らないので、置くファイルを明示する
  mkdir -p "$dest"
  for f in profile-state.db bots.tar.gz bot-memory-history.tar.gz orca-version.txt; do
    if [ -f "$tmp/$f" ]; then
      cp "$tmp/$f" "$dest/"
    fi
  done
  printf "Backed up to %s\n" "$dest"

  ls -1d "$root"/2*/ 2>/dev/null | sort -r | tail -n +$((KEEP + 1)) | while read -r old; do
    rm -rf "$old"
    printf "Removed old backup %s\n" "$old"
  done
}

cmd_restore() {
  local src="${1:-}" profile db root stamp backup_version current_version f
  if [ -z "$src" ]; then
    root=$(backup_root)
    src=$(ls -1d "$root"/2*/ 2>/dev/null | sort | tail -n 1)
    [ -n "$src" ] || die "No backups found in $root."
  fi
  src="${src%/}"
  [ -f "$src/profile-state.db" ] || die "$src/profile-state.db not found."

  profile=$(profile_dir)
  db="$profile/profile-state.db"

  # 起動中のOrcaがDBを開いていると、置き換えても上書きされるか壊れる
  if pgrep -f "^$ORCA_APP/Contents/MacOS/Orca" >/dev/null || lsof "$db" >/dev/null 2>&1; then
    die "Quit Orca before restoring."
  fi

  backup_version=$(cat "$src/orca-version.txt" 2>/dev/null || printf "unknown\n")
  current_version=$(orca_version)
  if [ "$backup_version" != "unknown" ] && [ "$current_version" != "unknown" ] &&
    [ "$(printf "%s\n%s\n" "$backup_version" "$current_version" | sort -V | head -n 1)" != "$backup_version" ]; then
    die "The backup is from Orca $backup_version but Orca $current_version is installed. Update Orca first."
  fi

  printf "Restoring %s (Orca %s) into Orca %s...\n" "$src" "$backup_version" "$current_version"
  stamp=$(date +%Y%m%d-%H%M%S)

  # 今の状態は消さずに.pre-restore.<日時>として残す。古いWALが残ると復元したDBに適用されてしまうので一緒に退避する
  for f in "$db" "$db-wal" "$db-shm"; do
    [ -e "$f" ] && mv "$f" "$f.pre-restore.$stamp"
  done
  cp "$src/profile-state.db" "$db"

  mkdir -p "$HOME/.orca"
  [ -e "$HOME/.orca/bots" ] && mv "$HOME/.orca/bots" "$HOME/.orca/bots.pre-restore.$stamp"
  tar -C "$HOME/.orca" -xzf "$src/bots.tar.gz"

  if [ -f "$src/bot-memory-history.tar.gz" ]; then
    [ -e "$ORCA_SUPPORT/bot-memory-history" ] && mv "$ORCA_SUPPORT/bot-memory-history" "$ORCA_SUPPORT/bot-memory-history.pre-restore.$stamp"
    tar -C "$ORCA_SUPPORT" -xzf "$src/bot-memory-history.tar.gz"
  fi

  printf "Restored. Start Orca, then sign in again to connectors and agent accounts.\n"
  printf "Repositories must be cloned to the same paths as on the original machine.\n"
}

case "${1:-}" in
  backup) cmd_backup ;;
  restore) shift; cmd_restore "${1:-}" ;;
  *) die "Usage: $0 backup | restore [<backup dir>]" ;;
esac
