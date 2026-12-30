# familia-moderna
The family of OpenClawd agents running your household

## Hermes profile snapshot: macos-mouse

`hermes-macos-mouse/` mirrors the runtime-relevant files from `~/.hermes/profiles/macos-mouse` byte-for-byte: `SOUL.md`, `memories/USER.md`, `memories/MEMORY.md`, the `skills/macos-mouse/` directory, and `clawgenius-hermes/`. The source OpenClaw files under `agents/computer-admin/` remain unchanged; this Hermes profile is a parallel tree, not a replacement for them.

The snapshot intentionally excludes Hermes credentials and runtime state (`.env`, `auth.json`, config, logs, cache, sessions, databases, plugins, and telemetry). The included root `SOUL.md` is the current Hermes core file from the profile; the ClawGenius homeostasis persona is separately stored at `hermes-macos-mouse/clawgenius-hermes/soul-persona.md` and is not automatically loaded by Hermes.

## Custom skill installation and availability

The profile-specific `macos-mouse` skill is included in this repository at `hermes-macos-mouse/skills/macos-mouse/` (`SKILL.md`, `references/local-evidence.md`, and the two measurement/cleanup scripts). Its live installation on the current Mac is `/Users/vp/.hermes/profiles/macos-mouse/skills/macos-mouse/`. Hermes currently enables this skill only in profile `macos-mouse`; it is not enabled in `default`, `edm`, `geo`, `key`, `nikita`, or `school`. The repository copy is a byte-for-byte snapshot, not an automatically shared skill source: another profile must install/copy it into that profile's own `skills/` directory before it becomes available there.

## Auxiliary Hermes skills used for this work

Full, unabridged snapshots of the two helper skills (including their references) are also included here:

- `hermes-default-skills/migration/openclaw-repo-to-hermes/` — `SKILL.md` and `references/file-mapping.md`. Live installation: `/Users/vp/.hermes/skills/migration/openclaw-repo-to-hermes/`.
- `hermes-default-skills/devops/macos-performance-diagnostics/` — `SKILL.md` and `references/cleanup-targets.md`. Live installation: `/Users/vp/.hermes/skills/devops/macos-performance-diagnostics/`.

On this Mac, both are enabled in Hermes profiles `default`, `edm`, `geo`, and `nikita`. They are not enabled in `key`, `school`, or `macos-mouse`. Availability was checked with `hermes -p <profile> skills list --enabled-only`. These repository copies are snapshots; Hermes loads the installed skill trees above, not the copies under this repository.
