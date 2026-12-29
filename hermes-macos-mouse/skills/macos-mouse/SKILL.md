---
name: macos-mouse
description: "Measure and safely clean CPU, memory/swap and disk usage on macOS (Intel Macs, macOS 13+). Use before diagnosing load, low disk, or swap pressure; produces dated evidence and a conservative cleanup plan."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [macos]
metadata:
  hermes:
    tags: [macos, performance, cpu, memory, swap, disk, cleanup, diagnostics]
    origin: local
---

# macos-mouse

Use this skill when the user asks about CPU load, memory pressure, swap, disk free space, or when a Mac is slow/frozen. It turns the local evidence in `~/macos-performance-load-diagnostics.md` and `~/.beads` into a repeatable measurement protocol and a conservative cleanup plan.

This is a measurement and planning skill. It does not authorize destructive cleanup: every removal is a separate, approved action with a before/after check.

## Current machine facts (verify, do not assume)

- MacBook Pro 15" 2017, `MacBookPro14,3`, quad-core Intel Core i7-7700HQ @ 2.80 GHz, 4 cores / 8 threads, 16 GB RAM, 250 GB-class SSD.
- macOS 13.7.8 (22H730), Intel, no Apple Silicon.
- Measured 2026-12-30: `/` and `/System/Volumes/Data` both 233 GiB, 211 GiB used, 99 MiB available (99-100% full); swap 10,762.50 / 11,008 MiB used (245.5 MiB free); 8 logical CPUs. Later recheck ~01:40 MSK: 2,201 MiB free (81% `/`, 99% Data), swap 7,972.25/9,216 MiB used, memory free 75%, load 17.47/41.15/91.84; 60 s swap counters +65,700 in/+40,610 out. Treat the later values as the latest point-in-time state, not a permanent baseline.
- Treat this as a critical-state starting point, not a permanent baseline. Re-measure at the start of every diagnosis.

## When to use

- "Why is the Mac slow / hot / swapping / full?"
- Before or after a cleanup, build, agent run, or app update.
- When `df` shows < 10% free, swap is near full, or load average is high for more than a few minutes.
- When you need a before/after record for a Beads issue.

Do not use it for a single quick `df` when nothing is wrong; use `df -h` and `sysctl vm.swapusage` first.

## Hard safety invariants

1. **Do not delete while something may be using the data.** Check `lsof` on the exact path and check for updater/app processes. No open handles is not proof the app is closed, so also check for the app/updater process.
2. **Never manually delete swap files** in `/System/Volumes/VM` (or `/private/var/vm` aliases), APFS/Time Machine snapshots, or the VM volume. Swap is dynamic and is not a cleanup target.
3. **Do not treat `du` as APFS free space.** APFS shared extents, snapshots and the VM volume make `du` and `df` disagree. Use `df` for the decision and `du` only for relative path size.
4. **Do not attribute the whole `df` change to a deletion.** Swap expansion/contraction, VM allocation and background writes move free space concurrently. Record the whole host context, not just the deleted bytes.
5. **No user data, no documents, no downloads of unknown purpose, no active app caches, no `~/.codex/computer-use/.refresh-*` while ChatGPT/Codex or its updater is running.** Preserve rollback/staging unless the user explicitly approves and the retention semantics are understood (see `vp-zee`).
6. **Do not touch `~/tools/codex`** without explicit authorization (owner rule recorded in `vp-rb4`/`vp-yjp`).
7. **Prefer recoverable operations** (`trash`/move to a staging folder) over irreversible deletion when the target is not a known regenerable cache.
8. **Record evidence before and after.** If you cannot record before/after, do not perform the deletion.
9. **Stop and ask** if the target is ambiguous, the free-space gain is small relative to the risk, or an app/updater is active.
10. **Keep the user's coordinator/work lanes alive.** Clean up only your temporary test lanes after collecting evidence.

## Measurement protocol

Run a single pass with the helper when possible:

```bash
~/.hermes/profiles/macos-mouse/skills/macos-mouse/scripts/macos-mouse-measure.sh --seconds 60 --interval 5
```

