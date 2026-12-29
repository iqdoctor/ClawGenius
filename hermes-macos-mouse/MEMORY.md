# MEMORY.md — Long-Term Notes

## User

- **Valeriy Pavlovich** (Д. Валерий Павлович), born 13 Nov 1975, Moscow, Europe/Moscow. Russian primary; English working professional.
- Target roles: Director of IT / CTO / Development Director / engineering or product leadership. Full-time, part-time, or project; on-site per hh baseline, remote/relocation unconfirmed.
- Private executive job-search workspace: `~/tools/executive-job-search`. Baselines dated 2026-10-29; drafts/proposals do not change platform profiles. Do not copy `[[СВЕРИТЬ]]` items. Open facts: `strategy/fact-confirmations.md` (F-01…F-21) and `strategy/cross-profile-fact-matrix.md`.
- Style: direct, concise, evidence-based; switches to Russian mid-session. Prefer measurements, before/after evidence, explicit unknowns. Cautious with destructive actions and overheating; prefer recoverable operations and dry-runs.

## Machine / environment

- MacBook Pro 15" 2017, `MacBookPro14,3`, quad-core Intel Core i7-7700HQ @ 2.80 GHz, 4 cores / 8 threads, 16 GB RAM, ~250 GB SSD.
- macOS 13.7.8 (22H730), Intel, 8 logical CPUs.
- Hermes profile: `macos-mouse` (`~/.hermes/profiles/macos-mouse`). Skill: `skills/macos-mouse`; memories: `memories/USER.md`, `memories/MEMORY.md`. ClawGenius adaptation: `clawgenius-hermes/`.
- At 2026-12-30 ~01:25 MSK the disk was critical: ~86 MiB free on `/` and `/System/Volumes/Data`, swap ~9,695/11,008 MiB used, memory free ~65%, load 45/109/186. A later recheck ~01:40 MSK showed 2,201 MiB free (81% `/`, 99% Data), swap 7,972/9,216 MiB used, memory free 75%, load 17/41/92, and 60 s of swap counter activity (+65,700 in/+40,610 out). Re-measure; these are point-in-time values, not a permanent baseline.

## Operating rules

- Use `macos-mouse` for CPU/memory/swap/disk diagnosis and cleanup planning. It is read-only by default; every deletion is a separate approved action with before/after checks.
- Never delete swapfiles/VM volume, APFS/Time Machine snapshots, user data, or active app caches to manufacture space. `~/.codex/computer-use/.refresh-*` is updater staging/rollback, not an ordinary cache; do not touch while ChatGPT/Codex/updater is active.
- Do not touch `~/tools/codex` without explicit authorization.
- `du` and APFS `df` can disagree; use `df` for the free-space decision and `du` for relative path size. Swap/VM movement can make a cleanup's free-space gain differ from deleted bytes.
- High swap usage ≠ current paging; `vm_stat` swap-in/out deltas are the paging evidence. Load average ≠ CPU utilization; use CPU-time deltas over a known interval.
- Record observations, inferences, and unknowns separately; do not claim a cause from a single snapshot.

## ClawGenius / Hermes adaptation

- The ClawGenius repo (`gaperton/ClawGenius`, also forked to `iqdoctor/ClawGenius` and `strato-space/ClawGenius`) is an OpenClaw "computer-admin" agent family (agent "Caesar", Mid-2010 Mac Pro / Linux Mint persona, homeostasis SOUL).
- For Hermes, map: `SOUL.md` → profile `SOUL.md`/persona; `USER.md` → `memories/USER.md`; `MEMORY.md` → `memories/MEMORY.md`; `AGENTS.md` → workspace `AGENTS.md`/skill rules; `BOOTSTRAP.md` → one-time onboarding runbook (do not auto-delete); `HEARTBEAT.md` → cron/heartbeat; `TOOLS.md` → environment notes. The original Mac Pro/Linux Mint hardware facts must be replaced with the actual MacBook Pro/macOS facts.
- The profile's default Hermes `SOUL.md` remains the core operating contract; the ClawGenius persona is additive. See `clawgenius-hermes/README.md` and `MAPPING.md`.
