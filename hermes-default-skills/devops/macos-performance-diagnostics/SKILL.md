---
name: macos-performance-diagnostics
description: "Diagnose and safely clean macOS CPU/swap/disk pressure."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [macos]
metadata:
  hermes:
    tags: [macos, performance, cpu, memory, swap, disk, cleanup, diagnostics]
---

# macOS performance diagnostics

Use this when the user asks why a Mac is slow/hot/swapping/full, before or after a cleanup/build/update, or when `df` is low or load/swap is high. It produces a repeatable measurement record and a conservative cleanup plan. It does not authorize destructive cleanup: every removal is a separate, approved action with before/after checks.

## When to Use

- The user asks why a Mac is slow, hot, swapping, or low on disk.
- A cleanup/build/update is about to run and you need a baseline.
- `df` is low, swap is near full, or load is high for more than a few minutes.
- You need a before/after record for a cleanup or issue.

Do not use it for a single quick `df` when nothing is wrong; use `df -h` and `sysctl vm.swapusage` first.

## Hard safety invariants

1. **Check both handles and processes before deleting.** `lsof` on the exact path shows open files, but no open handles is not proof the app/updater is closed. Check the app/updater process too. If either is active, stop.
2. **Never delete swap files/VM volume/snapshots/active updater staging.** Swap is dynamic and not a cleanup target. APFS/Time Machine snapshots and updater staging/rollback directories are not routine caches; preserve them unless the user explicitly approves and retention semantics are understood.
3. **Do not treat `du` as APFS free space.** Shared extents, snapshots and the VM volume make `du` and `df` disagree. Use `df` for the decision; `du` only for relative path size.
4. **Do not attribute the whole `df` change to a deletion.** Swap expansion/contraction, VM allocation and background writes move free space concurrently. Record the whole host context, not just the deleted bytes.
5. **Prefer recoverable operations.** Use `trash`/a staging move or a vendor command with its own safety checks for unknown targets; reserve irreversible deletion for known regenerable caches with preconditions. "It is a cache" is not enough.
6. **Record before/after; if you cannot, do not delete.** Evidence is the precondition, not an optional extra.
7. **Stop and ask** when the target is ambiguous, the expected gain is small relative to the risk, or an app/updater is active.
8. **Keep the user's coordinator/lanes/sessions alive.** Clean only your temporary test lanes after collecting evidence.

## Measurement procedure

Run one pass with a helper when available; otherwise use the manual protocol. Inspect the helper shebang and use the actual interpreter for invocation and syntax checks; a filename suffix can be misleading. Smoke-test a short requested duration and verify elapsed time and report creation before trusting a full sample.

1. **Context once per sample**
   - `date -u; sw_vers; sysctl -n hw.ncpu hw.memsize; uptime`
   - If `sysctl -n kern.loadavg` is unsupported, parse the three load averages from `uptime` instead of failing the snapshot.
   - `sysctl vm.swapusage`
   - `memory_pressure -Q` (or `memory_pressure | head -20`)
   - `df -h / /System/Volumes/Data`
   - `diskutil apfs list` (container allocation/unallocated)
2. **CPU over an interval, not lifetime**
   - Sample `ps -p PID -o pid,ppid,time,etime,%cpu,rss,command` twice with a known wall interval; compute `CPU% of one logical core = (time_b - time_a) / elapsed / logical_cores * 100`.
   - `top -l 2 -s 2 -n 15 -o cpu`: use the second sample for current load, but it is not a 60 s average. `%CPU` from `ps` is a rough lifetime view.
   - Record PID, PPID, start time, command, and whether the process belongs to the agent/HUD/watcher/updater.
3. **Memory/swap and paging**
   - `vm_stat`: record `Swapins`/`Swapouts` at start/end; delta/interval is paging evidence. High `vm.swapusage` alone is not current paging.
   - `memory_pressure` free percentage and `vm.swapusage` used/free.
   - `top` memory: physical used/free/compressor/wired; note compression and swap, so "free" is not the same as pressure.
4. **Disk**
   - `df` before/after; `diskutil apfs list` for container allocation.
   - `du -xhd1 ~` and targeted `du -sh` for candidates; note hardlinks/shared extents.
   - `lsof +L1` for deleted-but-open files; `lsof +D <path>` for open handles in a target.
   - `tmutil listlocalsnapshots /` and `diskutil apfs listSnapshots /System/Volumes/Data` for snapshots; do not delete without approval.
5. **I/O and thermal**
   - `iostat -d 2 3` or `iostat -c 2 3` for global throughput. On macOS, `iostat` may print three numeric fields without a disk name; accept that. Process-level I/O often needs `sudo fs_usage`/DTrace and may be unavailable; record the limitation, don't guess.
   - `pmset -g therm` for thermal/performance limits; `sudo powermetrics` only with explicit approval.
6. **Cadence**
   - 5–10 s interval; at least 60 s for a stable conclusion; shorter samples are point-in-time observations.
   - Record start/end UTC, elapsed, logical cores, load averages, memory pressure, swap, and free space at both ends. If load/swap changes during the sample, say so; do not blend intervals.
7. **Output contract**
   - `observed`: commands, raw/derived values, timestamps.
   - `inference`: what it plausibly explains, labeled.
   - `unknowns`: what the data cannot answer (e.g. process-level swap cause without I/O attribution).
   - `next`: smallest safe measurement or approval needed.
   - Do not claim a cause from one snapshot. Do not say "cleanup freed X" unless before/after was measured and concurrent swap/VM movement was ruled out.

## Cleanup playbook

Default is **plan**: present path, size, why regenerable, precondition, expected gain, risk, rollback; ask approval before applying.

Preconditions:
- Save/close active work; confirm the app/updater is not running.
- `lsof` on the exact path/target shows no open handles; if handles exist, stop.
- `df`/`vm.swapusage` before; note free space can move during the operation.
- Prefer staging move or a vendor command with safety checks over `rm -rf`.
- After: recheck `df`, target size, open handles, and app functionality; record net and unexplained difference.

Order:
1. Stop/avoid large builds/downloads; note load/swap.
2. Quick status: `df`, `vm.swapusage`, `memory_pressure`, `iostat`, top CPU.
3. List candidates with sizes and open-handle checks; choose the smallest safe win first if disk is critical.
4. Apply one target, verify, record. If free space does not improve or falls again, check swap/VM/background writers before repeating.
5. If disk is critical (<2 GiB) and safe cleanup is blocked: stop builds, save work, avoid large writes, escalate; do not delete swap or user data to manufacture space.

### Never targets
- Swapfiles/VM volume/kernelcore; APFS/Time Machine snapshots without approval; active updater staging while an app/updater is active; `~/tools/codex` and other owner-restricted paths without explicit authorization; project deliverables/user documents/recordings/unknown Downloads; any path whose purpose is not understood.

## References

- `references/cleanup-targets.md` — decision table of known regenerable categories with preconditions and limits; use it to avoid treating an unknown path as a cache.
