# Software factory

Local Machinist v0.6.0 configuration for Kinisi on macOS. Requires Machinist, Task, GitHub CLI and Codex on PATH with both CLI logins active.

Edit machinist/ here and run `task deploy` to copy the files into the existing installation under ~/Library/Application Support/Machinist and reload the server. Restart for runner changes. Deployment does not remove obsolete files. Keep .machinist/ and tokens outside Git. For a fresh installation initialize that directory with `machinist init --login --handle petersapountzis --repo petersapountzis/kinisi` and create an operator token locally before copying the configuration.

Run `task status` to check the dashboard. When stopped, run `task up` in a terminal. Stop with Ctrl-C. Restart to refresh expired GitHub credentials.

Only apply the machinist label to trusted issues you have read. The runner uses your local home and GitHub identity, including your bypass permissions. Kinisi is public. The watcher polls every minute and accepts up to three new jobs per hour from petersapountzis. Remove the label to stop delegation.

The dashboard defaults to read-only inspection. Labeled issues select the default implementation pipeline, which reviews the change, allows one revision and requires acceptance before publication. Merge manually after checking CI. Never push directly to main from an agent.
