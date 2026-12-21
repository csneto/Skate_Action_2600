#!/usr/bin/env python3
"""Sound checks for step09 on the 6507 interpreter (standard library only).

    python scripts/test-sound.py [build/step09/step09.bin build/step09/step09.sym]

Records the audio registers at the end of every frame and checks each effect
(tone, length, pitch), the priorities, the 10-second alert and silence after
RESET and a new day. It checks the register values, not how they sound.
"""
import importlib.util
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
_spec = importlib.util.spec_from_file_location("compare", ROOT / "scripts/compare-roms.py")
cmp = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cmp)

ROM = sys.argv[1] if len(sys.argv) > 1 else ROOT / "build/step09/step09.bin"
SYM = cmp.audit.read_sym(sys.argv[2] if len(sys.argv) > 2 else ROOT / "build/step09/step09.sym")
CHECKS = []


class Recorder(cmp.Console):
    audio = None

    def wr(self, a, v):
        if not a & 0x1080 and (a & 0x3F) in cmp.AUDIO and (a & 0x1FFF) != 0x0296:
            self.audio[a & 0x3F] = v
        super().wr(a, v)


def run(frames, pokes, fire=(), reset=(), pokes_at=3):
    """Returns per frame (AUDC0, AUDF0, AUDV0, AUDV1, AUDF1); index = frame number."""
    out = [None]

    def script(console, frame):
        if frame:
            r = console.audio
            out.append((r.get(0x15, 0), r.get(0x17, 0), r.get(0x19, 0), r.get(0x1A, 0), r.get(0x18, 0)))
        if frame == pokes_at:                    # past the title screen
            for name, value in {"GameState": 0, **pokes}.items():
                base, _, offset = name.partition('+')
                console.ram[SYM[base] - 0x80 + int(offset or 0)] = value
        console.inputs[('tia', 0x0C)] = 0x00 if frame in fire else 0x80
        console.inputs[0x282] = 0xFE if frame in reset else 0xFF

    rom = cmp.audit.Rom(ROM)
    console = Recorder(rom, script, frames)
    console.audio = {}
    try:
        console.run(rom.byte(0xFFFC) | rom.byte(0xFFFD) << 8, -1, limit=10 ** 12)
    except cmp.Done:
        pass
    return out


def check(name, got, want):
    if got != want:
        raise SystemExit(f"FAIL {name}: got {got}, expected {want}")
    CHECKS.append(name)


def bursts(out, channel=2):
    """(first frame, length) of each stretch with volume on."""
    result, start = [], None
    for n in range(1, len(out)):
        on = out[n][channel] != 0
        if on and start is None:
            start = n
        if not on and start is not None:
            result.append((start, n - start))
            start = None
    if start is not None:
        result.append((start, len(out) - start))
    return result


def effect(name, out, tone, length, pitches):
    found = bursts(out)
    check(name + ": one burst of the right length", [b[1] for b in found], [length])
    first = found[0][0]
    frames = out[first:first + length]
    check(name + ": tone", {f[0] for f in frames}, {tone})
    check(name + ": pitch", [f[1] for f in frames], pitches)


def pitch(length, mask, base):
    return [(left & mask) ^ base for left in range(length - 1, -1, -1)]


QUIET = {"CoinTrigger": 200}

check("no event, no effect", bursts(run(40, {})), [])
# Start tune (D09-13): 8 notes of 8 frames in the first second of a new game (the
# last one gets 4 and repeats the one before, so the ending is held).
out = run(150, {})
tune = bursts(out, 3)
check("start tune: one second", [length for _, length in tune], [60])
notes = [out[n][4] for n in range(tune[0][0], tune[0][0] + tune[0][1])]
check("start tune: notes", [notes[i] for i in (4, 12, 20, 28, 36, 44, 52, 58)],
      [19, 23, 19, 14, 17, 22, 19, 19])
# Arrival tune (D09-11/13): 15 notes of 4 frames, then silence while the screen stays.
out = run(200, {"Distance": 0, "Distance+1": 1, "TimeLeft": 0x55})
tune = bursts(out, 3)
check("arrival tune: one second, once", [length for _, length in tune], [60])
notes = [out[n][4] for n in range(tune[0][0], tune[0][0] + tune[0][1])]
check("arrival tune: notes", notes[1::4], [29, 23, 19, 23, 22, 17, 14, 17, 19, 15, 12, 15, 14, 14, 14])
check("arrival: no effect on channel 0", bursts(out), [])
check("no tune on later days", bursts(run(100, {"TimeLeft": 0x55}), 3), [])
effect("jump", run(60, {}, fire=range(10, 14)), 12, 12, pitch(12, 0x0F, 0x10))
coin = dict(CoinActive=1, CoinX=30, CoinY=96)
effect("coin 40", run(50, dict(coin, CoinType=0)), 4, 14, pitch(14, 0x08, 0x04))
effect("coin 100", run(50, dict(coin, CoinType=1)), 4, 20, pitch(20, 0x04, 0x02))
fence = dict(Active=1, ObstacleX=36, ObstacleY=96, ObstacleType=1)
effect("crash", run(60, fence), 8, 20, pitch(20, 0x00, 0x08))
effect("extra life", run(60, dict(coin, CoinType=1, **{"Score+1": 0x19, "Score+2": 0x50})),
       4, 31, pitch(31, 0x06, 0x06))
effect("nightfall", run(120, {"TimeLeft": 1}), 6, 31, pitch(31, 0x18, 0x1F))
over = run(120, dict(fence, Lives=1))
tones = [f[0] for f in over[1:] if f[2]]
check("last life: crash (until the fall ends) then GAME OVER", tones, [8] * 15 + [6] * 31)

check("GAME OVER by nightfall: no tune", bursts(run(120, {"TimeLeft": 1, "SecFrames": 30}), 3)[1:], [])
# Alert: one beep as each of the last ten seconds starts, none at 11 or 0.
out = run(760, {"TimeLeft": 0x12, "SecFrames": 0, "WorldGap": 0, "Active": 0, "Protection": 255})
beeps = bursts(out, 3)
check("alert: ten beeps", [length for _, length in beeps], [8] * 10)
check("alert: one a second", [b[0] - a[0] for a, b in zip(beeps, beeps[1:])], [60] * 9)
check("alert: first at 10 s", beeps[0][0] in (123, 124, 125), True)
# A crash mutes the alert while it plays.
out = run(40, dict(fence, TimeLeft=6, SecFrames=58))
crash = [n for n in range(1, len(out)) if out[n][2] and out[n][0] == 8]
check("crash mutes the alert", (len(crash) > 0, [out[n][3] for n in crash[1:]]), (True, [0] * (len(crash) - 1)))
# A higher effect replaces a lower one; a lower one does not cut a higher one.
out = run(60, fence, fire=range(20, 24))
check("jump does not cut the crash", [out[f][0] for f, _ in bursts(out)], [8])
# RESET and the next day silence both channels.
out = run(30, {}, fire=range(10, 14), reset=range(15, 18))
check("RESET silences", [length < 12 for _, length in bursts(out)], [True])
out = run(130, {"Distance": 0, "Distance+1": 1}, fire=range(80, 84))
check("next day is silent", [b for b in bursts(out) if b[0] > 40], [])
print(f"PASS: {len(CHECKS)} sound checks")
