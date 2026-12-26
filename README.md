<div align="center">

<img src="assets/banner.svg" alt="Leftlane" width="60%">

**Run the same checks in your editor, in a coding agent, and on GitHub.**

[Quick start](#quick-start) · [How it works](#how-it-works) · [Docs](#docs) · [Security](.github/SECURITY.md)

</div>

Leftlane installs minimal scripts, Git hooks, and agent settings in your repository, then proves the setup works by injecting real failures into a throwaway copy.

## Quick start

Requires `git`, `perl`, `jq`, and a POSIX shell (on Windows, use WSL2). For GitHub automation, also install and authenticate `gh`.

1. Clone this repository outside your project.
2. Open your project in your coding agent and ask it to follow [docs/setup.md](docs/setup.md) on a branch.
3. Review the diff and the `verify.sh` output (`clear`, `blocked`, or `your turn`). Fix every `blocked` item before merging.

To update an existing installation, run `sh <kit>/update.sh .` and see [docs/upgrade.md](docs/upgrade.md).

## How it works

| Layer | Enforced by | What it stops |
| --- | --- | --- |
| Agent settings and stop hook | `.claude/`, `.codex/`, `.gemini/`, `opencode.json`, `scripts/stop.sh` | Destructive commands, secret reads, and ending a turn on failing checks |
| Git push hook | `.githooks/pre-push` | Pushes to the default branch and leaked keys anywhere in outgoing history |
| GitHub rules and CI | `.github/workflows/check.yml`, `ruleset.json` | Merging pull requests with failing checks or missing reviews |

| Command | Purpose |
| --- | --- |
| `sh scripts/check.sh` | Run the project gate (same entry point locally, in hooks, and in CI) |
| `sh scripts/try.sh` | Exercise the real program like a user |
| `sh scripts/upkeep.sh ticket 12` | Work an open issue on a branch and open a draft pull request |
| `sh scripts/upkeep.sh runs` | Show local unattended run history and medians |
| `sh scripts/land.sh 41 42` | Merge selected pull requests sequentially after conflict and check gates |

## Docs

| Document | Contents |
| --- | --- |
| [docs/setup.md](docs/setup.md) | Agent setup runbook for target projects |
| [docs/architecture.md](docs/architecture.md) | Five-layer enforcement and verification model |
| [docs/ecosystem.md](docs/ecosystem.md) | Tested agents, languages, platforms, and limits |
| [docs/operate.md](docs/operate.md) | Pilot checklist, stop conditions, and drill |
| [docs/upgrade.md](docs/upgrade.md) | Update and rollback instructions |
| [CHANGELOG.md](CHANGELOG.md) | Version history |
| [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) | Contribution and test guide |
| [.github/SECURITY.md](.github/SECURITY.md) | Threat model and private reporting |
| [docs/third-party-notices.md](docs/third-party-notices.md) | Font and tool notices |

[MIT license](LICENSE)
