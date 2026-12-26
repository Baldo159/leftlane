<div align="center">

<img src="assets/banner.svg" alt="Leftlane" width="60%">

**Turn any repository into a self-verifying workspace for coding agents.**

Let agents work autonomously on branches, tickets, and epics without breaking `main`, skipping tests, leaking secrets, or spamming permission prompts.

[Why Leftlane](#why-leftlane) · [How it works](#how-it-works) · [Quick start](#quick-start) · [Docs](#docs)

</div>

---

## Why Leftlane

Every coding agent (Claude Code, Codex, Gemini CLI, Grok Build, opencode) has its own config format, sandbox flags, and hook system. Writing rules in a prompt doesn't hold: models forget them as context grows, and misconfigured hooks fail silently until something breaks.

Leftlane installs one portable set of hooks, scripts, and client configs into your repo, **then proves the setup actually works** by running an automated fault-injection suite (`verify.sh`) against a throwaway clone of your project.

| Without Leftlane | With Leftlane |
| --- | --- |
| Agent says "done" while tests or linters are red | Stop hook runs your real checks and sends the error back automatically (up to 3 tries) |
| Constant permission popups for routine commands | Agent runs freely inside its sandbox; only irreversible actions (`--force`, `reset --hard`, `.env` reads, merges) are blocked |
| Leaked API key slips into git history or `main` | Pre-push hook blocks direct pushes to `main` and scans every outgoing commit (including deleted keys and binaries) |
| You hope your hooks and CI rules actually work | `verify.sh` injects real failures (disabled tests, bad code, hung runner, leaked key) and proves every gate catches them |
| You babysit every small ticket and merge conflict | `upkeep.sh` turns GitHub Issues and Epics into reviewed draft PRs; `land.sh` resolves conflicts and merges only safe, green PRs |

Works with **any language** (only `scripts/check.sh` knows your toolchain), has **no hosted service or telemetry**, and lives as small, readable files inside your repo.

---

## How it works

Leftlane gives you three workflows built on one shared gate (`scripts/check.sh` + `scripts/try.sh`):

### 1. Interactive coding (every day)

You work with your agent normally. Inside the project, it edits, builds, and tests without asking. Whenever it tries to finish a turn, Leftlane automatically verifies the work before handing control back to you.

```mermaid
flowchart LR
    Work["Agent edits & tests"] --> Stop["Stop hook runs check.sh + try.sh"]
    Stop -->|"Red (up to 3x)"| Work
    Stop -->|"Green"| Push["Pre-push hook checks branch & secrets"]
    Push --> PR["Pull Request + GitHub CI"]
    PR --> Human["You review & merge"]
```

### 2. Hands-off Tickets & Epics (`scripts/upkeep.sh`)

File a GitHub Issue using one of Leftlane's three templates (**Bug**, **Task**, or **Epic**) and run `sh scripts/upkeep.sh ticket` (manually or on a schedule):

- **Bug or Task**: Leftlane creates an isolated git worktree, runs your agent on the issue, verifies `check.sh` + `try.sh`, runs a **second independent agent review** (loaded from `main` so the PR branch cannot weaken its own reviewer), auto-repairs `Important` findings (up to 2 passes), and opens a **Draft PR**. If only you can answer an ambiguity, it stops, posts a `Question:` comment on the issue, and waits for your reply.
- **Epic**: Instead of writing code in one giant PR, the agent splits the epic into ordered GitHub sub-issues (each with `Done when` and `Do not touch`, chained via `blocked_by`). Subsequent runs complete them one clean PR at a time.
- **Periodic cleanup**: `sh scripts/upkeep.sh cleanup` checks recent fixes/reverts for missing regression tests or recurring friction and opens a small draft PR.

```mermaid
flowchart LR
    Issue["GitHub Issue (Bug / Task)"] --> Worktree["Isolated worktree"]
    Epic["GitHub Epic"] -->|"Agent splits"| Sub["Ordered sub-issues"] --> Worktree
    Worktree -->|"Needs owner"| Q["Posts Question: comment"] -->|"You reply"| Worktree
    Worktree --> Gate["check.sh + try.sh green"] --> Review["Independent 2nd-agent review"]
    Review -->|"Important finding (max 2x)"| Worktree
    Review -->|"Clean"| Draft["Draft PR opened (never auto-merged)"]
```

### 3. Safe Sequential Merging (`scripts/land.sh`)

Leftlane **never merges automatically**. Once you have reviewed and approved PRs (e.g. `#41` and `#42`), run:

```sh
sh scripts/land.sh 41 42
```

For each PR, `land.sh` merges the latest `main` into the branch (invoking your agent to resolve conflicts if needed), re-runs `scripts/check.sh`, waits for GitHub CI, and merges. It **refuses** any PR that deletes/empties tests or edits gate/hook/config files without manual human merge.

See [docs/architecture.md](docs/architecture.md) for the complete system architecture, circuit-breaker mechanics, and tamper-resistance design.

---

## Quick start

**Prerequisites:** `git`, `perl`, `jq`, and a POSIX shell (on Windows, use WSL2). For `upkeep.sh` / `land.sh`, install and authenticate `gh`.

1. **Clone Leftlane outside your project** and review [docs/setup.md](docs/setup.md).
2. **Open your project in your coding agent** and paste:

```text
Follow <path-to-leftlane>/docs/setup.md on a new branch. Preserve existing restrictions,
show me the diff and full verify.sh output, and leave merging and GitHub settings to me.
```

3. **Check the verification report.** Your agent runs `verify.sh`, which attacks the setup in throwaway clones and prints one line per control:
   - `clear`: control caught the planted failure.
   - `blocked`: control failed; the agent fixes it before opening the PR.
   - `your turn`: manual step only you can perform (such as enabling branch rules on GitHub).

<details>
<summary>Example verify.sh output (with the push hook intentionally removed)</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/run-dark.svg">
  <img src="assets/run-light.svg" alt="verify.sh output showing clear, blocked, and your turn results" width="100%">
</picture>

</details>

4. **Merge the setup PR** and complete the `your turn` steps. To update later, run `sh <kit>/update.sh .` (see [docs/upgrade.md](docs/upgrade.md)).

---

## Docs

| Document | Read this when you want to... |
| --- | --- |
| [docs/architecture.md](docs/architecture.md) | Understand the full architecture, all 3 flows, tamper-resistance, and `verify.sh` internals |
| [docs/setup.md](docs/setup.md) | Set up Leftlane in a new or existing repository (the runbook your agent follows) |
| [docs/ecosystem.md](docs/ecosystem.md) | Check exact support for Claude Code, Codex, Gemini CLI, Grok Build, opencode, languages, and OS sandboxes |
| [docs/operate.md](docs/operate.md) | Run an unattended pilot safely, handle incidents, or run the offline operator drill |
| [docs/upgrade.md](docs/upgrade.md) | Update an installed setup or roll back an update |
| [CHANGELOG.md](CHANGELOG.md) | See what changed in each release |
| [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) | Contribute to Leftlane and run its test suites |
| [.github/SECURITY.md](.github/SECURITY.md) | Review the trust model and report security issues privately |

> **Trust note:** Run Leftlane only on repositories you trust. A git worktree isolates file edits, not host credentials or network access. [MIT License](LICENSE) · [Third-party notices](docs/third-party-notices.md).
