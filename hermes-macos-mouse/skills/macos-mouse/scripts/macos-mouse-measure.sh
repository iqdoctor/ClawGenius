#!/usr/bin/env python3
"""
macos-mouse-measure.sh - read-only macOS CPU/memory/swap/disk sampler.

Usage:
  macos-mouse-measure.sh [--seconds 60] [--interval 5] [--top 20] [--outdir DIR]

The script never changes system state. It writes a dated report under
~/macos-mouse-runs/<timestamp>/ by default and prints the key lines.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path


def run(cmd: list[str]) -> str:
    try:
        return subprocess.check_output(cmd, text=True, stderr=subprocess.STDOUT, timeout=20)
    except Exception as exc:  # noqa: BLE001 - report, do not fail the whole sample
        return f"ERROR: {exc}"


def sh(cmd: str) -> str:
    return run(["/bin/sh", "-lc", cmd])


def parse_time(value: str) -> float:
    """ps TIME: [[dd-]hh:]mm:ss or [[dd-]hh:]mm.ss."""
    value = value.strip()
    m = re.match(r"^(?:(\d+)-)?(?:(\d+):)?(\d+):(\d+(?:\.\d+)?)$", value)
    if not m:
        return 0.0
    days = int(m.group(1) or 0)
    hours = int(m.group(2) or 0)
    minutes = int(m.group(3))
    seconds = float(m.group(4))
    return days * 86400 + hours * 3600 + minutes * 60 + seconds


def parse_ps() -> dict[int, dict]:
    out = run(["ps", "-A", "-o", "pid=,ppid=,time=,etime=,rss=,comm="])
    procs: dict[int, dict] = {}
    for line in out.splitlines():
        parts = line.split(None, 5)
        if len(parts) < 6:
            continue
        try:
            pid = int(parts[0])
            ppid = int(parts[1])
            cpu_time = parse_time(parts[2])
            rss_kb = int(parts[4])
        except ValueError:
            continue
        procs[pid] = {
            "pid": pid,
            "ppid": ppid,
            "cpu_time_s": cpu_time,
            "rss_kb": rss_kb,
            "command": parts[5].strip(),
        }
    return procs


def parse_swap() -> dict:
    text = sh("sysctl vm.swapusage")
    m = re.search(r"total\s*=\s*([\d.]+)M\s+used\s*=\s*([\d.]+)M\s+free\s*=\s*([\d.]+)M", text)
    if not m:
        return {"raw": text.strip(), "total_mb": None, "used_mb": None, "free_mb": None}
    return {
        "raw": text.strip(),
        "total_mb": float(m.group(1)),
        "used_mb": float(m.group(2)),
        "free_mb": float(m.group(3)),
    }


def parse_mem_pressure() -> dict:
    text = sh("memory_pressure -Q")
    m = re.search(r"free percentage:\s*(\d+)%", text, re.I)
    return {"raw": text.strip(), "free_pct": int(m.group(1)) if m else None}


def parse_vm_stat() -> dict:
    text = sh("vm_stat")
    out = {}
    for key in ("Swapins", "Swapouts"):
        m = re.search(rf"{key}:\s*([\d.]+)", text)
        out[key.lower()] = int(float(m.group(1))) if m else None
    return out


def parse_df() -> dict:
    out = sh("df -k / /System/Volumes/Data")
    vols = []
    for line in out.splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 9:
            try:
                vols.append({
                    "filesystem": parts[0],
                    "size_kb": int(parts[1]),
                    "used_kb": int(parts[2]),
                    "avail_kb": int(parts[3]),
                    "capacity": parts[4],
                    "mount": parts[8],
                })
            except ValueError:
                continue
    return {"raw": out.strip(), "volumes": vols}


def parse_iostat(interval: int) -> dict:
    # iostat -d <interval> 2 prints two intervals; use the last one.
    text = sh(f"iostat -d {interval} 2")
    lines = [ln for ln in text.splitlines() if ln.strip()]
    # Last data row: disk name, KB/t, tps, MB/s
    rows = []
    for ln in lines:
        parts = ln.split()
        nums = parts[1:] if len(parts) == 4 else parts
        if len(nums) == 3 and all(re.fullmatch(r"[\d.]+", x) for x in nums):
            disk = parts[0] if len(parts) == 4 else "disk0"
            rows.append({"disk": disk, "kb_per_transfer": float(nums[0]), "tps": float(nums[1]), "mb_per_s": float(nums[2])})
    return {"raw": text.strip(), "last_intervals": rows[-3:] if rows else []}


def parse_loadavg(text: str) -> str:
    m = re.search(r"load averages:\s*([\d.]+)\s+([\d.]+)\s+([\d.]+)", text)
    return " ".join(m.groups()) if m else text.strip()


def snapshot() -> dict:
    uptime_text = sh("uptime")
    return {
        "utc": datetime.now(timezone.utc).isoformat(),
        "local": datetime.now().astimezone().isoformat(),
        "sw_vers": sh("sw_vers -productVersion; sw_vers -buildVersion").strip(),
        "hardware": sh("sysctl -n hw.ncpu hw.size hw.memsize machdep.cpu.brand_string").strip().splitlines(),
        "uptime": uptime_text.strip(),
        "loadavg": parse_loadavg(uptime_text),
        "swap": parse_swap(),
        "memory_pressure": parse_mem_pressure(),
        "vm_stat": parse_vm_stat(),
        "df": parse_df(),
        "thermal": sh("pmset -g therm").strip(),
        "processes": parse_ps(),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Read-only macOS performance sampler")
    ap.add_argument("--seconds", type=int, default=60)
    ap.add_argument("--interval", type=int, default=5)
    ap.add_argument("--top", type=int, default=20)
    ap.add_argument("--outdir", default=None)
    args = ap.parse_args()

    if shutil.which("ps") is None:
        print("ps not found; this script is macOS-only", file=sys.stderr)
        return 2

    a = snapshot()
    t0 = time.monotonic()
    time.sleep(max(1, args.seconds))
    b = snapshot()
    elapsed = time.monotonic() - t0
    iostat = parse_iostat(args.interval)

    logical = 8
    try:
        logical = max(1, int(b["hardware"][0].strip()))
    except (IndexError, ValueError):
        logical = 8

    # Per-process CPU-time deltas over the measured interval.
    procs = []
    for pid, pb in b["processes"].items():
        pa = a["processes"].get(pid)
        if not pa:
            continue
        d_cpu = max(0.0, pb["cpu_time_s"] - pa["cpu_time_s"])
        d_rss = max(0, pb["rss_kb"] - pa["rss_kb"])
        if d_cpu <= 0 and d_rss <= 0:
            continue
        procs.append({
            "pid": pid,
            "ppid": pb["ppid"],
            "command": pb["command"],
            "delta_cpu_s": round(d_cpu, 3),
            "delta_rss_kb": d_rss,
            "rss_kb": pb["rss_kb"],
        })
    for p in procs:
        p["cpu_pct_of_one_logical_core"] = round(p["delta_cpu_s"] / elapsed / logical * 100, 2)
    procs.sort(key=lambda p: p["delta_cpu_s"], reverse=True)

    # Swap paging counters.
    va, vb = a["vm_stat"], b["vm_stat"]
    swap_delta = {}
    for key in ("swapins", "swapouts"):
        if va.get(key) is not None and vb.get(key) is not None:
            swap_delta[key] = vb[key] - va[key]

    report = {
        "host": {
            "utc_start": a["utc"],
            "utc_end": b["utc"],
            "elapsed_s": round(elapsed, 3),
            "sw_vers": b["sw_vers"],
            "hardware": b["hardware"],
            "loadavg": b["loadavg"],
        },
        "memory": {
            "swap_start": a["swap"],
            "swap_end": b["swap"],
            "memory_pressure_start": a["memory_pressure"],
            "memory_pressure_end": b["memory_pressure"],
            "vm_stat_start": va,
            "vm_stat_end": vb,
            "swap_counters_delta": swap_delta,
        },
        "disk": {"start": a["df"], "end": b["df"], "iostat_last": iostat.get("last_intervals", [])},
        "thermal_start": a["thermal"],
        "thermal_end": b["thermal"],
        "top_cpu_delta": procs[: args.top],
        "notes": [
            "cpu_pct_of_one_logical_core = delta_cpu_time / elapsed / 8 logical CPUs * 100.",
            "High swap usage alone is not current paging; swap_counters_delta is the paging evidence.",
            "df can move concurrently with swap/VM allocation; do not attribute all free-space change to one deletion.",
        ],
    }

    outdir = Path(args.outdir) if args.outdir else Path.home() / "macos-mouse-runs" / datetime.now().strftime("%Y%m%dT%H%M%SZ")
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / "report.json").write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")

    lines = []
    lines.append(f"macos-mouse measurement: {report['host']['utc_start']} -> {report['host']['utc_end']} ({elapsed:.1f}s)")
    lines.append(f"macOS: {b['sw_vers']}")
    lines.append(f"logical CPUs: {logical}; loadavg: {b['loadavg']}")
    lines.append(f"swap: {b['swap'].get('used_mb')}/{b['swap'].get('total_mb')} MiB used, free {b['swap'].get('free_mb')} MiB")
    lines.append(f"memory_pressure free: {b['memory_pressure'].get('free_pct')}%")
    lines.append(f"swap counters delta: {swap_delta}")
    for v in b["df"].get("volumes", []):
        lines.append(f"df {v['mount']}: {v['capacity']} used, avail {v['avail_kb'] // 1024} MiB")
    lines.append("top CPU-time delta (one logical core = 100%):")
    for p in procs[: min(args.top, 15)]:
        lines.append(f"  {p['pid']:>7} {p['cpu_pct_of_one_logical_core']:>7.2f}%  {p['command'][:120]}")
    lines.append(f"iostat: {json.dumps(iostat.get('last_intervals', []), ensure_ascii=False)}")
    lines.append(f"report: {outdir / 'report.json'}")
    text = "\n".join(lines)
    print(text)
    (outdir / "report.txt").write_text(text + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
