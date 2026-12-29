#!/bin/bash
set -eu
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"

# Also detect orphaned runners from earlier launcher versions.
for pid in $(pgrep -x machinist || true); do
  if [[ "$(ps -p "$pid" -o command= || true)" == *"machinist runner start" ]] &&
     lsof -a -p "$pid" -d cwd -Fn | grep -Fxq "n$(pwd -P)"; then
    echo "Machinist runner $pid is already running here. Stop it before restarting." >&2
    exit 1
  fi
done

# Keep personal tokens out of both processes when the control plane issues tokens.
unset GH_TOKEN GITHUB_TOKEN
auth_mode=$(ruby -ryaml -e '
  github = YAML.safe_load(File.read("config.yaml")).fetch("github")
  puts github.key?("app") ? "app" : "cli"
')
if [[ "$auth_mode" == cli ]]; then
  GH_TOKEN=$(gh auth token -h github.com)
  export GH_TOKEN
  gh api user --silent
fi

if [[ -f "$HOME/.local/bin/machinist.pending" ]]; then
  FACTORY_HOME="$PWD" bash ./update.sh activate
fi

server=
runner=
cleanup() {
  trap - EXIT INT TERM HUP
  for pid in "$runner" "$server"; do
    if [[ -n "$pid" ]]; then
      kill -TERM "$pid" 2>/dev/null || true
      wait "$pid" 2>/dev/null || true
    fi
  done
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
machinist start &
server=$!
sleep 2
kill -0 "$server"
machinist runner start &
runner=$!
# macOS Bash lacks wait -n. Stop the other child if either exits.
while kill -0 "$server" 2>/dev/null && kill -0 "$runner" 2>/dev/null; do
  sleep 2
done
echo "Machinist server or runner exited. Shutting down." >&2
exit 1
