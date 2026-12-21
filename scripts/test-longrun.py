#!/usr/bin/env python3
"""Long-run stability test for step09 on the interpreter of audit-vblank.py (standard library only).

    python scripts/test-longrun.py [--frames 10000] [--minutes 30] [--bin B --sym S]

1. Every scenario of compare-roms.py runs for `--frames` consecutive frames with
   random but repeatable joystick, FIRE and RESET input.
2. One continuous run of `--minutes` minutes of game time (60 frames a second),
   with a RESET press now and then.
3. A negative control: the same checker must flag a poked invalid state.

Per frame it checks 262 lines, the value ranges of the game variables (BCD,
lives, day, positions, state), and that the game does not freeze (the clock,
state or day keep changing). It proves the logic on an interpreter, not on
Stella and not on hardware.
"""
import argparse
import importlib.util
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("compare", HERE / "compare-roms.py")
cmp = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cmp)
audit = cmp.audit

FREEZE_FRAMES = 2400          # no change of clock/state/day/lives for 40 s = frozen


def bcd_ok(v):
    return (v >> 4) <= 9 and (v & 15) <= 9


class Checked(cmp.Console):
    """Console that keeps no per-frame log, only counters, and checks invariants."""

    def __init__(self, rom, script, frames, sym):
        super().__init__(rom, script, frames)
        self.sym = sym
        self.fail = None
        self.last = None
        self.quiet = 0
        self.stats = dict(frames=0, days=0, lives_lost=0, game_overs=0, title=0)
        self.prev = None

    def var(self, name, size=1):
        a = self.sym[name] - 0x80
        return self.ram[a] if size == 1 else bytes(self.ram[a:a + size])

    def problem(self):
        v = self.var
        if v("GameState") > 3:
            return f"GameState {v('GameState')}"
        if v("Lives") > 5:
            return f"Lives {v('Lives')}"
        day = v("Day")
        if not bcd_ok(day) or day == 0:
            return f"Day {day:02x}"
        if not all(bcd_ok(b) for b in v("Score", 3)):
            return f"Score {v('Score', 3).hex()}"
        if not bcd_ok(v("TimeLeft")) or v("TimeLeft") > 0x60:
            return f"TimeLeft {v('TimeLeft'):02x}"
        distance = v("Distance", 2)
        if not all(bcd_ok(b) for b in distance) or distance > b"\x10\x00":
            return f"Distance {distance.hex()}"
        if v("PlayerX") > 120 or not 0x40 <= v("PlayerY") <= 0x98:
            return f"Player {v('PlayerX')},{v('PlayerY')}"
        if v("Tier") > 4 or v("SunPos") > 27:
            return f"Tier {v('Tier')} SunPos {v('SunPos')}"
        if v("Active") > 1 or v("ObstacleType") > 1:
            return "obstacle flags"
        if v("Active") and 160 <= v("ObstacleX") < 0xF8 and v("GameState") == 0:
            return f"obstacle left active at {v('ObstacleX')}"
        if v("CoinActive") > 1:
            return "coin flag"
        rows = self.ram[self.sym["Rows"] - 0x80 + 11]
        if rows not in (0, 2):
            return f"ENABL byte {rows}"
        return None

    def end_frame(self):
        if self.frame:
            lines = (self.cycles - self.start) // 76
            if self.frame >= 3 and not self.fail:
                if lines != 262:
                    self.fail = (self.frame, f"{lines} lines")
                else:
                    bad = self.problem()
                    if bad:
                        self.fail = (self.frame, bad)
            key = (self.var("GameState"), self.var("Day"), self.var("Lives"), self.var("TimeLeft"))
            if self.prev is not None and key != self.prev:
                self.quiet = 0
                if key[1] != self.prev[1]:
                    self.stats["days"] += 1
                if key[2] < self.prev[2]:
                    self.stats["lives_lost"] += 1
                if key[0] == 1 and self.prev[0] != 1:
                    self.stats["game_overs"] += 1
                if key[0] == 3:
                    self.stats["title"] += 1
            else:
                self.quiet += 1
                if self.quiet > FREEZE_FRAMES and not self.fail:
                    self.fail = (self.frame, f"frozen for {self.quiet} frames in state {key}")
            self.prev = key
            self.stats["frames"] += 1
        if self.frame >= self.frames or self.fail:
            raise cmp.Done
        self.script(self, self.frame)
        self.frame += 1
        self.events = []
        base = self.cycles - self.cycles % 76
        self.cycles -= base
        self.timer = (self.timer[0], self.timer[1] - base)
        self.start = self.cycles - self.cycles % 76


def execute(path, sym_path, name, pokes, styles, seed, frames, reset_every):
    sym = audit.read_sym(sym_path)
    rng = random.Random(seed)
    state = dict(swcha=0xFF, hold=0, fire=0x80)

    def script(console, frame):
        if frame == 3:
            for key, value in pokes.items():
                console.ram[sym[key.split('+')[0]] - 0x80 + int(key.partition('+')[2] or 0)] = value
        if state["hold"] == 0:
            state["swcha"] = rng.choice(styles) << 4 | 0x0F
            state["hold"] = rng.randrange(5, 90)
        state["hold"] -= 1
        if rng.random() < 0.06:
            state["fire"] ^= 0x80
        console.inputs[0x280] = state["swcha"]
        console.inputs[("tia", 0x0C)] = state["fire"]
        pressed = reset_every and frame % reset_every in (reset_every - 50, reset_every - 49)
        console.inputs[0x282] = 0xFE if pressed else 0xFF

    rom = audit.Rom(path)
    console = Checked(rom, script, frames, sym)
    start = rom.byte(0xFFFC) | rom.byte(0xFFFD) << 8
    try:
        console.run(start, -1, limit=10 ** 12)
    except cmp.Done:
        pass
    return name, console.stats, console.fail


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--frames", type=int, default=10000)
    parser.add_argument("--minutes", type=float, default=30)
    parser.add_argument("--bin", default=str(HERE.parent / "build/step09/step09.bin"))
    parser.add_argument("--sym", default=str(HERE.parent / "build/step09/step09.sym"))
    parser.add_argument("--skip-long", action="store_true")
    args = parser.parse_args()
    jobs = [(args.bin, args.sym, name, pokes, styles, seed, args.frames, 700)
            for seed, (name, pokes, styles, _share) in enumerate(cmp.SCENARIOS)]
    long_frames = int(args.minutes * 60 * 60)
    if not args.skip_long:
        jobs.append((args.bin, args.sym, f"continuous-{args.minutes:g}-min", {}, cmp.ANY, 99,
                     long_frames, 20000))
    failed = False
    with ProcessPoolExecutor() as pool:
        futures = [pool.submit(execute, *job) for job in jobs]
        # negative control: an invalid poked state must be flagged
        control = pool.submit(execute, args.bin, args.sym, "negative-control", {"Lives": 9},
                              cmp.ANY, 5, 200, 0)
        for future in futures:
            name, stats, fail = future.result()
            print(f"{name}: {'FAIL ' + str(fail) if fail else 'ok'} {stats}", flush=True)
            failed |= bool(fail)
        name, stats, fail = control.result()
        flagged = bool(fail)
        print(f"{name}: {'flagged as expected: ' + str(fail) if flagged else 'NOT FLAGGED'}", flush=True)
        failed |= not flagged
    if failed:
        sys.exit("FAIL")
    print("PASS: long run")


if __name__ == "__main__":
    main()
