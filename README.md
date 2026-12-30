# familia-moderna
The family of OpenClawd agents running your household

## Hermes profile snapshot: macos-mouse

`hermes-macos-mouse/` mirrors the runtime-relevant files from `~/.hermes/profiles/macos-mouse` byte-for-byte: `SOUL.md`, `memories/USER.md`, `memories/MEMORY.md`, the `skills/macos-mouse/` directory, and `clawgenius-hermes/`. The source OpenClaw files under `agents/computer-admin/` remain unchanged; this Hermes profile is a parallel tree, not a replacement for them.

The snapshot intentionally excludes Hermes credentials and runtime state (`.env`, `auth.json`, config, logs, cache, sessions, databases, plugins, and telemetry). The included root `SOUL.md` is the current Hermes core file from the profile; the ClawGenius homeostasis persona is separately stored at `hermes-macos-mouse/clawgenius-hermes/soul-persona.md` and is not automatically loaded by Hermes.
