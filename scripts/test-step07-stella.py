"""Directed Stella debugger tests for step07 (standard library only).

1. Builds a test variant of step07 with FORCE_SLOW (1 px per frame everywhere)
   and runs the inherited step05 and step06 cases on it: that behaviour must not
   change.
2. Runs the Stage 07 cases on the real step07 ROM.

Usage, from the repository root, after scripts/build.ps1 -Target step07:

    python scripts/test-step07-stella.py

STELLA_PATH and DASM_PATH select the tools. Results are kept in build/step07/.
"""
import importlib.util
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REAL = ROOT / "build/step07/step07.bin"
SLOW = ROOT / "build/step07/slow/step07.bin"
DASM = os.environ.get("DASM_PATH") or str(ROOT / ".tools/dasm/expanded/dasm.exe")


def build_slow():
    SLOW.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([DASM, str(ROOT / "src/step07_world_motion.asm"), "-f3", "-DFORCE_SLOW=1",
                    f"-o{SLOW}", f"-s{SLOW.with_suffix('.sym')}"], check=True, capture_output=True)


build_slow()
os.environ["SKATE_ROM"] = str(SLOW)
_spec = importlib.util.spec_from_file_location("suite06", ROOT / "scripts/test-step06-stella.py")
s6 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(s6)
h = s6.h
h.SCRATCH = 0xED
h.RAMP_PATTERNS = [0xc0, 0xc0, 0xf0, 0xfc, 0xcf, 0xc3, 0xc3, 0xf3, 0xff, 0xcf, 0xc3, 0x03]  # D07-20

START, session, fixture, check, at = h.START, h.session, h.fixture, h.check, h.at
FIRE, RELEASE = "joy0Fire #0", "joy0Fire #1"
bytes_at = s6.bytes_at


def inherited():
    h.jump_cases()
    h.contact_cases()
    h.ramp_cases()
    h.timing()
    s6.lives_cases()
    s6.score_cases()
    s6.coin_cases()
    s6.random_start_cases()
    s6.timing_cases()


def ram(name, slot, symbol, size=1):
    data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st{slot}").read_bytes())
    base = h.SYM[symbol] - 128
    return tuple(data[base:base + size])


def expect(name, slot, symbol, *values):
    got = ram(name, slot, symbol, len(values))
    if got != values:
        raise AssertionError((name, slot, symbol, [hex(v) for v in got], [hex(v) for v in values]))
    h.RESULTS.append(dict(session=name, slot=slot, symbol=symbol, value=[hex(v) for v in got]))


def clocks(x, distance=(0x10, 0x00), time=0x60, **extra):
    """Skater at x with cleared remainders and chosen counters."""
    return (START + h.poke(PlayerX=x, PixAcc=0, UnitAcc=0, SecFrames=0, CoinTrigger=200, **extra) +
            bytes_at("Distance", *distance) + bytes_at("TimeLeft", time))


def speed_cases():
    # Zone limits: pixels moved by the obstacle and units lost in 8 and 60 frames.
    for x, pixels, dist in ((0, 8, 0x85), (37, 8, 0x85), (38, 10, 0x80), (75, 10, 0x80),
                            (76, 12, 0x70), (112, 12, 0x70)):
        name = f"zone-{x}"
        session(name, clocks(x, Active=1, ObstacleX=150, ObstacleY=136, PlayerY=76) +
                check(8, ObstacleX=150 - pixels, PlayerX=x) + check(60, SecFrames=0))
        expect(name, 1, "Distance", 0x09, dist)
        expect(name, 1, "TimeLeft", 0x59)
    # Remainder survives a zone change: 3 slow frames (9/12) + 1 fast (+6) = one unit.
    session("remainder", clocks(10) + check(3, UnitAcc=9) + h.poke(PlayerX=100) + check(4, UnitAcc=3))
    expect("remainder", 0, "Distance", 0x10, 0x00)
    expect("remainder", 1, "Distance", 0x09, 0x99)
    # The spawn gap is measured in world pixels: 32 px = 22 fast frames (1.5 px).
    session("gap-fast", clocks(112, Active=0, WorldGap=0) +
            check(21, Active=0, WorldGap=31) + check(22, Active=1, ObstacleX=159, WorldGap=0))


