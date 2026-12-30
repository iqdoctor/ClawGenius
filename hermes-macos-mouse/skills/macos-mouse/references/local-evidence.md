# Local evidence index — CPU / disk / memory

This is the inventory behind the `macos-mouse` skill. It is a snapshot of local evidence, not a permission to delete anything. Old candidate lists in the diagnostics are historical; only an explicit, current approval authorizes a cleanup.

## 1. Relevant local Markdown files

| File | What it contains | How to use it |
|---|---|---|
| `~/macos-performance-load-diagnostics.md` (297 KB, dated 2026-11-21 onward) | Long diagnostic journal: symptoms, causes, actions, before/after measurements, cleanup inventories, APFS/swap accounting, HUD CPU samples, disk crises. | Source of measured facts and historical results. Read the section matching the current problem; do not treat old candidate lists as current authorization. |
| `~/macos-performance-load-instructions.md` | The reusable procedure (measurement + cleanup steps) that the journal references. | The canonical procedure; the skill condenses it. |
| `~/macos-performance-load-hud-ab-2026-12-05.md` | OMX HUD A/B test: 1.14 vs 1.16 CPU s/60 s, watcher totals, state-root mismatch, caveats. | HUD CPU evidence; separate from system-wide load. |
| `~/AGENTS.md` | Workspace/operator notes, links to the diagnostics and close-session/Scout skills. | Context for how local work is recorded. |
| `~/STATUS-2026-12-06.md` | Close-out status from 2026-12-06. | Historical handoff; not a current system state. |

Other `*.md` files under `~` are mostly course/research material, agent plans, or tool documentation; they are not macOS CPU/disk evidence unless they explicitly mention measurements.

## 2. Relevant Beads issues (`~/.beads`)

