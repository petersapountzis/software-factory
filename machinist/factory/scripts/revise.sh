#!/bin/sh
set -eu
for attempt in first second third; do
  verdict=$(machinist verdict)
  case "$verdict" in
    accepted|human_decision_needed) exit 0 ;;
    revision_needed) ;;
    *) echo "Unexpected review verdict: $verdict" >&2; exit 1 ;;
  esac
  echo "Starting $attempt revision"
  machinist agent revise
  mv "$MACHINIST_DIR/review.json" "$MACHINIST_DIR/$attempt-review.json"
  machinist agent review
done
# The pipeline's require-acceptance step blocks any remaining rejection.
machinist verdict
