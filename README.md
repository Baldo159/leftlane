<div align="center">

<img src="assets/banner.svg" alt="Leftlane" width="60%">

**Deterministic guardrails for coding agents, verified by fault injection.**

[Quick start](#quick-start) · [How it works](#how-it-works) · [Commands](#commands) · [Docs](#docs) · [Security](.github/SECURITY.md)

</div>

Coding agents report "done" on failing tests, push to `main`, leak secrets in git history, or stall waiting for approval on safe local commands. Prompt rules alone fail as context grows and vary across clients.

Leftlane installs minimal scripts, git hooks, and client settings into your repository, then verifies every control by injecting real failures into a throwaway clone.

## Quick start

Requires `git`, `perl`, `jq`, and a POSIX shell (on Windows, use WSL2). Unattended issue/PR automation also requires an authenticated `gh` CLI.

1. Clone this repository outside your target project and review [docs/setup.md](docs/setup.md).
2. Open your project in your coding agent and run:

```text
Follow <path-to-leftlane>/docs/setup.md on a new branch. Preserve existing restrictions,
show the diff and full verify.sh output, and leave merging and GitHub settings to me.
```

3. Fix every `blocked` item reported by `verify.sh`, complete the `your turn` manual steps, and merge the setup PR.

<details>
<summary>Sample verify.sh output (push hook intentionally removed)</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/run-dark.svg">
  <img src="assets/run-light.svg" alt="verify.sh output showing clear, blocked, and your turn lines" width="100%">
</picture>

</details>

## How it works

```mermaid
flowchart LR
    A[Agent works] --> B[Stop hook runs check.sh + try.sh]
    B -->|Fail, up to 3x| A
    B -->|Pass| C[Push hook scans branch + history]
    C -->|Pass| D[GitHub CI + branch rules]
    D --> E[Human merge]
```

| Layer | Enforced by | What it blocks | Limits |
| --- | --- | --- | --- |
| **Client settings & stop hook** | `.claude/`, `.codex/`, `.gemini/`, `opencode.json`, `scripts/stop.sh` | Destructive git commands, `.env` reads, ending a turn on red checks | Client-dependent (`opencode` has no retry hook; Grok/opencode lack built-in sandboxes) |
| **Git push hook** | `.githooks/pre-push` | Pushes to the default branch and known secret patterns anywhere in unpushed history | Local hooks can be bypassed with `--no-verify`; unknown secret formats can pass |
| **GitHub CI & rulesets** | `.github/workflows/check.yml`, `ruleset.json` | Merging PRs without green `check` status or required approvals | Must be enabled by a repo admin; private repos require a paid plan for rulesets |

## Commands

| Command | Purpose |
| --- | --- |
| `sh scripts/check.sh` | Single project gate run locally, in stop hooks, and in CI |
| `sh scripts/try.sh` | End-to-end smoke test exercising the real program |
| `sh scripts/upkeep.sh ticket [N]` | Work an open issue in an isolated worktree and open a draft PR |
| `sh scripts/upkeep.sh runs` | Print local unattended run history, repair survival rate, and median duration |
| `sh scripts/land.sh 41 42` | Sequentially merge approved PRs after conflict resolution and CI verification |
| `sh <kit>/update.sh .` | Update unmodified Leftlane files in a configured repo (`--undo` rolls back) |

## Docs

| Document | Scope |
| --- | --- |
| [docs/setup.md](docs/setup.md) | Agent installation specification for target repositories |
| [docs/architecture.md](docs/architecture.md) | Five-layer enforcement model and verification architecture |
| [docs/ecosystem.md](docs/ecosystem.md) | Client, language, OS/sandbox, and GitHub compatibility matrix |
| [docs/operate.md](docs/operate.md) | Unattended pilot checklist, stop conditions, and emergency drill |
| [docs/upgrade.md](docs/upgrade.md) | Updating and rolling back installed Leftlane files |
| [CHANGELOG.md](CHANGELOG.md) | Release history |
| [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) | Development and testing guide |
| [.github/SECURITY.md](.github/SECURITY.md) | Threat model and private vulnerability reporting |
| [docs/third-party-notices.md](docs/third-party-notices.md) | Third-party font and action notices |

Use only on trusted repositories. A git worktree isolates file edits, not credentials or network access. [MIT License](LICENSE).