def step_cases():
    """Collision, crossing, coin and exit with 1- and 2-pixel steps."""
    # PixAcc=2 in the fast zone makes this update a 2-pixel step.
    for o, hit in ((108, False), (107, True)):
        session(f"fast-edge-{o}", clocks(100, Active=1, ObstacleX=o, ObstacleY=96, ObstacleType=1,
                                         PlayerY=96) + h.poke(PixAcc=2) +
                check(1, ObstacleX=o - 2, WorldStep=2, FallLeft=15 if hit else 0))
    for y, hit in ((82, False), (83, True), (96, True), (97, False)):
        session(f"fast-y{y}", clocks(100, Active=1, ObstacleX=107, ObstacleY=96, ObstacleType=1,
                                     PlayerY=y) + h.poke(PixAcc=2) + check(1, FallLeft=15 if hit else 0))
    # Every phase of both fast and medium speed: a grounded skater is hit exactly once,
    # and a timed jump crosses each obstacle type exactly once for +10.
    for x in (50, 100):
        for kind in (0, 1):
            for phase in range(4):
                o = x + 20
                y = 104 if kind == 0 else 96
                name = f"hit-x{x}-k{kind}-p{phase}"
                session(name, clocks(x, Active=1, ObstacleX=o, ObstacleY=96, ObstacleType=kind,
                                     PlayerY=y) + h.poke(PixAcc=phase) +
                        check(40, Lives=2, Crossings=0))
                name = f"jump-x{x}-k{kind}-p{phase}"
                session(name, clocks(x, Active=1, ObstacleX=o, ObstacleY=96, ObstacleType=kind,
                                     PlayerY=y) + h.poke(PixAcc=phase) + [at(4), FIRE] +
                        check(34, Lives=3, Crossings=1, FallLeft=0))
                expect(name, 0, "Score", 0x00, 0x00, 0x10)
    # Exit: a 2-pixel step from $F9 passes $F8.
    session("fast-exit", clocks(100, Active=1, ObstacleX=0xF9, ObstacleY=96) + h.poke(PixAcc=2) +
            check(1, Active=0, ObstacleX=0xF7, WorldGap=0))
    # Coin trigger crossed by a 2-pixel step: [new, new+2) spawns, new+2 does not.
    for trigger, born in ((118, 1), (119, 1), (120, 0)):
        session(f"fast-trigger-{trigger}", clocks(100, Active=1, ObstacleX=120, ObstacleY=136,
                                                  PlayerY=76) + h.poke(PixAcc=2, CoinTrigger=trigger) +
                check(1, ObstacleX=118, CoinActive=born))
    # A coin at X=1 with a 2-pixel step leaves without wrapping to the right.
    session("fast-coin-leaves", clocks(100, CoinActive=1, CoinX=1, CoinY=136, PlayerY=76) +
            h.poke(PixAcc=2) + check(1, CoinActive=0, CoinX=0))
    session("fast-coin-collect", clocks(100, CoinActive=1, CoinX=120, CoinY=96, CoinType=1,
                                        PlayerY=96) + check(20, CoinActive=0))
    expect("fast-coin-collect", 0, "Score", 0x00, 0x01, 0x00)


def end_cases():
    session("time-up", clocks(10, time=0x01) + check(59, GameState=0) +
            check(60, GameState=1, Protection=0) + ["joy0Right #0"] +
            check(130, GameState=1, PlayerX=10) + ["joy0Right #1", FIRE] +
            check(131, GameState=0, Lives=3, PlayerX=16))
    expect("time-up", 1, "TimeLeft", 0x00)
    expect("time-up", 2, "TimeLeft", 0x00)
    expect("time-up", 3, "TimeLeft", 0x60)
    expect("time-up", 3, "Distance", 0x10, 0x00)
    session("arrive", clocks(10, distance=(0x00, 0x01)) + check(3, GameState=0) +
            check(4, GameState=2) + check(70, GameState=2))
    expect("arrive", 1, "Distance", 0x00, 0x00)
    expect("arrive", 2, "TimeLeft", 0x60)
    # Distance and time end together: arrival wins (TC07).
    session("arrive-priority", clocks(10, distance=(0x00, 0x01), time=0x01) +
            h.poke(UnitAcc=9, SecFrames=59) + check(1, GameState=2))
    # Held FIRE does not restart an ended run.
    session("arrive-held-fire", clocks(10, distance=(0x00, 0x01)) + h.poke(FireHeld=0x80) + [FIRE] +
            check(10, GameState=2) + [RELEASE, at(11), FIRE] + check(12, GameState=0))
    # Fatal fall wins over arrival and nightfall (D01-47, TC08).
    session("fatal-vs-arrival", clocks(30, distance=(0x00, 0x04), time=0x01, Lives=1, Active=1,
                                       ObstacleX=50, ObstacleY=96, ObstacleType=1, PlayerY=96,
                                       Protection=0) + h.poke(UnitAcc=0, SecFrames=45) +
            check(15, Lives=0, FallLeft=15, GameState=0) + check(30, GameState=1))
    expect("fatal-vs-arrival", 1, "Distance", 0x00, 0x00)
    expect("fatal-vs-arrival", 1, "TimeLeft", 0x00)