| ID | Status | Title / relevance |
|---|---|---|
| `vp-26z` | in_progress | Reduce active-work OMX HUD CPU (#4215). 3–4 HUD, 60 s, per-HUD/aggregate CPU-time, watcher CPU separate, pane heights, memory/swap; 15% per-HUD trigger for V8 profile; cleanup test lanes. |
| `vp-26z.1` | open | HUD version label reads install metadata, not loaded process version. Separate local bug. |
| `vp-4s2` | open (deferred) | Investigate Mac resource spike with active builds and OMX load. 60 s sample: rustc ~61% of one core, coreduetd ~71%, linker ~26%, HUD ~21%, watcher ~18%, WindowServer ~14%, Ghostty ~13%; memory_pressure 66%; swap 7.92/9.22 GB; 15 GB free; no thermal warnings. |
| `vp-cq2` | closed | Disk inventory: safe cleanup candidates. Verified duplicate archives/copies, DMG media, installer package; no deletions. |
| `vp-yjp` | closed | Free disk space by pruning Ollama and caches. Removed qwen2.5:3b, cargo clean 454 MiB (codex target), pip cache; `~/.ollama` 3.6 → 1.8 GiB; df ~ → 4.9 GiB free. Owner: do not touch `~/tools/codex`. |
| `vp-rb4` | open | Free disk space from npm cache and duplicate installers. `~/.npm/_npx` 3.9 GiB, `~/.cache/uv` 3.8 GiB, `~/.npm` 4.6 GiB; uv prune blocked by active uv; 733 MiB–1.7 GiB free at points; do not touch `~/tools/codex`. |
| `vp-zee` | blocked | Review safe disk cleanup candidates on Mac. 84–92 `~/.codex/computer-use/.refresh-*` dirs / ~11 GiB; cleanup 89 old dirs (~9.95 GiB) after app/updater exit; retained newest pair per version; APFS free vs du discrepancy; no snapshots; VM swapfiles not to delete. |
| `vp-4nb` | closed | MacBook battery sleep threshold and hibernation. Relevant to power/thermal baseline, not CPU/disk cleanup. |
| `vp-h8d` | open | Investigate launch-services-helper crash on macOS 13. Crash-loop evidence; not a disk-space issue. |
| `vp-kmx` | open | Track OCR-pilot model downloads and macOS scope. Template for recording model size/license/disk impact before download. |
| `vp-loj` | open | Review remaining Homebrew doctor warnings. Homebrew/cache health; check before `brew cleanup`. |
| `vp-79c` | open | Close-out: qcodex Ollama setup and interactive verification. Ollama model/cache context. |
| `vp-boa`, `vp-bod`, `vp-d6m`, `vp-imi`, `vp-w65` | various | Matched the broad CPU/disk/memory/storage keyword scan but are not CPU/disk measurement tasks (archives, codex-router setup, iCloud Keychain, Codex Router install, session handoff). Keep them out of the performance evidence set. |

Key cross-cutting facts from these issues:

- The machine is a 2017 MacBook Pro 15" (`MacBookPro14,3`), Intel i7-7700HQ, 4 cores/8 threads, 16 GB RAM, ~250 GB SSD, macOS 13.7.8.
- Swap can be nearly full without `memory_pressure` showing critical pressure; high swap usage is not proof of current paging. Use `vm_stat` swap-in/out deltas for paging evidence.
- `du` and APFS `df` can disagree (shared extents, snapshots, VM volume). Use `df` for the free-space decision and `du` for relative path size.
- Disk free can move by several GB during a cleanup because of swap/VM allocation; a before/after `df` difference is not purely the deleted bytes.
- `~/.codex/computer-use/.refresh-*` is updater staging/rollback, not an ordinary cache. Do not delete while ChatGPT/Codex/updater is active; retention semantics are not fully known.
- `~/tools/codex` is off-limits without explicit authorization (`vp-rb4`/`vp-yjp`).
- Current state at 2026-12-30 ~01:25 MSK: `/` and `/System/Volumes/Data` 233 GiB, 211 GiB used, ~86 MiB free (100%); swap 9,695.5/11,008 MiB used, ~1,312.5 MiB free; `memory_pressure` free ~65%; load 45.55/109.25/186.27 on 8 logical CPUs. Later recheck ~01:40 MSK: 2,201 MiB free (81% `/`, 99% Data), swap 7,972.25/9,216 MiB used, memory free 75%, load 17.47/41.15/91.84; 60 s swap counters +65,700 in/+40,610 out. Both are point-in-time; re-measure. The 01:25 state was critical; the 01:40 state is still 99% full on Data with active paging.

## 3. Measured facts worth reusing

- 8 logical CPUs, 16 GB RAM, 233 GiB Data volume; APFS container ~250.7 GB with system/Preboot/Recovery/VM volumes.
- Historical cleanup results:
  - Codex sessions > 2 months: 526 files deleted, ~220 MiB; `codex delete --force` with `CODEX_HOME=/Users/vp/.codex`; some non-zero exits were false failures.
  - Codex Sparkle update cache: 12 GiB → 1.8 GiB (~10.2 GiB) with Codex closed.
  - `~/.codex/computer-use`: 12,782,372 KiB → 483,580 KiB after deleting 89 old staging copies; APFS free 232,857,600 → 6,418,456,576 B (~5.76 GiB net), a gap from `du` that was unexplained.
  - `uv cache prune`: 30,725 files / 1.3 GiB removed; pnpm store 2.0 → 0.925 GiB (larger than reported; unattributed).
  - `~/.npm/_npx`: 24 idle dirs / 2.6 GiB removed after `lsof +D` showed no open files; cache 0 B.
  - Four DMGs in Downloads: 935,325,170 B (~0.87 GiB) removed after mount/unmount and `lsof +D` checks; Telemost recording and PDFs kept.
  - Ollama qwen2.5:3b removed, `~/.ollama` 3.6 → 1.8 GiB; `cargo clean` 454 MiB in `~/tools/codex/codex-rs/target` (owner later said leave `~/tools/codex` alone).
- HUD CPU measurements (separate issue): three HUDs 15.5/19.5/20.6% of one logical CPU, total 55.6%; watcher 13.6%; a later 60.24 s sample: HUD 11.21 s (18.6%), 11.75 s (19.5%), 0.99 s (1.6%), watcher 10.13 s (16.8%). These are per-process samples, not proof of UI stalls.
- Disk crises: 118 MiB free → 411 MiB → 3.7 GiB without cleanup; swap 7,657/7,680 → 2,567.5/4,096 MiB; four 1 GiB swapfiles appeared; swapfiles must not be deleted manually.

## 4. Measurement commands (condensed)

```bash
# context
date -u; sw_vers; sysctl -n hw.ncpu hw.size hw.memsize; uptime
sysctl vm.swapusage
memory_pressure -Q
df -h / /System/Volumes/Data
diskutil apfs list

# CPU interval (not lifetime)
top -l 2 -s 2 -n 15 -o cpu
ps -p PID -o pid,ppid,time,etime,%cpu,rss,command   # sample twice; delta / elapsed / 8

# paging evidence
vm_stat | grep -E 'Swapins|Swapouts'   # sample twice; delta / interval
vm_stat -c 3 5                          # short 5 s intervals

# disk / open handles / snapshots
df -h / /System/Volumes/Data
du -xhd1 ~
du -sh <path>
lsof +L1
lsof +D <path>
tmutil listlocalsnapshots /
diskutil apfs listSnapshots /System/Volumes/Data

# I/O / thermal (process-level I/O often needs sudo and is often unavailable)
iostat -d 2 3
pmset -g therm
sudo powermetrics -s smc -n 1   # only with explicit sudo approval
```

Interpretation rules:

- Load average is a 1/5/15-minute average; it is not CPU utilization and can be high while per-core idle is moderate.
- `ps` `%CPU` is often lifetime/averaged; use CPU-time deltas over a known wall interval.
- High swap used ≠ active paging; `vm_stat` swapout/swapin deltas are the evidence.
- `df` free can change because of swap/VM allocation; record the whole host context and do not attribute all change to a deletion.
- A single short sample is a point-in-time observation; use 60 s+ for conclusions, and separate observed/inference/unknown.

## 5. Cleanup rules (short form)

- Plan first; measure before; get approval; apply one target; verify after; record in Beads.
- Preconditions: save work, close/confirm app and updater, `lsof` no handles on the exact path, understand regeneration/rollback.
- Safe-ish regenerable caches: Homebrew (after dry-run), uv (when idle), npm `_npx` (when idle), old Playwright revisions (current kept), Sparkle update cache (app closed), old Codex sessions (with `codex delete --force`/backup), old installer DMGs (after mount/unmount/lsof).
- Never: swapfiles/VM volume, APFS/Time Machine snapshots, `~/.codex/computer-use/.refresh-*` while active, `~/tools/codex` without approval, user documents/recordings/unknown Downloads, active app caches.
- If free < 2 GiB and safe cleanup is blocked: stop builds, save work, avoid large writes, escalate; do not delete swap or user data to manufacture space.

## 6. Current critical-state note

At the time of writing, the Mac was at ~86 MiB free on both `/` and `/System/Volumes/Data`, swap ~9.7/11.0 GiB used, memory free ~65%, and load in the tens/hundreds. A later recheck (~01:40 MSK) showed 2,201 MiB free (81% `/`, 99% Data), swap 7,972.25/9,216 MiB used, memory free 75%, load 17.47/41.15/91.84, and 60 s of swap counters (+65,700 in/+40,610 out). The immediate priorities are: stop large builds/downloads, save active work, identify background writers with `lsof`/`iostat`, and use only approved regenerable cache targets. Do not run a large cleanup or deletion while another process is writing; re-measure between steps.
