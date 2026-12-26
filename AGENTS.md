# Leftlane

Sets up any project for coding agents, and verifies every control by planting failures.

Docs: [docs/architecture.md](docs/architecture.md), [docs/setup.md](docs/setup.md), [docs/ecosystem.md](docs/ecosystem.md).

```sh
sh scripts/check.sh
sh tests/stop.test.sh
```

- After a change to the stop hook or an agent's config: `sh tests/agents.test.sh` (needs all five agent CLIs installed; each reads its settings differently).
- A new line in `verify.sh` needs a planted mistake in `tests/verify.test.sh` that it finds.
- What the setup promises is tried by `verify.sh` or a test; if it cannot be, the text says so.
