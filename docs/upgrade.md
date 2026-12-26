# Upgrade & Rollback

Run from the root of a configured project on a branch. `<kit>` is a local clone of the target Leftlane version.

## Update

```sh
sh <kit>/update.sh .
```

Replaces files unchanged since installation, preserves locally modified files, keeps deleted files deleted, and skips newly introduced files (compare with section 2 of [setup.md](setup.md) to adopt new files). Inspect `git diff`, run `sh scripts/check.sh`, and commit. Re-running is idempotent.

## Rollback

```sh
sh <kit>/update.sh --undo .
```

Restores every file replaced by the last update in this clone (preserving executable bits and `.agents/installed`), including `.git/hooks/pre-push` if unmodified. Refuses to overwrite files edited after the update and prints the backup location under `.git/leftlane-update-*`. After restoring, run `sh scripts/check.sh` and commit.

For rollbacks in another clone or after subsequent updates, inspect the update commit with `git show --stat <commit>` and use `git revert <commit>` if it contains only the update.

## Manual state

`update.sh` never modifies host or GitHub configuration. Record prior values before changing:

| Scope | Items |
| --- | --- |
| Local clone | Custom hooks in `.git/hooks` or `core.hooksPath` |
| Host machine | Client versions, trusted folders, user-level settings (`~/.claude/settings.json`), `bubblewrap`/`socat`, cron schedules |
| GitHub | Branch rulesets, required checks/approvals, environments/secrets, Dependabot, auto-merge |

Verified end-to-end from `v0.1.0` to HEAD by `tests/upgrade.test.sh` (excluding `git revert` and the manual state table above).
