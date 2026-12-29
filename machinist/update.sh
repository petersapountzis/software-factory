#!/bin/bash
# Run from the repository to stage an update, or from start.command to activate.
set -euo pipefail
umask 077
root=${FACTORY_HOME:-"$HOME/Library/Application Support/Machinist"}
bin="$HOME/.local/bin/machinist"
pending="$bin.pending"
[[ -x "$bin" && ! -L "$bin" ]] || { echo "Expected a regular executable at $bin" >&2; exit 1; }
cd "$root"
[[ -s .machinist/tickets.db && -s config.yaml && -s runner.yaml ]] || exit 1
case "$1" in
  stage)
    tmp=$(mktemp -d "$HOME/.local/bin/.machinist-update.XXXXXXXX")
    trap 'rm -f "$tmp/machinist"; rmdir "$tmp"' EXIT
    cp "$bin" "$tmp/machinist"
    args=()
    if [[ -n ${VERSION:-} ]]; then args=(--version "$VERSION"); else args=(--channel stable); fi
    "$tmp/machinist" update "${args[@]}"
    version=$("$tmp/machinist" version)
    [[ "$version" == v* ]] || exit 1
    if [[ "$version" == "$("$bin" version)" ]]; then
      echo "Already installed: $version"
      rm -f "$pending"
      exit 0
    fi
    mv -f "$tmp/machinist" "$pending"
    echo "Staged $version. After jobs finish, stop Machinist and run task up."
    ;;
  activate)
    [[ -f "$pending" && ! -L "$pending" ]] || exit 0
    if pgrep -x machinist >/dev/null; then
      echo "Stop all Machinist processes before upgrading." >&2
      exit 1
    fi
    grep -Eq '^[[:space:]]*database:[[:space:]]*\.machinist/tickets\.db[[:space:]]*$' config.yaml ||
      { echo "Only the default local SQLite database is supported." >&2; exit 1; }
    backup=$(mktemp -d "../Machinist-backup-$(date +%Y%m%d-%H%M%S).XXXXXXXX")
    echo "Saving previous binary and installation in $(cd "$backup" && pwd)"
    cp -p "$bin" "$backup/machinist"
    cp -Rp . "$backup/home"
    db="$backup/home/.machinist/tickets.db"
    [[ $(sqlite3 "$db" 'PRAGMA integrity_check;') == ok ]] || exit 1
    "$pending" factory validate
    "$pending" version
    mv -f "$pending" "$bin"
    ;;
  *) exit 2 ;;
esac
