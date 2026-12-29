# Set up a local runner

Run these commands from the repository root on macOS. Install Git, Task, Machinist v0.7.0, GitHub CLI and Codex CLI first. Verify your accounts with `gh auth status` and `codex login status`. Install the toolchain and test dependencies for your target project.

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

## GitHub App authentication

For unattended operation, follow the [Machinist GitHub App setup](https://github.com/owainlewis/machinist/blob/v0.7.0/docs/github-app.md). Install the private app only on the target repositories. Store its key in the installed .machinist directory with mode 600. Add the following under the existing github mapping in the installed config.yaml and replace the example ID with the numeric App ID.

```yaml
  app:
    id: 123456
    private_key_file: .machinist/github-app.pem
```

Restart with Ctrl-C and `task up` when idle. The launcher uses Ruby to check the configuration and clears inherited GitHub tokens. With an app configured, Machinist supplies installation tokens. Without an app, the launcher takes a snapshot of the GitHub CLI token at startup. Check the bot identity in dashboard Settings.

## Delegate a change

1. Review the [implementation pipeline](factory/factory.yaml) and [merge policy](factory/prompts/merge-policy.md). Check that the model in [merge-gate.md](factory/agents/merge-gate.md) is available to your account. Remove the model line to inherit your Codex default.
2. Create the `machinist` label on the target repository. Review any open issues already carrying it.
3. In the installed `config.yaml`, uncomment the `github_issues` block. Verify the repository and allowed users. Run `task deploy`.
4. Write a small issue with acceptance criteria and apply the label yourself. The example polls every minute and allows three new jobs per hour. Follow progress in the dashboard. Review the diff and CI before merging.

Read the [issue watcher guide](https://github.com/owainlewis/machinist/blob/v0.7.0/docs/github-issues.md) before posting follow-up comments. An allowed user's comment can start another run.

## Updating

Edit the tracked factory files, run `task check`, inspect the diff and run `task deploy`. It copies files over the installation without removing obsolete files or replacing local YAML. Restart with Ctrl-C and `task up` for runner changes or to refresh the launcher's GitHub token. Set `FACTORY_HOME` in each shell if you use a nonstandard path.

If a job stops at review, inspect the findings before retrying. A failed merge gate can leave an open PR because publication happens first.

### Upgrade Machinist

Run `task update` to stage the latest stable release. For a specific release, use `task update VERSION=v0.7.0`. This assumes a regular executable in `~/.local/bin`, one installation, and the default local SQLite database. Install the launcher and update script with `task install` on first setup.

Wait for jobs to finish, stop the launcher with Ctrl-C, then run `task up`. Before replacing the binary, the launcher copies the entire installation and old executable into a private sibling directory named `Machinist-backup-…`, checks the SQLite copy and validates the factory with the new version. Allow space for a full copy. Keep backups private because they include tokens and workspaces. The upgrade leaves custom factory files alone.

For rollback, stop both processes, move the failed installation aside and restore the matching backup's `home` directory at the original path and its `machinist` executable in `~/.local/bin`. Move any pending executable aside before restarting. Restoring the snapshot reverts changes made after the backup.

### Review workflow

Both pipelines live in [factory.yaml](factory/factory.yaml). Codex is the shared default. The merge gate keeps its model override. The review gate uses jq to print blocking findings in the step log. A product decision stops automatic revisions immediately. For clear fixes the author gets up to three revisions, each followed by a fresh review. Only an accepted review can reach publication.

On the first deployment from the older directory layout, the installer runs Machinist's migration and keeps the previous pipelines under `factory/.migration-backup`. Copy any local edits into the repository before deploying since the tracked factory files replace their installed counterparts.