It writes a dated report under `~/macos-mouse-runs/<timestamp>/` and prints the key lines. The script is read-only.

Minimum manual protocol:

1. **Context (once per sample)**
   ```bash
   date -u; sw_vers; sysctl -n hw.ncpu hw.memsize; uptime
   sysctl vm.swapusage
   memory_pressure | head -20
   df -h / /System/Volumes/Data
   diskutil apfs list | sed -n '1,120p'
   ```
2. **CPU over an interval (not lifetime)**
   - `top -l 2 -s 2 -n 15 -o cpu` gives two samples; use the second for current load, but do not read it as a 60 s average.
   - For a specific process, sample `ps -p PID -o pid,ppid,time,etime,%cpu,rss,command` twice with a known wall interval. Compute:
     `CPU% of one logical core = (time_b - time_a) / elapsed / logical_cores * 100`.
     Use `%CPU` from `ps` only as a rough lifetime view; it is not the interval share.
   - Record PID, PPID, start time, command, and whether the process is a child of the agent/HUD/watcher.
3. **Memory/swap and paging**
   - `vm_stat` counters: record `Swapins`/`Swapouts` at start and end. Delta / interval is paging evidence; a high `vm.swapusage` alone is not proof of current paging.
   - `memory_pressure` free percentage and `vm.swapusage` used/free.
   - `top` memory: physical used, free, compressor, wired; note that macOS uses compression and swap, so "free" is not the same as pressure.
4. **Disk**
   - `df -h / /System/Volumes/Data` before and after; `diskutil apfs list` for container allocation/unallocated.
   - `du -xhd1 ~` and targeted `du -sh` for candidates; note that `du` includes hardlinks/shared extents inconsistently.
   - `lsof +L1` for deleted-but-open files; `lsof +D <path>` for open handles in a target.
   - `tmutil listlocalsnapshots /` and `diskutil apfs listSnapshots /System/Volumes/Data` for snapshots (do not delete without explicit approval).
5. **I/O and thermal**
   - `iostat -d 2 3` or `iostat -c 2 3` for global disk throughput; process-level I/O needs `sudo fs_usage`/DTrace and is often unavailable without a password. Record the limitation rather than guessing.
   - `pmset -g therm` for thermal/performance limits; `sudo powermetrics -s smc -n 1` only if the user accepts sudo, for fan/temperature.
6. **Cadence and sample size**
   - 5-10 s interval, at least 60 s for a stable conclusion; shorter samples are point-in-time observations.
   - Record start/end UTC wall time, elapsed seconds, logical cores, load averages, memory pressure, swap, and free space at both ends.
   - If load or swap changes during the sample, say so; do not blend intervals.

### Output contract

Write or print:

- `observed`: exact commands and raw/derived values, with timestamps.
- `inference`: what it plausibly explains, labeled as inference.
- `unknowns`: what the data cannot answer (e.g. which process caused swap without process I/O attribution).
- `next`: the smallest safe measurement or the approval needed before a change.

Do not claim a cause from a single snapshot. Do not say "cleanup freed X" unless you measured before/after and ruled out concurrent swap/VM movement.

## Cleanup playbook

Default is **plan**. The agent should present a short list: path, size, why regenerable, precondition, expected gain, risk, rollback. Then ask for approval before `--apply`.

### Preconditions for every cleanup

- Save/close active work; quit or confirm the app/updater is not running.
- `lsof +D <path>` (or targeted `lsof`) shows no open handles; if it shows handles, stop.
- `df`/`vm.swapusage` before; note that free space can move during the operation.
- Prefer a staging move or a cache command with its own safety checks over `rm -rf`.
- After: re-check `df`, `du` of the target, open handles, and the affected app's functionality. Record the net and unexplained difference.

### Known regenerable categories (with conditions)

