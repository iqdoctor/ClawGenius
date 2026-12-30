# Cleanup targets: decision table

Use only when the skill's preconditions are met: save/close active work, app/updater not running, `lsof` shows no open handles, before/after measurements recorded. A target is not cleanup just because it is a cache. Prefer a staging move or a vendor command with safety checks over `rm -rf`.

| Target | Method / command | Preconditions | Limits / never |
|---|---|---|---|
| Homebrew download/build cache | `brew cleanup --dry-run` first; then `brew cleanup` (`--prune=all` only with explicit approval) | No active Homebrew/formula build; inspect the dry-run | Does not remove installed bottles/formulae; may remove old versions. Never remove the active bottle/current version without confirmation. |
| uv cache | `uv cache prune` or per-cache prune | No active `uv` process holding the cache; `lsof`/process check | Does not remove project environments; keep project caches unless approved. |
| npm/npx cache | `npm cache verify`; remove only `~/.npm/_npx` when idle | No node/npm/npx process; no open handles; measure size first | Keep project caches. Do not delete `~/.npm` wholesale. |
| Playwright old browser revisions | Remove old revision dirs only when no browser/Playwright process uses them; inspect `.links`/installed revisions | Current revision and profile data stay; no active browser | Do not delete the current revision or user profile data. |
| Whisper model/audio cache | Remove only redownloadable model caches | No active transcription; identify model vs user audio | Never delete user audio recordings or transcripts. |
| Codex Desktop Sparkle update cache | Clear only when Codex Desktop is closed and no updater/autoupdate holds it | App/updater process check; `lsof` on cache files | Preserve active/update caches; do not touch updater staging/rollback while an app is active. |
| Old Codex sessions | `codex delete --force <uuid>` with `CODEX_HOME` set correctly; list/back up first | Session matters? Back up/export if so; verify UUID/date | Do not bulk-delete; some delete commands can return false failures. Verify DB/file effects. |
| Hermes cache | Prune only via a dry-run/preview command; otherwise list and approve | No active Hermes sessions/credentials needing the cache | Keep active sessions/credentials; `~/.hermes/cache` may be large but not all disposable. |
| Old installer DMGs in `~/Downloads` | Verify mount/open files, unmount, delete exact files | No open handles; purpose understood | Keep user documents, recordings, PDFs, unknown items. `~/Downloads` is user data by default. |
| Generic `~/Library/Caches` entry | Inspect purpose, size, open handles; prefer the vendor's own clean command | Purpose understood; no active app/data | Unknown cache is not a target. Do not delete shared/system caches. |
| `~/Downloads` generally | Per-file review; exact verified archives/images only | No open handles; purpose understood | Default user data; never bulk-delete. |
| `/private/var/tmp` | Inspect; remove only exact stale files with no open handles | No active sockets/files | System temp can hold active state; be conservative. |

## Always measure before/after

- Record `df`/`vm.swapusage` before and after, plus target size and open-handle count.
- After one target, recheck free space and app functionality. If free space does not improve or falls again, check swap/VM/background writers before repeating.
- Do not attribute the whole `df` change to the deletion; swap/VM allocation and background writes move free space concurrently.

## Never targets

- Swapfiles/VM volume/kernelcore; APFS/Time Machine snapshots without explicit approval; active updater staging while an app/updater is active; owner-restricted paths such as `~/tools/codex` without authorization; project deliverables, user documents, recordings, and unknown Downloads.
