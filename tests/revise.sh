#!/bin/sh
set -eu
export MACHINIST_DIR="$(mktemp -d)"
trap 'rm -rf "$MACHINIST_DIR"' EXIT
export PATH="$MACHINIST_DIR:$PATH"
cat > "$MACHINIST_DIR/machinist" <<'MOCK'
#!/bin/sh
set -eu
cd "$MACHINIST_DIR"
case "$*" in
  verdict) cat review.json ;;
  "agent revise") echo revise >> calls ;;
  "agent review")
    test ! -e review.json
    echo review >> calls
    if [ "$(grep -c review calls)" -eq "$ACCEPT_AT" ]; then
      echo accepted > review.json
    else
      echo revision_needed > review.json
    fi ;;
  *) exit 1 ;;
esac
MOCK
chmod +x "$MACHINIST_DIR/machinist"
for ACCEPT_AT in 0 1 2 3 4; do
  export ACCEPT_AT
  : > "$MACHINIST_DIR/calls"
  expected=accepted
  count=$ACCEPT_AT
  if [ "$count" -gt 3 ]; then count=3; expected=revision_needed; fi
  initial=revision_needed
  if [ "$count" -eq 0 ]; then initial=accepted; fi
  echo "$initial" > "$MACHINIST_DIR/review.json"
  sh machinist/factory/scripts/revise.sh
  test "$(machinist verdict)" = "$expected"
  test "$(grep -c revise "$MACHINIST_DIR/calls")" -eq "$count"
  test "$(grep -c review "$MACHINIST_DIR/calls")" -eq "$count"
done
echo human_decision_needed > "$MACHINIST_DIR/review.json"
: > "$MACHINIST_DIR/calls"
sh machinist/factory/scripts/revise.sh
test ! -s "$MACHINIST_DIR/calls"
