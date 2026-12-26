# Architecture

Leftlane moves agent guardrails out of prose prompts and into deterministic, repository-local controls. Natural-language rules degrade as context grows and vary across models; hooks, sandboxes, static lints, and fault-injection tests enforce identical invariants on every run.

## Five-Layer Enforcement Model

1. **Client permissions and sandboxing**
   - Routine commands execute inside each client's native sandbox without confirmation prompts.
   - Irreversible operations (`git reset --hard`, `git clean`, force-push, `--no-verify`, `.env` reads, self-merging) are denied in `.claude/settings.json`, `.codex/rules/default.rules`, and `opencode.json`.
   - `scripts/check.sh` verifies parity between Claude `Bash(...)` deny entries and `opencode.json`.

2. **Turn-level stop gate (`scripts/stop.sh` + `scripts/limit`)**
   - Intercepts turn completion on Claude Code, Codex, Gemini CLI, and Grok Build.
   - Executes `scripts/check.sh` and `scripts/try.sh` inside a dedicated process group (`scripts/limit`) so hanging child processes terminate cleanly (`SIGTERM`, grace window, `SIGKILL`).
   - Caches a deterministic working-tree hash (`HEAD`, binary diff, untracked file contents, file modes, and symlink targets) in `.git/agent-check/green` so unchanged green states skip redundant runs and mid-check mutations cannot stamp a broken tree as green.
   - Enforces a 3-strike circuit breaker per session: strike 3 requires testing the shared assumption behind both failed attempts; after 3 consecutive failures, the hook releases control and notifies the owner.

3. **History-wide push gate (`.githooks/pre-push`)**
   - Rejects direct pushes to the default branch (`main`, `master`, or `origin/HEAD`) after initial creation.
   - Scans commit messages and added diff lines across all unpushed commits, including binary files containing NUL bytes, catching keys even if removed in a later commit.

4. **Adversarial self-verification (`verify.sh`)**
   - Clones the repository into disposable directories and attacks the configuration: strips the test runner from `PATH`, hangs a child process, disables all tests, injects a domain fault, pushes to the default branch, commits a key in history, and exercises client stop hooks and deny rules.
   - Outputs `clear` (verified), `blocked` (failing control), or `your turn` (requires manual action).

5. **Tamper-resistant unattended loop (`scripts/upkeep.sh` + `scripts/land.sh`)**
   - `scripts/upkeep.sh` runs in isolated worktrees, never merges, and loads `.agents/review.md` from the default branch so a PR branch cannot weaken or disable its own reviewer.
   - Warns in the draft PR body when changed tests already pass on the base commit, when gate/policy files change, or when `Do not touch` paths are modified.
   - `scripts/land.sh` refuses to auto-merge PRs that delete, empty, disable, or rename test files away, or that alter gate files.

## Verification Suite

- `scripts/check.sh` runs syntax, secret scanning, markdown link validation, naming, POSIX portability, template cleanliness, cross-file parity, external-URL checks, and all `tests/*.test.sh` suites (except `tests/agents.test.sh`).
- `scripts/try.sh` verifies the kit end-to-end against a disposable project.
- `tests/agents.test.sh` and `tests/agents.test.mjs` run all five real agent CLIs against a local zero-token mock LLM server to test `AGENTS.md` loading, stop-hook retries, deny rules, and sandbox boundaries.
