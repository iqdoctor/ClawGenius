#!/usr/bin/env python3
"""
macos-mouse-cleanup.sh - read-only cleanup planner for macOS.

It never deletes anything. It prints current pressure, candidate sizes, and
open-handle checks so an explicit, approved cleanup can be done deliberately.

Usage:
  macos-mouse-cleanup.sh [--include-codex-staging]
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
from pathlib import Path


def sh(cmd: str, timeout: int = 20) -> str:
    try:
        return subprocess.check_output(["/bin/sh", "-lc", cmd], text=True, stderr=subprocess.STDOUT, timeout=timeout)
    except Exception as exc:  # noqa: BLE001
        return f"ERROR: {exc}"


def du(path: str) -> str:
    if not Path(path).exists():
        return "missing"
    out = sh(f"du -sxh '{path}' 2>/dev/null | cut -f1", timeout=60)
    return out.strip() or "?"


def open_handles(path: str) -> str:
    if not Path(path).exists():
        return "n/a"
    out = sh(f"timeout 15 lsof +D '{path}' 2>/dev/null | wc -l", timeout=30)
    try:
        return f"{int(out.strip())} open handles"
    except ValueError:
        return out.strip() or "unknown"


def df_line() -> str:
    return sh("df -h / /System/Volumes/Data").strip()


def swap_line() -> str:
    return sh("sysctl vm.swapusage").strip()


def mem_line() -> str:
    return sh("memory_pressure -Q").strip().splitlines()[-1] if sh("memory_pressure -Q") else "unknown"


def top_cpu(n: int = 12) -> str:
    return sh(f"ps -A -o pid,%cpu,rss,comm | sort -k2 -nr | head -{n}") 


def candidates(include_codex_staging: bool) -> list[tuple[str, str, str, str]]:
    rows = [
        ("Homebrew cache (user)", "~/Library/Caches/Homebrew", "brew cleanup --dry-run first; brew cleanup removes old downloads/versions, not current formula/bottle use."),
        ("Homebrew cache (Homebrew prefix)", "/usr/local/Homebrew/Library/Caches/Homebrew", "Same; requires access to the Homebrew prefix."),
        ("uv cache (home)", "~/.cache/uv", "uv cache prune only when no uv process holds it; vp-rb4 showed retries blocked by active uv."),
        ("uv cache (tools)", "~/tools/.cache/uv", "Same condition; separate cache."),
        ("npm/npx cache", "~/.npm/_npx", "Remove only when no node/npm/npx process and lsof shows no handles; vp-rb4 measured ~2.6 GiB idle."),
        ("Playwright browsers", "~/Library/Caches/ms-playwright", "Keep current revision/profile data; remove only old revisions not referenced by .links."),
        ("Codex Sparkle update cache", "~/Library/Caches/com.openai.codex/org.sparkle-project.Sparkle", "Only with Codex Desktop closed and no updater/autoupdate holding it; vp-zee saw an open Cache.db."),
        ("Hermes cache", "~/.hermes/cache", "Keep active sessions/credentials; prune only via a dry-run/preview command."),
        ("Codex computer-use staging", "~/.codex/computer-use", "NOT routine: .refresh-* are updater rollback/staging. Only after ChatGPT/Codex/updater fully exit; retain newest per version (vp-zee)."),
        ("Codex sessions", "~/.codex/sessions", "Use codex delete --force per session with CODEX_HOME set; back up/export first. Do not bulk-delete."),
        ("Downloads", "~/Downloads", "User data. Verify DMGs/images, unmount, check lsof; keep recordings/PDFs/unknown items."),
        ("Private tmp", "/private/var/tmp", "System temp; inspect before deleting; do not remove active sockets/files."),
    ]
    if include_codex_staging:
        rows.append(("Codex computer-use (staging detail)", "~/.codex/computer-use/.refresh-*", "Only with app/updater closed; retention semantics unknown (vp-zee)."))
    return rows


def main() -> int:
    ap = argparse.ArgumentParser(description="Read-only macOS cleanup planner")
    ap.add_argument("--include-codex-staging", action="store_true")
    args = ap.parse_args()

    print("macos-mouse cleanup planner (read-only; nothing is deleted)")
    print("=" * 72)
    print("df:")
    print(df_line())
    print("\nswap:")
    print(swap_line())
    print("\nmemory:")
    print(mem_line())
    print("\nload:")
    print(sh("uptime").strip())
    print("\ntop current CPU (lifetime %CPU, rough):")
    print(top_cpu())
    print("\nCandidate inventory:")
    for name, path, note in candidates(args.include_codex_staging):
        expanded = Path(path).expanduser()
        print(f"\n- {name}: {expanded}")
        print(f"  size: {du(str(expanded))}")
        print(f"  handles: {open_handles(str(expanded))}")
        print(f"  note: {note}")
    print("\nHomebrew dry-run (read-only):")
    print(sh("brew cleanup --dry-run 2>&1 | tail -40", timeout=60).strip())
    print("\nSnapshots (do not delete without approval):")
    print(sh("tmutil listlocalsnapshots / 2>&1 | head -20; diskutil apfs listSnapshots /System/Volumes/Data 2>&1 | head -20", timeout=30).strip())
    print("\nCritical-state guidance:")
    print("- If free < 2 GiB or swap free is very small: stop builds/downloads, save work, avoid large writes.")
    print("- Do not delete swapfiles, VM volume, snapshots, user data, or active app caches to manufacture space.")
    print("- Apply one target at a time, measure before/after, and record the result in Beads.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
