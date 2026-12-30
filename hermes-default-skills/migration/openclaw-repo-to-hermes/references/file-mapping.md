# OpenClaw agent repo -> Hermes file mapping

Source shape: a repo (or local copy) with `agents/<name>/` containing `AGENTS.md`, `BOOTSTRAP.md`, `HEARTBEAT.md`, `IDENTITY.md`, `MEMORY.md`, `SOUL.md`, `TOOLS.md`, `USER.md`, and optionally `package.json`/`bin/`. Map only files that exist; do not invent missing ones.

| Source | Hermes target | Adaptation |
|---|---|---|
| `AGENTS.md` | Workspace protocol file (`workspace-protocol.md`) or a user-explicitly created root `AGENTS.md` | Hermes loads `AGENTS.md` from the CWD, not from the profile automatically. Keep authority order, safety, memory architecture, external/internal action rules, and intent ownership. Replace OpenClaw heartbeat/tool wording with Hermes sessions/skills/cron/memory. |
| `BOOTSTRAP.md` | One-time onboarding runbook | Update `memories/USER.md`/`MEMORY.md`; do not auto-delete the bootstrap. Archive/rename only with explicit approval. Make channel/tool setup optional. |
| `HEARTBEAT.md` | Cron/periodic-check policy or a scheduled skill | Hermes does not poll the file automatically. Use explicit cron jobs with a schedule/delivery; keep quiet hours and privacy boundaries. Do not use a `HEARTBEAT_OK` reply protocol unless the runtime actually supports it. |
| `IDENTITY.md` | Profile `SOUL.md` persona or a separate identity note | Keep the persona optional. Replace source-machine facts with actual host facts (model, CPU, RAM, OS, storage). Do not treat the file as immutable if the user wants to change the persona. |
| `MEMORY.md` | Profile `memories/MEMORY.md` (curated long-term) | Merge durable facts/lessons; keep daily notes separate if desired. Do not store secrets or private identifiers unless explicitly requested and necessary. |
| `SOUL.md` | Profile `SOUL.md` (core contract; may be protected) plus a separate persona file | Hermes's core operating contract is authoritative. Add the source's homeostasis/persona framing additively. Do not claim you overwrote a protected file. |
| `TOOLS.md` | Profile environment notes / `TOOLS.md` | Replace source-machine hardware/OS with actual host facts. Add Hermes/tool inventory and skill references. |
| `USER.md` | Profile `memories/USER.md` | Replace placeholders with verified human facts; preserve platform-specific conflicts; mark unconfirmed items. Sanitize before any public fork. |
| `package.json` / `bin/*` | Usually drop | Hermes runs via `hermes -p <profile>`; keep a launcher only if the user wants a distributable CLI. Do not keep a failing test stub. |
| Workspace assets (`workspace/tts/`, etc.) | `~/.hermes/tts/` or the chosen workspace | Mirror only compatible assets; report skips/archives. Do not copy secrets. |

## Runtime notes

- Hermes primitives: sessions, skills, cron jobs, memory files (`MEMORY.md`/`USER.md`), plugins/tools, and an optional gateway. OpenClaw commands, gateways, adapters, and heartbeat polling are not Hermes primitives.
- `AGENTS.md` is project/CWD-scoped, not profile-wide. For profile-wide rules, use `SOUL.md` and skills.
- Protected files: if the profile refuses writes to `SOUL.md`/`AGENTS.md`, use a persona/workspace-protocol file and say so; do not retry via another path.
- Public forks: sanitize contact details, private job-search data, credentials, and personal identifiers; keep the full profile private. A public branch is not a private backup.
