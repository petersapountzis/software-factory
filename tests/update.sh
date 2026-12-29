#!/bin/bash
set -euo pipefail
HOME=$(mktemp -d)
export HOME
trap 'rm -rf "$HOME"' EXIT
export FACTORY_HOME="$HOME/test factory"
bin="$HOME/.local/bin/machinist"
mkdir -p "$HOME/.local/bin" "$FACTORY_HOME/.machinist"
export PATH="$HOME/.local/bin:$PATH"
printf '#!/bin/sh\nexit 1\n' > "$HOME/.local/bin/pgrep"
printf '#!/bin/sh\necho old\n' > "$bin"
printf '#!/bin/sh\necho v0.7.0\n' > "$bin.pending"
chmod +x "$HOME"/.local/bin/*
echo '  database: .machinist/tickets.db' > "$FACTORY_HOME/config.yaml"
echo runner > "$FACTORY_HOME/runner.yaml"
db="$FACTORY_HOME/.machinist/tickets.db"
echo broken > "$db"
if bash machinist/update.sh activate 2>"$HOME/expected-error"; then exit 1; fi
[[ $("$bin" version) == old ]]
rm "$db"
sqlite3 "$db" 'CREATE TABLE jobs(id); INSERT INTO jobs VALUES (42);'
bash machinist/update.sh activate
[[ $("$bin" version) == v0.7.0 && ! -e "$bin.pending" ]]
for backup in "$HOME"/Machinist-backup-*; do
  if [[ $(sqlite3 "$backup/home/.machinist/tickets.db" 'select id from jobs' 2>/dev/null || true) == 42 ]]; then
    cmp "$backup/home/config.yaml" "$FACTORY_HOME/config.yaml"
    [[ $("$backup/machinist" version) == old ]]
    exit 0
  fi
done
exit 1
