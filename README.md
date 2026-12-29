# Software factory

A local [Machinist](https://github.com/owainlewis/machinist) setup for taking a GitHub issue through implementation, review and a pull request with Codex. I use it for small changes with a clear test, like checking that a rescheduled workout survives a database restart.

[Setup](machinist/README.md) · [Implementation pipeline](machinist/factory/factory.yaml) · [Review instructions](machinist/factory/agents/review.md) · [Security](SECURITY.md)

## How a change moves through the factory

```mermaid
flowchart LR
    I[Trusted issue] --> B[Clone and branch]
    B --> C[Implement]
    C --> R{Review}
    R -->|Accepted| P[Open PR]
    R -->|Changes requested| F[Revise]
    F --> S{Fresh review}
    S -->|Accepted| P
    S -->|Changes requested and attempts left| F
    S -->|Rejected after third revision| X[Stop]
    P --> G[Risk assessment]
    G --> H[Human merge decision]
```

Each job gets a separate checkout. A fresh Codex session reviews the diff and runs project checks. If the first review finds a problem, the author gets up to three revision attempts, each followed by a fresh review. If the third revision still fails review, publication stops. For a published change, a separate, lower-cost model assesses impact and reversibility. The example configuration disables auto-merge. Enable it locally with `github.auto_merge: true` to merge eligible changes after checks pass.

## Two ways to use it

| Entry point | Example | Result |
| --- | --- | --- |
| Dashboard · [inspect](machinist/factory/factory.yaml) | Which tests cover moving a workout between days? | A read-only Codex report in the dashboard |
| GitHub Issues · [default](machinist/factory/factory.yaml) | Add a regression test for moving a workout across a month boundary. | A reviewed branch and PR if changes are needed and accepted |

The dashboard defaults to inspection. Issue polling is opt-in. Once enabled, applying the `machinist` label as an allowed GitHub user starts a job. No inbound webhook is required.

## Running locally

The reference setup uses macOS, Machinist v0.7.0, GitHub CLI, Codex CLI and [Task](https://taskfile.dev/). Start with the [installation guide](machinist/README.md). The native runner shares your login, so use it only with trusted code and prompts.

| Command | Purpose |
| --- | --- |
| `task check` | Check shell syntax and required pipeline files |
| `task install` | Copy the launcher and factory into an initialized installation |
| `task up` | Run the server and runner in the foreground |
| `task status` | Check the local dashboard |
| `task deploy` | Install and reload a running factory |

The repository tracks prompts, policies, scripts and examples. Local configuration, credentials, job history and temporary clones stay in the installation directory. GitHub Actions scans Git history with Gitleaks and checks shell and YAML syntax.

