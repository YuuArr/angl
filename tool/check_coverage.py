"""Cek coverage Flutter dari coverage/lcov.info.

Kode yang hanya bisa jalan dengan kamera dan ML Kit sungguhan tidak dihitung,
karena tidak bisa diuji tanpa perangkat.

Pakai: python3 tool/check_coverage.py [batas_minimum_persen]
"""

import sys
from collections import defaultdict
from pathlib import Path

DEVICE_ONLY = {
    "lib/features/pose/pose_session.dart",
    "lib/features/aim/object_session.dart",
    "lib/features/pose/camera_image_input.dart",
    "lib/features/pose/pose_overlay.dart",
}


def main() -> int:
    minimum = float(sys.argv[1]) if len(sys.argv) > 1 else 80.0
    lines: dict[str, list[int]] = defaultdict(lambda: [0, 0])
    current = ""
    for line in Path("coverage/lcov.info").read_text().splitlines():
        if line.startswith("SF:"):
            current = line[3:].strip()
        elif line.startswith("DA:") and current not in DEVICE_ONLY:
            lines[current][0] += 1
            lines[current][1] += int(line.split(",")[1]) > 0

    total = sum(t for t, _ in lines.values())
    hit = sum(h for _, h in lines.values())
    percent = 100 * hit / total if total else 0.0
    print(f"Coverage Flutter (tanpa kode perangkat): {hit}/{total} = {percent:.1f}%")
    if percent < minimum:
        print(f"Di bawah batas {minimum:.0f}%")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
