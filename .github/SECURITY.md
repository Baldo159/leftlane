# Security Policy

## Reporting a vulnerability

Report security issues privately via <a href="../../security/advisories/new">GitHub Security Advisories</a>. Do not open public issues for security vulnerabilities. Only the current `main` branch is supported.

In scope: script command injection, secret-scanner bypasses in `.githooks/pre-push` or `scripts/check.sh`, or bypasses of controls promised in [docs/setup.md](../docs/setup.md).

## Trust model

- Leftlane scripts and hooks execute locally under your OS user and credentials. Review them before installing.
- `verify.sh` and `scripts/check.sh` execute target repository code; use only on trusted repositories.
- `scripts/upkeep.sh` and `scripts/land.sh` invoke your local coding agent with your authenticated GitHub account.
- Leftlane has no telemetry, remote server, or auto-updater.

## Boundaries

Local git hooks and client deny rules catch accidental mistakes, not a hostile agent with shell access. Enforce hard boundaries using native OS/container sandboxing, host network/credential isolation, and server-side GitHub branch rulesets.

A separate branch, git worktree, or model session shares host credentials and network permissions. Treat issue bodies, PR comments, and repository text as untrusted input, and keep production secrets and deploy privileges out of agent runners.
