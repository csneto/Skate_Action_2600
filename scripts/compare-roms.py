#!/usr/bin/env python3
"""Frame-by-frame comparison of two builds (standard library only).

    python scripts/compare-roms.py build/step08/step08.bin build/step09/step09.bin \
        build/step09/step09.sym [--frames N]

Both ROMs run on the interpreter of audit-vblank.py with the same joystick,
FIRE, RESET and RAM pokes. For every frame it compares the number of lines,
each TIA write on the visible lines (line, cycle, register, value), the screen
position of the two players whenever they draw something, and the game RAM.
Object positions are modelled from RESPx/HMPx/HMOVE, so the two builds may
position a sprite with different code. This is not a TIA emulator: it proves
equivalence between two builds, not that the picture is right.
"""
import argparse
import importlib.util
import random
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("audit", HERE / "audit-vblank.py")
audit = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(audit)

VSYNC, VBLANK, WSYNC, GRP0, GRP1 = 0, 1, 2, 0x1B, 0x1C
RESP0, RESP1, HMP0, HMP1, HMOVE, HMCLR = 0x10, 0x11, 0x20, 0x21, 0x2A, 0x2B
MOVING = {RESP0, RESP1, 0x14, HMP0, HMP1, 0x24, HMOVE, HMCLR, WSYNC, VSYNC, VBLANK}
AUDIO = set(range(0x15, 0x1B))   # sound is tested by test-sound.py

OF_PLAYER = {0x04: 0, 0x05: 1, 0x06: 0, 0x07: 1, 0x0B: 0, 0x0C: 1}   # NUSIZ, COLUP, REFP

COLUPF = 0x08


class Done(Exception):
    pass


