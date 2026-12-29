#!/bin/sh
set -eu
verdict=$(machinist verdict)
case "$verdict" in
  accepted) exit 0 ;;
  human_decision_needed) echo "A product decision is needed before publication." ;;
  revision_needed) echo "Three revisions completed. Review still blocks publication." ;;
  *) echo "Unexpected verdict $verdict" >&2; exit 1 ;;
esac
jq -r '.summary, (.findings[]? | "- \(.file):\(.line)  \(.text)")' "$MACHINIST_DIR/review.json"
exit 1
