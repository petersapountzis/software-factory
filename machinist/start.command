#!/bin/bash
set -eu
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
GH_TOKEN=$(gh auth token)
export GH_TOKEN
machinist start &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
sleep 2
kill -0 "$server"
machinist runner start