class Console(audit.Cpu):
    def __init__(self, rom, script, frames):
        super().__init__(rom)
        self.script, self.frames = script, frames
        self.frame, self.start, self.vsync, self.vblank = 0, 0, 0, 2
        self.timer = (0, 0)
        self.pos, self.hm = [0, 0], [0, 0]
        self.events, self.log = [], []
        self.graphics = [[0, 0], [0, 0]]    # last two GRPx writes (VDEL)
        self.attributes = {}
        self.playfield = [0, 0, 0]
        self.inputs = {0x280: 0xFF, 0x282: 0xFF, ('tia', 0x0C): 0x80}

    def rd(self, a):
        if (a & 0x1FFF) == 0x0284:
            n, written = self.timer
            t = self.cycles - written - 1
            if t < n * 64:
                return max(0, n - 1 - t // 64)
            return (0xFF - (t - n * 64)) & 0xFF
        return super().rd(a)

    def wr(self, a, v):
        a &= 0x1FFF
        if a == 0x0296:
            self.timer = (v, self.cycles)
            return
        super().wr(a, v)
        if a & 0x1080:
            return
        reg = a & 0x3F
        line, cycle = (self.cycles - self.start) // 76, (self.cycles - self.start) % 76
        if reg == VSYNC:
            if v & 2 and not self.vsync:
                self.end_frame()
            self.vsync = v & 2
        elif reg == VBLANK:
            self.vblank = v & 2
        elif reg in (RESP0, RESP1):
            clock = cycle * 3
            self.pos[reg - RESP0] = 3 if clock < 68 else (clock - 68 + 5) % 160
        elif reg in (HMP0, HMP1):
            self.hm[reg - HMP0] = v >> 4
        elif reg == HMCLR:
            self.hm = [0, 0]
        elif reg == HMOVE:
            for i in (0, 1):
                move = self.hm[i] - 16 if self.hm[i] > 7 else self.hm[i]
                self.pos[i] = (self.pos[i] - move) % 160
        if reg in (0x0D, 0x0E, 0x0F):
            self.playfield[reg - 0x0D] = v
        if reg in OF_PLAYER or reg in (0x25, 0x26):
            self.attributes[reg] = v
        if reg in (GRP0, GRP1):
            self.graphics[reg - GRP0] = [self.graphics[reg - GRP0][1], v]
        if reg not in MOVING and reg not in AUDIO and reg < 0x2D and not self.vblank:
            # Colour, reflection and size of a player are compared while it has
            # something to draw: as events when they change, and with each GRPx.
            player = OF_PLAYER.get(reg)
            if player is not None:
                if not self.drawing(player):
                    return
            where = None
            if reg == COLUPF and not any(self.playfield):
                cycle = None            # no playfield on this line to recolour
            if reg in (GRP0, GRP1) and self.drawing(reg - GRP0):
                i = reg - GRP0
                where = (self.pos[i],) + tuple(self.attributes.get(r) for r in (0x04 + i, 0x06 + i, 0x0B + i))
            self.events.append((line, cycle, reg, v, where))

    def drawing(self, player):
        """Non-zero graphics on screen now (the delayed copy under VDEL)."""
        delayed = self.attributes.get(0x25 + player, 0) & 1
        return self.graphics[player][0 if delayed else 1] != 0

    def end_frame(self):
        if self.frame:
            lines = (self.cycles - self.start) // 76
            self.log.append((lines, self.events, bytes(self.ram)))
        if self.frame >= self.frames:
            raise Done
        self.script(self, self.frame)
        self.frame += 1
        self.events = []
        # keep numbers small: rebase the clock and the running timer
        base = self.cycles - self.cycles % 76
        self.cycles -= base
        self.timer = (self.timer[0], self.timer[1] - base)
        self.start = self.cycles - self.cycles % 76


def run(path, script, frames):
    rom = audit.Rom(path)
    console = Console(rom, script, frames)
    reset = rom.byte(0xFFFC) | rom.byte(0xFFFD) << 8
    try:
        console.run(reset, -1, limit=10 ** 12)
    except Done:
        pass
    return console.log


def make_script(sym, pokes, seed, styles, reset=True):
    """Random but repeatable inputs; `pokes` is applied at frame 3."""
    rng = random.Random(seed)
    state = dict(swcha=0xFF, hold=0, fire=0x80)

    def script(console, frame):
        if frame == 3:
            for name, value in pokes.items():
                address = sym[name.split('+')[0]] - 0x80 + int(name.partition('+')[2] or 0)
                console.ram[address] = value
        if state['hold'] == 0:
            state['swcha'] = rng.choice(styles) << 4 | 0x0F
            state['hold'] = rng.randrange(5, 90)
        state['hold'] -= 1
        if rng.random() < 0.06:
            state['fire'] ^= 0x80
        console.inputs[0x280] = state['swcha']
        console.inputs[('tia', 0x0C)] = state['fire']
        console.inputs[0x282] = 0xFE if reset and frame % 700 in (650, 651, 652) else 0xFF

    return script


ANY = [0xF, 0x7, 0xB, 0xD, 0xE, 0x5, 0x6, 0x9, 0xA, 0x3, 0xC, 0x0]  # all nibbles
RIGHT = [0x7, 0x7, 0x7, 0x6, 0x5, 0xF]
LEFT = [0xB, 0xB, 0xA, 0x9, 0xF]

SCENARIOS = [  # name, pokes, joystick styles, share of the frames
    ("day-1", {}, ANY, 4),
    ("fast", {"PlayerX": 112}, RIGHT, 2),
    ("left-edge", {"PlayerX": 4}, LEFT, 2),
    ("near-house", {"Distance": 0x01, "Distance+1": 0x20, "PlayerX": 100}, RIGHT, 2),
    ("nightfall", {"TimeLeft": 0x04}, ANY, 1),
    ("day-12-lives", {"Day": 0x12, "Tier": 4, "Lives": 5, "Score+1": 0x19, "Score+2": 0x90}, ANY, 2),
    ("last-life", {"Lives": 1}, ANY, 2),
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("old")
    parser.add_argument("new")
    parser.add_argument("sym", help="symbols of the new build (RAM layout)")
    parser.add_argument("--frames", type=int, default=200, help="frames per share")
    parser.add_argument("--ignore", default="XStart,PosePtr:2,ColorPtr:2,Digit:12",
                        help="scratch and ROM pointers not compared (NAME[:BYTES])")
    parser.add_argument("--no-reset", action="store_true",
                        help="never press RESET (builds up to step08 ignore it, a bug fixed in step09)")
    args = parser.parse_args()
    sym = audit.read_sym(args.sym)
    skip = set()
    ignore = args.ignore + (",ResetHeld" if args.no_reset else "")   # part of the same fix
    for item in ignore.split(','):
        name, _, size = item.partition(':')
        skip.update(range(sym[name] - 0x80, sym[name] - 0x80 + int(size or 1)))
    keep = [i for i in range(sym['DoorX'] - 0x80 + 1) if i not in skip]
    total = 0
    for seed, (name, pokes, styles, share) in enumerate(SCENARIOS):
        frames = args.frames * share
        old, new = (run(p, make_script(sym, pokes, seed, styles, not args.no_reset), frames)
                    for p in (args.old, args.new))
        for n, (a, b) in enumerate(zip(old, new), 1):
            problem = None
            if a[0] != b[0]:
                problem = f"lines {a[0]} != {b[0]}"
            elif a[1] != b[1]:
                i = next((i for i, (x, y) in enumerate(zip(a[1], b[1])) if x != y), min(len(a[1]), len(b[1])))
                problem = (f"TIA (line, cycle, reg, value, x): {a[1][i:i + 3]} != {b[1][i:i + 3]}")
            else:
                bad = [(hex(0x80 + i), a[2][i], b[2][i]) for i in keep if a[2][i] != b[2][i]]
                if bad:
                    problem = f"RAM (address, old, new): {bad[:6]}"
            if problem:
                raise SystemExit(f"FAIL {name}, frame {n}: {problem}")
        lines = {frame[0] for frame in new[2:]}
        state = new[-1][2]
        print(f"{name}: {len(new)} frames identical, lines {sorted(lines)}, "
              f"day {state[sym['Day'] - 128]:02x}, state {state[sym['GameState'] - 128]}", flush=True)
        total += len(new)
    print(f"PASS: {total} frames identical")


if __name__ == "__main__":
    main()
