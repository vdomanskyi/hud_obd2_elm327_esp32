#!/usr/bin/env python3
"""Find turn signal bits in a CAN sniffer log.

Usage: python3 tools/can_sniffer/analyze.py can_log.txt
"""

import bisect
import re
import statistics
import sys
from collections import defaultdict

FRAME = re.compile(r"^(\d+) ([0-9A-F]{3}) ((?:[0-9A-F]{2} ?){0,8})\s*$")
MARK = re.compile(r"^# MARK ([NLRH]) (\d+)")
NAMES = {"N": "nothing", "L": "left", "R": "right", "H": "hazard"}


def load(path):
    frames = defaultdict(list)
    marks = []
    with open(path, encoding="utf-8", errors="replace") as f:
        for raw in f:
            raw = raw.strip()
            m = FRAME.match(raw)
            if m:
                data = bytes(int(b, 16) for b in m.group(3).split())
                frames[m.group(2)].append((int(m.group(1)), data))
                continue
            m = MARK.match(raw)
            if m:
                marks.append((int(m.group(2)), m.group(1)))
    return frames, sorted(marks)


def bit_series(samples, byte, bit):
    return [(t, (d[byte] >> bit) & 1) for t, d in samples if len(d) > byte]


def transitions(series):
    return [t for (t, v), (_, prev) in zip(series[1:], series) if v != prev]


def label_of(marks, mark_times, t):
    i = bisect.bisect_right(mark_times, t)
    return marks[i - 1][1] if i else None


def segments(marks, end):
    out = defaultdict(float)
    for (t0, label), (t1, _) in zip(marks, marks[1:] + [(end, None)]):
        out[label] += max(0, t1 - t0) / 1000
    return out


def summary(frames):
    print("== IDs seen ==")
    print(" ID    frames    Hz   changing bytes")
    for fid in sorted(frames):
        s = frames[fid]
        span = (s[-1][0] - s[0][0]) / 1000 or 1
        width = max(len(d) for _, d in s)
        changing = [i for i in range(width) if len({d[i] for _, d in s if len(d) > i}) > 1]
        print(f" {fid}  {len(s):7d}  {len(s) / span:5.1f}   {changing}")
    print()


def blinkers(frames):
    print("== Bits that blink like a turn signal (0.25-0.8 s between changes) ==")
    found = []
    for fid, s in frames.items():
        width = max(len(d) for _, d in s)
        for byte in range(width):
            for bit in range(8):
                tr = transitions(bit_series(s, byte, bit))
                if len(tr) < 6:
                    continue
                gaps = [b - a for a, b in zip(tr, tr[1:])]
                med = statistics.median(gaps)
                if not 250 <= med <= 800:
                    continue
                steady = sum(abs(g - med) <= 0.3 * med for g in gaps) / len(gaps)
                if steady >= 0.7:
                    found.append((len(tr), fid, byte, bit, med, steady))
    for n, fid, byte, bit, med, steady in sorted(found, reverse=True)[:25]:
        print(f" ID {fid} byte {byte} bit {bit}: {n} changes, every {med:.0f} ms, steady {steady:.0%}")
    if not found:
        print(" none")
    print()


def by_marks(frames, marks):
    if not marks:
        print("No MARK lines: press n/l/r/h in the sniffer while switching the turn signals.")
        return
    end = max(s[-1][0] for s in frames.values())
    time_in = segments(marks, end)
    print("== Time per mark ==")
    for label, sec in sorted(time_in.items()):
        print(f" {NAMES[label]:8s} {sec:6.1f} s")
    print()

    mark_times = [t for t, _ in marks]
    rate = defaultdict(lambda: defaultdict(float))
    high = defaultdict(lambda: defaultdict(lambda: [0, 0]))
    for fid, s in frames.items():
        labels = [label_of(marks, mark_times, t) for t, _ in s]
        width = max(len(d) for _, d in s)
        for byte in range(width):
            for bit in range(8):
                key = (fid, byte, bit)
                prev = None
                for (t, d), label in zip(s, labels):
                    if len(d) <= byte:
                        continue
                    v = (d[byte] >> bit) & 1
                    if label:
                        high[key][label][0] += v
                        high[key][label][1] += 1
                        if prev is not None and v != prev:
                            rate[key][label] += 1
                    prev = v

    for label in "LRH":
        if time_in.get(label, 0) < 3:
            continue
        print(f"== Candidates for {NAMES[label]} ==")
        rows = []
        for key, counts in rate.items():
            on = counts[label] / time_in[label]
            off = counts["N"] / time_in["N"] if time_in.get("N") else 0
            if on >= 0.8 and off <= 0.1:
                rows.append((on - off, "blinks", key, on, off))
        for key, levels in high.items():
            on_hi, on_n = levels[label]
            off_hi, off_n = levels["N"]
            if on_n and off_n:
                diff = on_hi / on_n - off_hi / off_n
                if abs(diff) >= 0.8:
                    rows.append((abs(diff), "level", key, on_hi / on_n, off_hi / off_n))
        for score, kind, (fid, byte, bit), on, off in sorted(rows, reverse=True)[:12]:
            unit = "changes/s" if kind == "blinks" else "share of 1"
            print(f" ID {fid} byte {byte} bit {bit}: {kind}, {unit} {on:.2f} vs {off:.2f} with nothing on")
        if not rows:
            print(" none")
        print()


def main():
    if len(sys.argv) != 2:
        print(__doc__.strip())
        sys.exit(1)
    frames, marks = load(sys.argv[1])
    if not frames:
        print("No CAN frames in the log.")
        sys.exit(1)
    summary(frames)
    blinkers(frames)
    by_marks(frames, marks)


if __name__ == "__main__":
    main()
