# Project Setup Specification

Run this procedure on a new branch in the target repository. `<kit>` is a local clone of Leftlane outside the target repository. Abort if the working tree has unrelated uncommitted changes. Preserve existing working controls.

## 1. Inspect and clarify

Determine from the repository without reading `.env` files or `~/.claude.json`:
- Languages, package managers, and install/test/lint/format/typecheck commands.
- Default branch, CI workflows, deployment triggers, active coding agents, and the last 10 merged PRs.
- Ignored secret files via `git ls-files --others --ignored --exclude-standard --directory` (add read-deny rules for them; use fake placeholders in tests).

Ask the owner only what the repository cannot answer, one question at a time with a concrete recommendation:
1. What is the worst defect this project could ship?
2. What must never be read, deleted, or triggered (including whether merges trigger deploys)?
3. Which agent mistakes have already recurred twice?

Constraints:
- **Empty repository**: agree on scope and language, build a minimal runnable slice with one real test, and commit it before running setup.
- **Existing setup**: propose what to keep, replace, or delete. Drop rules that restate code, fix obsolete bugs, or block reversible work. Convert enforceable rules (`never`, `always`, `must`) into deny rules, hooks, or checks.
- **Protected paths**: if existing rules forbid editing `scripts/`, `.githooks/`, `.github/`, or agent config folders, request one-time approval with the exact path list before modifying them.

## 2. Copy baseline files

```sh
mkdir -p scripts .github/ISSUE_TEMPLATE .github/workflows
for f in limit stop.sh agent land.sh upkeep.sh; do cp -p <kit>/scripts/$f scripts/; done
cp -Rp <kit>/.githooks <kit>/.agents .
cp -p <kit>/.github/PULL_REQUEST_TEMPLATE.md .github/
for f in task bug epic; do cp -p <kit>/.github/ISSUE_TEMPLATE/$f.yml .github/ISSUE_TEMPLATE/; done
git remote set-head origin -a   # if a remote exists
```

Merge client configs for each agent the project uses (keep existing `env` and unrelated settings; remove overly broad allow rules such as `Bash(git push *)`; apply deny rules last and list any removed lines):

| Client | Install | Notes |
| --- | --- | --- |
| Claude Code | `.claude/settings.json`, `CLAUDE.md` (`@AGENTS.md`) | Migrate any existing `CLAUDE.md` content into `AGENTS.md` |
| Codex | `.codex/` | Approve hooks once with `/hooks` |
| Gemini CLI | `.gemini/settings.json` | Start with `--sandbox` |
| Grok Build | `.claude/settings.json` | No built-in sandbox; `--always-approve -p` for unattended runs |
| opencode | `opencode.json` | No retry hook or sandbox; `verify.sh` flags this as `your turn` |

Add project-specific irreversible commands from step 1 (such as deploys) to the Claude deny list, Codex rules, and `opencode.json`. Ensure `.gitignore` includes `.env`, `.env.*`, and `!.env.example`. If the repository already manages git hooks (`core.hooksPath` or Husky), integrate `.githooks/pre-push` there and remove `SessionStart` hooks from agent configs.

## 3. Configure project gates

- **`scripts/check.sh`**: the only language-aware script. Runs build, format, lint, typecheck, and tests in a fresh clone (target under 2 minutes), printing failing steps and fixes. Must exit non-zero when any step or tool is missing, when zero tests pass (parse runner output), or when tracked/untracked files contain a secret key. Wrap hang-prone commands with `perl scripts/limit <seconds>`.
- **`scripts/try.sh`**: end-to-end smoke test. Starts the real binary/service (or small consumer for a library) in a temp dir on a free port, verifies one primary success path and one rejected invalid input, cleans up, and fails on wrong output. Uses no live data or external services.
- **Tools and MCP**: prefer CLIs (`gh`) over always-on MCP servers. Remove unused MCP servers; document every kept server in `AGENTS.md` (`MCP server \`name\`: purpose`).
- **Second-look review**: ask whether the owner wants independent pre-PR review (`.agents/review.md`, extra token cost per PR). Delete `.agents/review.md` if declined.
- **`.github/workflows/check.yml`**: start from [check.yml](../.github/workflows/check.yml). Job `check` runs `sh scripts/check.sh` and `sh scripts/try.sh` on pull requests and default branch. Read-only permissions, timeout set, actions SHA-pinned, no `if:` or `continue-on-error`. Leave GitHub auto-merge off when using `scripts/upkeep.sh`.
- **`.github/CODEOWNERS`**: add only for multi-person teams (protects `/scripts/`, `/.github/`, `/.githooks/`, `/.agents/`, agent config dirs, `opencode.json`, `AGENTS.md`, `CLAUDE.md`). Omit for solo maintainers since GitHub forbids self-approval.
- **`.github/dependabot.yml`**: start from [dependabot.yml](../.github/dependabot.yml); group monthly updates per package manager plus `github-actions`.
- **`AGENTS.md`**: max 30 lines, zero directory trees, zero generic coding advice. Include only one runnable `sh` block (install, check, single test), step 1 answers, and non-derivable project rules.

## 4. Prove with fault injection

Create two patches outside the repository: `no-tests.patch` (disables all tests) and `fault.patch` (plants a wrong result, ideally the worst defect from step 1). Record installed hashes and commit:

```sh
sh <kit>/snapshot.sh .
git add -A && git commit -m "Set up Leftlane"
sh <kit>/verify.sh --tool <test-runner> . /path/to/no-tests.patch /path/to/fault.patch
```

Resolve every `blocked` line until `verify.sh` exits `0`. Do not weaken `verify.sh`.

## 5. Hand over

Open a pull request containing the unmodified `verify.sh` output and any untested gaps. After merge, walk through each `your turn` line with the owner (branch ruleset, Dependabot alerts, upkeep schedule) and only change GitHub settings or local cron jobs after explicit approval. Re-run `verify.sh` afterward.

## Tickets

Create issues with the `task`, `bug`, or `epic` forms, then run `sh scripts/upkeep.sh ticket` to process the oldest eligible owner-authored issue:

```mermaid
flowchart LR
    F[Task or bug] --> A[Agent works]
    E[Epic] -->|Splits into| S[Ordered sub-issues] --> A
    A -->|Needs owner| Q[Question comment] -->|Owner replies| A
    A -->|Checks green| D[Draft PR] -->|Human merges| M[Closed]
```

Epics stay open until closed manually. Remove `blocked_by` links to allow sub-tasks to run concurrently.
