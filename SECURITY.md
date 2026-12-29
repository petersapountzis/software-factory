# Security

Use this setup only for repositories and tasks you trust. A separate Git checkout protects your working tree from ordinary edits. It provides no host isolation.

- The native runner uses your home directory. Commands and project tests can access local files, CLI sessions and network services. For unfamiliar code, use a disposable environment with restricted credentials. See [Machinist runner isolation](https://github.com/owainlewis/machinist/blob/v0.6.0/docs/runners.md).
- Without a GitHub App, the launcher reads a token from GitHub CLI. A personal identity can carry branch protection bypass privileges. Prefer a dedicated, narrowly scoped GitHub App for unattended work. Disabling auto-merge does not restrict token permissions.
- Keep the dashboard on loopback. Keep tokens, SQLite files, logs and installed configuration outside Git. Treat issue text, comments, dependency scripts and repository instructions as untrusted input. Review them before delegation.
- Inspect changes to the launcher, Taskfile, workflows, prompts and scripts before running or deploying them. Never deploy a pull request from an unknown contributor directly.
- Gitleaks runs after a push. If a credential is exposed, revoke or rotate it immediately and inspect activity before cleaning history.

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/petersapountzis/software-factory/security/advisories/new). Include the affected commit, impact and a minimal reproduction with dummy credentials. Keep sensitive details out of public issues.
