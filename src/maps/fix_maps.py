#!/usr/bin/env python3
import sys
from pathlib import Path

MAPS_DIR = Path(__file__).parent / "maps"
FILES = ["map1.bin", "map2.bin", "map3.bin"]
WIDTH = 21
HEIGHT = 21
MASK = 0x3F  # bits 0-5

# Patterns: (search_lower6, replace_lower6)
ROW_PATTERN = ([0x1f, 0x1d, 0x1f], [0x21, 0x1d, 0x20])  # 31,29,31 -> 33,29,32
COL_PATTERN = ([0x1e, 0x1c, 0x1e], [0x1f, 0x1c, 0x1e])  # 30,28,30 -> 31,28,30

def process_file(path: Path):
    data = bytearray(path.read_bytes())
    if len(data) != WIDTH * HEIGHT:
        print(f"  WARNING: {path.name} is {len(data)} bytes, expected {WIDTH*HEIGHT}")
        return

    def idx(r, c): return r * WIDTH + c

    # Row scan (horizontal): 31 29 31 -> 33 29 32 (preserving upper 2 bits)
    row_changes = 0
    for r in range(HEIGHT):
        for c in range(WIDTH - 2):
            i = idx(r, c)
            if (data[i]   & MASK) == ROW_PATTERN[0][0] and \
               (data[i+1] & MASK) == ROW_PATTERN[0][1] and \
               (data[i+2] & MASK) == ROW_PATTERN[0][2]:
                # Preserve upper 2 bits, replace lower 6
                data[i]   = (data[i]   & ~MASK) | ROW_PATTERN[1][0]
                data[i+1] = (data[i+1] & ~MASK) | ROW_PATTERN[1][1]
                data[i+2] = (data[i+2] & ~MASK) | ROW_PATTERN[1][2]
                row_changes += 1

    # Column scan (vertical): 30 28 30 -> 31 28 30 (preserving upper 2 bits)
    col_changes = 0
    for c in range(WIDTH):
        for r in range(HEIGHT - 2):
            i0, i1, i2 = idx(r, c), idx(r+1, c), idx(r+2, c)
            if (data[i0] & MASK) == COL_PATTERN[0][0] and \
               (data[i1] & MASK) == COL_PATTERN[0][1] and \
               (data[i2] & MASK) == COL_PATTERN[0][2]:
                data[i0] = (data[i0] & ~MASK) | COL_PATTERN[1][0]
                data[i1] = (data[i1] & ~MASK) | COL_PATTERN[1][1]
                data[i2] = (data[i2] & ~MASK) | COL_PATTERN[1][2]
                col_changes += 1

    path.write_bytes(data)
    print(f"  {path.name}: {row_changes} row replacements, {col_changes} column replacements")

def main():
    for fname in FILES:
        fpath = MAPS_DIR / fname
        if fpath.exists():
            print(f"Processing {fname}...")
            process_file(fpath)
        else:
            print(f"  {fname}: NOT FOUND")

if __name__ == "__main__":
    main()