#!/bin/sh
set -eu
MACHINIST_DIR=$(mktemp -d)
export MACHINIST_DIR
trap 'rm -rf "$MACHINIST_DIR"' EXIT
export PATH="$MACHINIST_DIR:$PATH"
printf '%s\n' '#!/bin/sh' 'jq -er .verdict "$MACHINIST_DIR/review.json"' > "$MACHINIST_DIR/machinist"
chmod +x "$MACHINIST_DIR/machinist"
gate=machinist/factory/scripts/require-acceptance.sh
for verdict in revision_needed human_decision_needed; do
  echo "{\"verdict\":\"$verdict\",\"summary\":\"Blocked\",\"findings\":[{\"file\":\"a.go\",\"line\":12,\"text\":\"Missing test\"}]}" > "$MACHINIST_DIR/review.json"
  if sh "$gate" > "$MACHINIST_DIR/log"; then exit 1; fi
  grep -q 'a.go:12  Missing test' "$MACHINIST_DIR/log"
done
echo '{"verdict":"accepted"}' > "$MACHINIST_DIR/review.json"
sh "$gate"
echo '{}' > "$MACHINIST_DIR/review.json"
if sh "$gate"; then exit 1; fi
