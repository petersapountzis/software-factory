# Set up a local runner

Run these commands from the repository root on macOS. Install Git, Task, Machinist v0.6.0, GitHub CLI and Codex CLI first. Verify your accounts with `gh auth status` and `codex login status`. Install the toolchain and test dependencies for your target project.

## First installation

Use a new directory. For an existing installation, skip to **Updating**. The [runner example](runner.example.yaml) uses a single slot with access to your home directory. Read the [security notes](../SECURITY.md) before proceeding.

```bash
export FACTORY_HOME="$HOME/Library/Application Support/Machinist"
owner=$(gh api user --jq .login)
repo="$owner/your-test-repo"  # replace with a trusted repository
umask 077
machinist init "$FACTORY_HOME" --login --handle "$owner" --repo "$repo"
sed -e "s/YOUR_LOGIN/$owner/g" -e "s|OWNER/REPO|$repo|g" \
  machinist/config.example.yaml > "$FACTORY_HOME/config.yaml"
cp machinist/runner.example.yaml "$FACTORY_HOME/runner.yaml"
task install
(cd "$FACTORY_HOME" && machinist token create "$USER" > .machinist/operator.token)
task up
```

In a second terminal, copy the operator token with `pbcopy < "$HOME/Library/Application Support/Machinist/.machinist/operator.token"`. Sign in at [127.0.0.1:7331](http://127.0.0.1:7331). Start an **inspect** job asking which command runs the tests. Check the report before enabling writes.

## Delegate a change

1. Review the [implementation pipeline](factory/pipelines/default.yaml) and [merge policy](factory/prompts/merge-policy.md). Check that the model in [merge-gate.md](factory/agents/merge-gate.md) is available to your account. Remove the model line to inherit your Codex default.
2. Create the `machinist` label on the target repository. Review any open issues already carrying it.
3. In the installed `config.yaml`, uncomment the `github_issues` block. Verify the repository and allowed users. Run `task deploy`.
4. Write a small issue with acceptance criteria and apply the label yourself. The example polls every minute and allows three new jobs per hour. Follow progress in the dashboard. Review the diff and CI before merging.

Read the [issue watcher guide](https://github.com/owainlewis/machinist/blob/v0.6.0/docs/github-issues.md) before posting follow-up comments. An allowed user's comment can start another run.

## Updating

Edit the tracked factory files, run `task check`, inspect the diff and run `task deploy`. It copies files over the installation without removing obsolete files or replacing local YAML. Restart with Ctrl-C and `task up` for runner changes or to refresh the launcher's GitHub token. Set `FACTORY_HOME` in each shell if you use a nonstandard path.

If a job stops at review, inspect the findings before retrying. A failed merge gate can leave an open PR because publication happens first.