| Target | Command / method | Preconditions / limits |
|---|---|---|
| Homebrew download/build cache | `brew cleanup --dry-run` first; then `brew cleanup` (or `--prune=all` only with explicit approval) | Does not remove installed bottles/formulae; may remove old versions. Check `brew cleanup --dry-run` output. |
| uv cache | `uv cache prune` (or `--cache-dir ...`) | No active `uv` process holding the cache; `vp-rb4` shows retries fail while a uv process runs. |
| npm/npx cache | `npm cache verify`; remove only `~/.npm/_npx` when no node/npm/npx processes and `lsof` shows no handles | `vp-rb4`: `_npx` was 2.6 GiB and removable when idle; keep project caches unless approved. |
| Old Playwright browser revisions | Remove old revision dirs only when no browser/playwright process uses them; check `.links` and installed revisions | Current revision and any profile data must stay; `vp-zee` kept current Playwright. |
| Whisper model/audio cache | Only model caches that are redownloadable; never user audio recordings | `whisper.cpp` cache contained user recordings; preserve them. |
| Codex Desktop Sparkle update cache | Clear only when Codex Desktop is closed and no updater/autoupdate holds it | `vp-zee`: ChatGPT held `Cache.db` open; preserve active/update caches. |
| `~/.codex/computer-use/.refresh-*` | Remove only older staging copies after ChatGPT/Codex and updater are fully exited; retain newest pair per version and canonical helper/config | `vp-zee`: retention semantics unknown; app-active cleanup was blocked. This is not a routine cache. |
| Old Codex sessions | Use `codex delete --force <uuid>` with `CODEX_HOME` set correctly; back up/export first if the session matters | `vp-yjp`: 526 old sessions deleted (~220 MiB); some return codes were false failures. Do not bulk-delete without a list/backup. |
| Hermes cache | `hermes` cache prune only if the command supports dry-run/preview; otherwise list and approve | `~/.hermes/cache` can be large; keep active sessions/credentials. |
| Old installer DMGs in `~/Downloads` | Verify mount/open files, unmount, then delete only exact files; keep user documents/recordings | `vp-zee`: four DMGs (~0.87 GiB) deleted after verification; Telemost recording and PDFs kept. |
| `~/.cache/uv`, `~/tools/.cache/uv` | `uv cache prune` per cache when idle | `vp-rb4`: two caches; one had active uv processes. |

### Never targets

- `/System/Volumes/VM/*swapfile*`, `/private/var/vm/*`, VM volume, `kernelcore`.
- APFS local snapshots / Time Machine local snapshots without explicit approval.
- `~/.codex/computer-use/.refresh-*` while ChatGPT/Codex/updater is active.
- `~/tools/codex` (owner rule), project deliverables, `~/.npm` project caches, user documents, recordings, unknown Downloads items.
- Any path whose purpose is not understood. "It is a cache" is not enough.

### Cleanup order that works on this machine

1. Stop/avoid large builds and downloads; note current load/swap.
2. Quick status: `df`, `vm.swapusage`, `memory_pressure`, `iostat`, top CPU.
3. List candidates with sizes and open-handle checks; choose the smallest safe win first if disk is critical.
4. Apply one target, verify, record. If free space does not improve or falls again, check swap/VM and background writers before repeating.
5. If disk is critical (< 2 GiB) and safe cache cleanup is blocked: stop builds, save work, avoid large writes, and escalate; do not delete swap or user data to manufacture space.

## Beads / handoff

Create or update one Beads issue per measurement/cleanup pass with:

- machine/date/time, commands, raw values (before/after), logical cores, memory pressure, swap, df/APFS;
- what was observed vs inferred vs unknown;
- exact target, precondition, action, rollback;
- verification: free space, target size, open handles, app smoke test;
- links to relevant issues: `vp-zee` (safe disk cleanup), `vp-yjp` (Ollama/cache pruning), `vp-rb4` (npm/uv), `vp-4s2` (resource spike), `vp-26z` (OMX HUD CPU), `vp-h8d` (launch-services crash).

Do not close an issue until the acceptance criteria are met and the user (or recorded owner rule) accepts the evidence.

## References

- `references/local-evidence.md` — inventory of local md files and Beads issues, key measurements, and the current critical state.
- `scripts/macos-mouse-measure.sh` — read-only timed report.
- `scripts/macos-mouse-cleanup.sh` — read-only cleanup planner (no deletions).
