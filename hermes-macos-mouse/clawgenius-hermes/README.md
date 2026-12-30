# ClawGenius → Hermes adaptation (macos-mouse profile)

## Purpose

`gaperton/ClawGenius` is a tiny OpenClaw "family of agents" repo: one agent profile, `agents/computer-admin`, with `AGENTS.md`, `BOOTSTRAP.md`, `HEARTBEAT.md`, `IDENTITY.md`, `MEMORY.md`, `SOUL.md`, `TOOLS.md`, and `USER.md`. It describes a homeostatic computer-admin agent ("Caesar", Mid-2010 Mac Pro / Linux Mint) that observes, forms root-cause hypotheses, recommends at most three intents, and has the human select the intent.

This folder adapts that operating model to a **Hermes profile** (`macos-mouse`) on the actual local machine: MacBook Pro 15" 2017 (`MacBookPro14,3`), Intel i7-7700HQ (4C/8T), 16 GB RAM, macOS 13.7.8, 8 logical CPUs, ~250 GB SSD.

The fork is current with upstream `gaperton/ClawGenius` at `15ccfde1e7ddb94c26e9a4fd8b2cbb626cfeaa9e` (`iqdoctor/ClawGenius` and `strato-space/ClawGenius`). The adaptation is committed on branch `hermes/macos-mouse-adaptation` in `iqdoctor/ClawGenius` (commit `8fdef28`, 16 files); `strato-space/ClawGenius` remains the upstream mirror unless you ask to sync this branch there.

## What transfers well

- The homeostasis framing: integrity/security → thermal/power → stability → control → resource reserve → error boundedness → baseline recovery; preferred states only after homeostasis is secure.
- Beliefs/root-cause discipline: only observation, inference, validated knowledge, or memory; falsifiable hypotheses; non-invasive observation before asking; the human owns intent selection.
- The workspace protocol: read identity/user files, keep daily vs semantic memory separate, do not store secrets, prefer recoverable actions, ask before external/destructive actions.
- The first-run idea: establish identity/preferences before doing work, but adapt it to Hermes's memory files and do not delete a bootstrap file automatically.

## What does not transfer / must change

1. **Runtime**: OpenClaw commands, gateways, adapters, and `HEARTBEAT.md` polling are not Hermes primitives. Hermes has sessions, skills, cron jobs, memory files (`MEMORY.md`/`USER.md`), plugins/tools, and a gateway if configured. Map heartbeats to explicit cron jobs or a scheduled skill; do not invent OpenClaw commands.
2. **Memory paths**: OpenClaw uses `memory/YYYY-MM-DD.md` + `MEMORY.md`; Hermes built-in memory is `memories/MEMORY.md` and `memories/USER.md` (profile-local). Daily notes can still be written under `memories/daily/YYYY-MM-DD.md` if desired, but the built-in loader reads the two files.
3. **First run**: `BOOTSTRAP.md` says "delete it after completion." Hermes has no auto-delete bootstrap. Convert it to an explicit onboarding runbook that writes/updates `memories/USER.md` and `memories/MEMORY.md`, then archives/renames the file only with user approval.
4. **Hardware/OS**: the original `TOOLS.md`/`IDENTITY.md` describe a Mac Pro 5,1 (Xeon X5680, 16 GB, Linux Mint 22, NVMe/SATA HDDs, Radeon HD 5770). The macos-mouse profile runs on a MacBook Pro 15" 2017 (Intel i7-7700HQ, 16 GB, macOS 13.7.8, SSD). Replace those facts; do not mix them.
5. **Tool names**: OpenClaw tool lists/skills are not Hermes tools. Use Hermes tools (shell, browser, file, cron, memory) and the `macos-mouse` skill for measurement/cleanup.
6. **Safety wording**: keep "ask before destructive/external actions", but make Hermes-specific boundaries explicit: no deletion of swapfiles/snapshots/active `.refresh-*`, no `~/tools/codex` without authorization, no user data, no public posts.
7. **Agent name/persona**: "Caesar" and the Mac Pro identity are source-repo facts. The profile can keep the persona, but the host facts must be the actual Mac. If the user does not want a named persona, drop the name and keep the homeostasis operating model.

## Files in this folder

| File | Role |
|---|---|
| `README.md` | This overview and transfer/adaptation notes. |
| `MAPPING.md` | File-by-file OpenClaw → Hermes mapping. |
| `AGENTS.md` | Adapted workspace protocol for Hermes (safety, memory, measurement, cleanup, external actions). Delivered here as `workspace-protocol.md` to avoid creating a root `AGENTS.md` automatically. |
| `soul-persona.md` | Adapted homeostasis persona / operating philosophy for Hermes (delivered here; profile `SOUL.md` is protected). |
| `TOOLS.md` | Actual hardware/tool notes for the macos-mouse profile. |
| `BOOTSTRAP.md` | One-time onboarding runbook (writes/updates memories; no auto-delete). |
| `HEARTBEAT.md` | Optional periodic-check policy; map to Hermes cron, not OpenClaw polling. |
| `IDENTITY.md` | Name/creature/vibe/emoji, with the actual machine facts. |

## How to use it

- The profile's built-in memory is `memories/USER.md` and `memories/MEMORY.md`; the ClawGenius persona is additive in `soul-persona.md`/`clawgenius-hermes/`.
- For a workspace that should follow this protocol, copy/point to `workspace-protocol.md` (or create an `AGENTS.md` the user explicitly wants); Hermes loads `AGENTS.md` from the CWD. For profile-wide behavior, use `SOUL.md` plus the `macos-mouse` skill.
- Run the profile with `hermes -p macos-mouse` (alias: `hermes --profile macos-mouse`). The skill is auto-discovered from `skills/macos-mouse/SKILL.md`.
- Do not treat this folder as a replacement for the profile's built-in memory or as a reason to edit the upstream fork. If a change belongs in the fork, create a branch/PR and review it separately.

## Verification status

- Fork sync checked: `iqdoctor/ClawGenius`, `strato-space/ClawGenius`, and `gaperton/ClawGenius` all report head `15ccfde1e7ddb94c26e9a4fd8b2cbb626cfeaa9e` for `main`.
- The local clone used for inspection is under `~/.hermes/cache/scratch/ClawGenius`; it is not a workspace or a commit target.
- t.me/gaperton_tech text history (~203 accessible messages, IDs ~1416–1639) contains no ClawGenius or openclaw PR #1 post; closest relevant posts are the Hermes/OpenClaw memory-plugin comparison (ids 1454–1456), the Harness-Bench note (1567), and the Hermes agent purging Anthropic via `0xSero/claude-exit` (1588). Media-only posts were not exhaustively inspected.
