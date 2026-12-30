# OpenClaw → Hermes file mapping

Source: `gaperton/ClawGenius` → `agents/computer-admin/` (HEAD `15ccfde`).

| OpenClaw file | OpenClaw role | Hermes equivalent / adaptation | Changes needed |
|---|---|---|---|
| `AGENTS.md` | Workspace protocol: authority order, first run, every-session startup, memory architecture, write rules, safety, external/internal actions, group chats, tools, heartbeats, self-improvement. | Profile `SOUL.md` (core operating contract) + workspace `workspace-protocol.md` + `skills/macos-mouse/SKILL.md` + `memories/MEMORY.md`/`USER.md`. The adaptation avoids auto-creating a root `AGENTS.md`. | Replace OpenClaw-specific heartbeat/tool wording with Hermes sessions/skills/cron/memory; keep authority order and safety; point to the `macos-mouse` skill for performance work. |
| `BOOTSTRAP.md` | First-run identity conversation; update `IDENTITY.md`/`USER.md`; connect channels; delete the file. | One-time onboarding runbook (`clawgenius-hermes/BOOTSTRAP.md`) that updates `memories/USER.md`/`memories/MEMORY.md` and `SOUL.md`; do not auto-delete. Ask before changing files; archive/rename only with approval. | Remove automatic deletion; add Hermes memory paths; make channel setup optional and separate from the performance profile. |
| `HEARTBEAT.md` | Periodic poll; reply `HEARTBEAT_OK` when nothing needs attention; background checks only if configured/approved. | Hermes cron jobs or a scheduled skill; a `HEARTBEAT.md` can document the policy but is not polled automatically. Use `cronjob`/cron for explicit checks; respect quiet hours and external-action approval. | Replace polling/reply protocol with cron schedule + delivery destination; keep "nothing to report" quiet and privacy boundaries. |
| `IDENTITY.md` | Agent name/creature/vibe/emoji/avatar; "NEVER CHANGE THIS FILE". | Profile `SOUL.md` (persona) or `clawgenius-hermes/IDENTITY.md` as reference. Hermes does not load a separate IDENTITY.md by default. | Keep persona optional; update machine facts to MacBook Pro 15" 2017/macOS 13.7.8; do not treat the file as immutable if the user wants to change the persona. |
| `MEMORY.md` | Long-term curated memory, loaded only in main sessions; preferences, machine facts, recurring issues. | `memories/MEMORY.md` (Hermes built-in semantic memory) plus `memories/daily/YYYY-MM-DD.md` for episodic notes if wanted. | Merge the Mac Pro/Linux Mint facts into the actual MacBook Pro/macOS facts; keep user preferences and recurring issues; no secrets. |
| `SOUL.md` | Identity, homeostasis definition, normal/preferred states, threats, beliefs, root-cause requirement, intents, completion/learning. | Profile `SOUL.md` (core operating contract; protected) + `clawgenius-hermes/soul-persona.md` for the adapted persona. Keep Hermes's core operating contract; add the homeostasis framing as the computer-admin persona. | Replace "you ARE the computer" literalism with a tool-using agent framing; keep human-owned intents; add Hermes tool/memory context; update hardware facts. |
| `TOOLS.md` | Local hardware/software inventory: Mac Pro 5,1, Xeon X5680, 16 GB, Linux Mint 22, NVMe/SATA, Radeon HD 5770, network. | `clawgenius-hermes/TOOLS.md` + profile environment notes; use `system_profiler`, `sysctl`, `df`, `vm.swapusage` for current facts. | Replace with MacBook Pro 15" 2017 / i7-7700HQ / 16 GB / macOS 13.7.8 / SSD; add Hermes/tool inventory and the `macos-mouse` skill references. |
| `USER.md` | About Your Human: name, address, pronouns, timezone, notes. | `memories/USER.md` (Hermes built-in user profile), updated from the executive job-search baselines. | Replace the placeholder/Master/New York facts with Valeriy Pavlovich, Moscow/Europe/Moscow, executive job-search context, and open-facts notes. |
| `package.json` / `bin/clawgenius.js` | npm launcher stub (`clawgenius` → JS; test script intentionally fails). | Not needed for a Hermes profile. Use `hermes -p macos-mouse` / the profile alias. If a launcher is wanted, write a small wrapper that invokes Hermes with the profile and workspace; do not keep a failing test stub. | Remove/ignore npm packaging unless the user wants a distributable CLI; document the Hermes command instead. |
| `agents/computer-admin/*` | The actual agent files. | This `clawgenius-hermes/` folder plus profile `memories/` and `SOUL.md`. | Apply the mappings above; keep source versions/hashes for provenance. |

## Hermes-specific behavior notes

- **Memory loading**: Hermes built-in `MEMORY.md` and `USER.md` load into sessions by default (config toggles can disable them). Profile-local paths are `~/.hermes/profiles/macos-mouse/memories/`.
- **Skills**: `skills/macos-mouse/SKILL.md` is procedural memory; it is loaded on demand when the task matches. It should not duplicate `USER.md`/core personality.
- **Cron/heartbeat**: Hermes cron jobs run prompts/scripts on a schedule; delivery can be local/Telegram/Discord/Slack/email depending on configuration. Use explicit jobs, not silent polling.
- **AGENTS.md**: Hermes loads project `AGENTS.md` from the CWD; it is not a profile-wide automatic file. For profile-wide rules, use `SOUL.md` and skills.
- **No OpenClaw commands**: do not invoke `openclaw`, gateway adapters, or `HEARTBEAT_OK` polling unless the user explicitly runs an OpenClaw-compatible environment.
- **Deletion**: the original `BOOTSTRAP.md` says to delete itself; Hermes should not auto-delete. Make onboarding explicit and reversible.

## Provenance

- Source commit: `15ccfde1e7ddb94c26e9a4fd8b2cbb626cfeaa9e` (`main`, upstream and both forks).
- License: MIT (Copyright 2026 Vlad Balin). Keep the notice if redistributing adapted files.
- Local inspection clone: `~/.hermes/cache/scratch/ClawGenius` (not a workspace; no commits made).
