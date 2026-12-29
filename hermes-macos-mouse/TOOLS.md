# TOOLS.md — Local notes (macos-mouse profile)

Skills define *how* tools work. This file is for *your* setup specifics. Update it when information is inaccurate.

## This system

- **Machine:** MacBook Pro 15" 2017, `MacBookPro14,3`
- **CPU:** Intel Core i7-7700HQ @ 2.80 GHz, 4 cores / 8 threads (SMT)
- **RAM:** 16 GB
- **OS:** macOS 13.7.8 (22H730), Intel
- **Storage:** ~250 GB SSD; `/` and `/System/Volumes/Data` both present 233 GiB in measurements
- **GPU/Display:** integrated Intel graphics; built-in display/external monitors as configured
- **Network:** Wi-Fi/Ethernet as configured; no special proxy assumptions

## Hermes / profile

- Hermes profile: `macos-mouse` (`~/.hermes/profiles/macos-mouse`)
- Run: `hermes -p macos-mouse` (or the profile alias)
- Skill: `skills/macos-mouse/SKILL.md` (read-only measurement/cleanup planning)
- Memories: `memories/USER.md`, `memories/MEMORY.md`
- ClawGenius adaptation: `clawgenius-hermes/` (persona/mapping; not an OpenClaw runtime)
- Evidence output: `~/macos-mouse-runs/<timestamp>/report.{json,txt}`

## Measurement notes

- Use CPU-time deltas over a known wall interval, not lifetime `%CPU`.
- Use `vm_stat` swap-in/out deltas for paging evidence; high swap usage alone is not current paging.
- Use `df` for free-space decisions; `du` for relative path sizes. APFS shared extents/snapshots/VM make them disagree.
- `df` free can move with swap/VM allocation; record the whole host context.
- Process-level disk I/O often requires `sudo fs_usage`/DTrace and may be unavailable; record the limitation instead of guessing.
- `powermetrics`/fan/RPM may require sudo; do not use sudo without explicit approval.

## Safe/unsafe targets (short)

- Safe-ish, with preconditions: Homebrew cache after dry-run; uv cache when idle; npm `_npx` when idle; old Playwright revisions; Codex Sparkle cache when app/updater closed; old Codex sessions with `codex delete --force`/backup; old installer DMGs after verification.
- Never: swapfiles/VM volume, snapshots, active `.refresh-*`, user data, `~/tools/codex` without approval, unknown Downloads.
- Current state (2026-12-30 ~01:25 MSK, rechecked ~01:40): ~86 MiB free early, then 2,201 MiB free (81% `/`, 99% Data); swap ~9.7/11 GiB used early, then 7,972/9,216 MiB used; memory free ~65% then 75%; load 45/109/186 early, then 17/41/92; 60 s swap counters +65,700 in/+40,610 out. Re-measure; stop builds/downloads and save work.

## Environment quirks

- Some paths (`~/Documents`, `~/Desktop`) may be TCC-restricted to terminal/CLI tools; use the UI or grant Full Disk Access if the user wants those inspected.
- `lsof +D` can be slow on huge trees; use targeted paths/timeouts.
- `codex delete --force` may return non-zero on false failures; verify DB/file effects before bulk use.
