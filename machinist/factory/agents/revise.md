Your step is to address the review. Read review.json in the control directory.

- Fix each finding marked unambiguous, with tests where behaviour changes, and
  run the repository's own checks. Commit the fixes.
- Then add "addressed": true to each finding you fixed, and write review.json
  back. Leave a finding you could not fix without "addressed".

A fresh review of the branch follows this step, and its verdict decides whether
the change can merge. Never push, open a pull request or merge.

Before editing, read the original request and any previous reviews. Reproduce
the reported failure where possible. Check that fixes preserve earlier
requirements and tests. Record verification commands and results in the
control directory's result.md for the publisher.
