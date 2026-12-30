import argparse
import datetime
import fcntl
import itertools
import json
import logging
from logging.handlers import RotatingFileHandler
import os
from pathlib import Path
import platform
import sys
import time


class DurableLog(RotatingFileHandler):
    def __init__(self, path, max_bytes=8 * 1024 * 1024, backups=3):
        super().__init__(path, maxBytes=max_bytes, backupCount=backups, encoding="utf-8")
        self.setFormatter(logging.Formatter("%(message)s"))

    def emit(self, record):
        super().emit(record)
        self.flush()
        os.fdatasync(self.stream.fileno())

    def handleError(self, record):
        # Disk/write failures must fail the service, not silently discard samples.
        raise


def read_text(path, errors):
    try:
        return path.read_text().strip()
    except OSError as error:
        errors[str(path)] = str(error)
        return None


def read_int(path, errors):
    value = read_text(path, errors)
    return None if value is None else int(value)


def temperatures(directory, errors):
    return {
        path.stem: read_int(path, errors)
        for path in sorted(directory.glob("temp[0-9]*_input"))
    }


def collect_gpu(sys_root=Path("/sys")):
    errors = {}
    devices = []
    for card in sorted((sys_root / "class/drm").glob("card[0-9]*")):
        if not card.name[4:].isdigit():
            continue
        device = card / "device"
        if (device / "driver").resolve().name != "amdgpu":
            continue
        fields = {
            "busy_percent": "gpu_busy_percent",
            "vram_used_bytes": "mem_info_vram_used",
            "vram_total_bytes": "mem_info_vram_total",
            "gtt_used_bytes": "mem_info_gtt_used",
            "gtt_total_bytes": "mem_info_gtt_total",
        }
        data = {
            "card": card.name,
            "pci_device": device.resolve().name,
            **{key: read_int(device / filename, errors) for key, filename in fields.items()},
            "temperature_mC": {},
            "power_uW": {},
        }
        for sensor in sorted((device / "hwmon").glob("hwmon*")):
            data["temperature_mC"][sensor.name] = temperatures(sensor, errors)
            data["power_uW"][sensor.name] = {
                path.stem: read_int(path, errors)
                for path in sorted(sensor.glob("power[0-9]*_average"))
            }
        devices.append(data)
    return {"devices": devices, "read_errors": errors}


def collect_host(proc_root=Path("/proc"), sys_root=Path("/sys")):
    errors = {}
    memory_fields = {
        "MemTotal", "MemAvailable", "MemFree", "SwapTotal", "SwapFree",
        "Dirty", "Writeback", "CommitLimit", "Committed_AS",
    }
    memory = {}
    text = read_text(proc_root / "meminfo", errors)
    if text is not None:
        for line in text.splitlines():
            key, value = line.split(":", 1)
            if key in memory_fields:
                memory[key] = int(value.split()[0])
    counters = {}
    text = read_text(proc_root / "vmstat", errors)
    if text is not None:
        for line in text.splitlines():
            key, value = line.split()
            if key in {"oom_kill", "pgmajfault", "pswpin", "pswpout", "allocstall_normal"}:
                counters[key] = int(value)
    cpu_temperatures = {}
    for sensor in sorted((sys_root / "class/hwmon").glob("hwmon*")):
        if read_text(sensor / "name", errors) == "k10temp":
            cpu_temperatures[sensor.name] = temperatures(sensor, errors)
    return {
        "memory_kB": memory,
        "vmstat": counters,
        "loadavg": read_text(proc_root / "loadavg", errors),
        "pressure": {
            name: read_text(proc_root / "pressure" / name, errors)
            for name in ("cpu", "memory", "io")
        },
        "cpu_temperature_mC": cpu_temperatures,
        "read_errors": errors,
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description="Durable, size-limited GPU/host crash telemetry")
    parser.add_argument("--mode", choices=("host", "gpu"), required=True)
    parser.add_argument("--directory", type=Path, default=Path(
        os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local/state"))
    ) / "gpu-diagnostics/continuous")
    parser.add_argument("--interval", type=float, default=2.0)
    parser.add_argument("--samples", type=int, help="Stop after this many samples; default: continuous")
    args = parser.parse_args(argv)
    if not 0 < args.interval < float("inf"):
        parser.error("--interval must be a finite positive number")
    if args.samples is not None and args.samples < 1:
        parser.error("--samples must be positive")

    os.umask(0o077)
    args.directory.mkdir(parents=True, exist_ok=True, mode=0o700)
    with (args.directory / f".{args.mode}.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            print(f"{args.mode} collector already running in {args.directory}", file=sys.stderr)
            return 75
        handler = DurableLog(args.directory / f"{args.mode}.jsonl")
        logger = logging.Logger(args.mode, level=logging.INFO)
        logger.addHandler(handler)
        boot_id = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
        collect = collect_host if args.mode == "host" else collect_gpu
        sequence = itertools.count() if args.samples is None else range(args.samples)
        try:
            for index in sequence:
                if index:
                    time.sleep(args.interval)
                sample = {
                    "time_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="milliseconds"),
                    "monotonic_ns": time.monotonic_ns(),
                    "boot_id": boot_id,
                    "kernel": platform.release(),
                    "mode": args.mode,
                    **collect(),
                }
                logger.info(json.dumps(sample, separators=(",", ":")))
        finally:
            handler.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