def hud_cases():
    """The HUD leaves the distance-bar masks in the digit scratch; VBLANK rebuilds the score pointers."""
    font = h.SYM["Font"]
    page = font >> 8

    def pointers(values):
        return [v for b in values for d in (b >> 4, b & 15) for v in ((font + 8 * d) & 0xFF, page)]

    # distance -> PF2 (blocks 0..7), right PF0 (8..11), right PF1 (12..19)
    for name, distance, masks in (("bar-1000", (0x10, 0x00), (0xFF, 0xF0, 0xFF)),
                                  ("bar-0999", (0x09, 0x99), (0xFF, 0xF0, 0xFF)),
                                  ("bar-0600", (0x06, 0x00), (0xFF, 0xF0, 0x00)),
                                  ("bar-0550", (0x05, 0x50), (0xFF, 0x70, 0x00)),
                                  ("bar-0001", (0x00, 0x01), (0x01, 0x00, 0x00)),
                                  ("bar-0000", (0x00, 0x00), (0x00, 0x00, 0x00))):
        session(name, clocks(10, distance=distance) + bytes_at("Score", 0x12, 0x34, 0x56) +
                h.poke(GameState=1) + check(3) +
                ["saveSnap", f"stepWhile {{pc != ${h.SYM['WaitVBlank']:04x}}}", {}])
        expect(name, 0, "Digit", masks[0], page, masks[1], page, masks[2])
        expect(name, 1, "Digit", *pointers((0x12, 0x34, 0x56)))


def scenery_cases():
    """Sun position per time left (D07-12) and road scroll (D07-10)."""
    for time, top in ((0x60, 63), (0x45, 71), (0x30, 79), (0x15, 87), (0x00, 93)):
        session(f"sun-{time:02x}", clocks(10, time=time, GameState=1) + check(3, SunTop=top))
    session("road", clocks(10, RoadPos=0, Active=0) + check(10, RoadPos=10) +
            h.poke(PlayerX=100, PixAcc=0) + check(18, RoadPos=21) +
            h.poke(GameState=1) + check(30, RoadPos=21))
    # Obstacle at both screen edges: it is positioned behind the horizon now.
    for o in (0, 152, 159, 0xF9):
        session(f"edge-{o}", clocks(40, Active=1, ObstacleX=o, ObstacleY=136, PlayerY=76) +
                check(2) + check(6))


def timing_cases():
    pc = h.SYM["FrameMeasured"]
    positive = (ROOT / "scripts/stella-step05-control.script").read_text().replace("$f033", h.PC).splitlines()
    negative = (ROOT / "scripts/stella-step05-negative.script").read_text().replace("$f033", h.PC).splitlines()
    for name, commands, final in (
            ("timing-fast", clocks(120, CoinActive=1, CoinX=151, CoinY=136, CoinType=1, PlayerY=76), {}),
            ("timing-nightfall", clocks(50, time=0x02, distance=(0x09, 0x99)), dict(GameState=1)),
            ("timing-arrival", clocks(100, distance=(0x00, 0x20)), dict(GameState=2))):
        session(name, commands + [dict(frame=6, pc=pc, lines=262)] + positive +
                [dict(frame=306, pc=pc, lines=262, **final), "loadState 0"] + negative +
                [dict(frame=7, pc=pc, lines=262)])


if __name__ == "__main__":
    print(h.BASE, flush=True)
    inherited()
    print(f"inherited on the 1 px/frame variant: {len(h.RESULTS)} checks", flush=True)
    h.ROM = REAL
    h.BASE = REAL.parent / h.BASE.name
    h.BASE.mkdir()
    print(h.BASE, flush=True)
    speed_cases()
    step_cases()
    end_cases()
    hud_cases()
    scenery_cases()
    timing_cases()
    print(f"PASS: {len(h.RESULTS)} checks", flush=True)
