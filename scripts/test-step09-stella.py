"""Directed Stella debugger tests for step09 (standard library only).

1. Builds a test variant of step09 with FORCE_SLOW (1 px per frame everywhere)
   and runs the inherited step05 and step06 cases on it: that behaviour must not
   change.
2. Runs the Stage 07 cases (adjusted for days) and the Stage 08 cases on the
   real step09 ROM.

Usage, from the repository root, after scripts/build.ps1 -Target step09:

    python scripts/test-step09-stella.py

STELLA_PATH and DASM_PATH select the tools. Results are kept in build/step09/.
"""
import importlib.util
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REAL = ROOT / "build/step09/step09.bin"
SLOW = ROOT / "build/step09/slow/step09.bin"
DASM = os.environ.get("DASM_PATH") or str(ROOT / ".tools/dasm/expanded/dasm.exe")


def build_slow():
    SLOW.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([DASM, str(ROOT / "src/step09_intro_sound.asm"), "-f3", "-DFORCE_SLOW=1",
                    f"-o{SLOW}", f"-s{SLOW.with_suffix('.sym')}"], check=True, capture_output=True)


build_slow()
os.environ["SKATE_ROM"] = str(SLOW)
_spec = importlib.util.spec_from_file_location("suite06", ROOT / "scripts/test-step06-stella.py")
s6 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(s6)
h = s6.h
h.SCRATCH = 0xF0               # 09: variables end at $EF
h.RAMP_PATTERNS = [0xc0, 0xc0, 0xf0, 0xfc, 0xcf, 0xc3, 0xc3, 0xf3, 0xff, 0xcf, 0xc3, 0x03]  # D07-20

# 09: the ROM powers on at the title; the cases start from a game in progress.
TITLE_START = list(h.START)
h.START = s6.START = TITLE_START + [f"ram ${h.SYM['GameState']:02x} #0", f"ram ${h.SYM['WorldStep']:02x} #1"]
START, session, fixture, check, at = h.START, h.session, h.fixture, h.check, h.at
FIRE, RELEASE = "joy0Fire #0", "joy0Fire #1"
bytes_at = s6.bytes_at


def lives_cases():
    """06.3 cases with the 09 flow: GAME OVER, FIRE to the title, FIRE to play."""
    session("lives-start", START + check(1, Lives=3, GameState=0, FireHeld=0))
    session("lives-impact", fixture() + check(14, Lives=3, FallLeft=0) +
            check(15, Lives=2, FallLeft=15) + check(29, Lives=2, FallLeft=1) +
            check(30, Lives=2, FallLeft=0, Protection=90, GameState=0))
    inject = h.poke(Active=1, ObstacleX=105, ObstacleY=96, PassState=0)
    session("lives-protected", fixture() + check(15, Lives=2, FallLeft=15) +
            [at(29)] + inject + check(30, Lives=2, Protection=90) +
            check(31, Lives=2, FallLeft=0) + [at(118)] + inject +
            check(119, Lives=2, Protection=1) + check(120, Lives=1, FallLeft=15))
    session("game-over", fixture(Lives=1) + check(15, Lives=0, FallLeft=15, GameState=0) +
            check(29, FallLeft=1, GameState=0, ObstacleX=91) +
            check(30, FallLeft=0, GameState=1, CurrentPose=3, ObstacleX=91, Protection=0) +
            ["joy0Right #0", "joy0Down #0"] +
            check(40, GameState=1, PlayerX=100, PlayerY=96, ObstacleX=91, Lives=0, CurrentPose=3) +
            ["joy0Right #1", "joy0Down #1", FIRE] +
            check(41, GameState=3, Lives=3, PlayerX=112, PlayerY=96, Active=0, Seed=0xA7, FireHeld=0x80) +
            check(60, GameState=3, PlayerX=112) + [RELEASE, at(61), FIRE] +
            check(62, GameState=0, JumpAge=34, WorldGap=1) + [RELEASE, at(63), FIRE] +
            check(64, JumpAge=0))
    session("game-over-held-fire", fixture(Lives=1) + check(15, FallLeft=15) + [at(16), FIRE] +
            check(30, GameState=1) + check(35, GameState=1, Lives=0) + [RELEASE, at(36), FIRE] +
            check(37, GameState=3, Lives=3) + check(50, GameState=3))


def random_start_cases():
    """C06-19 for 09: random RAM, CPU and TIA at power on still reach the title."""
    extra = ("-dev.settings", "1", "-dev.ramrandom", "1", "-dev.cpurandom", "1", "-dev.tiarandom", "1")
    for run in range(3):
        session(f"random-start-{run}", ["frame #5", f"runToPc {h.PC}", "frame #3", f"runToPc {h.PC}",
                dict(Lives=3, GameState=3, CoinActive=0, PlayerX=112, PlayerY=96, Seed=0xA7, CoinSeed=0x5B,
                     Sound=0, lines=262), "frame #200", f"runToPc {h.PC}", dict(lines=262)], extra=extra)


def title_cases():
    """09: power on at the title (C09-03/04). Uses the start without the poke."""
    boot = s6.START = TITLE_START
    session("title-idle", boot + check(120, GameState=3, PlayerX=16, Active=0, RoadPos=0,
                                       TimeLeft=0x60, SunPos=27, JumpAge=34, Sound=0))
    session("title-start", boot + check(3, GameState=3) + [FIRE] +
            check(4, GameState=0, JumpAge=34) + check(30, GameState=0, JumpAge=34) +
            [RELEASE, at(31), FIRE] + check(32, JumpAge=0))
    session("title-held-fire", [FIRE] + boot + check(40, GameState=3) + [RELEASE, at(41), FIRE] +
            check(42, GameState=0))
    pc = h.SYM["FrameMeasured"]
    session("title-timing", boot + [dict(frame=6, pc=pc, lines=262)] +
            [at(150), dict(frame=156, pc=pc, lines=262, GameState=3),   # title
             at(306), dict(frame=312, pc=pc, lines=262, GameState=3)])
    for name, state, frames in (("lock", 2, 0), ("day", 2, 70), ("lost", 1, 0)):
        session(f"message-timing-{name}", START + h.poke(GameState=state, SecFrames=frames, CloudTick=64) +
                [at(8), dict(frame=14, pc=pc, lines=262), at(40), dict(frame=46, pc=pc, lines=262)])


_plain_session = h.session
_RETIRED = ("risk-", "dodge")     # D10-05: the barricade is a column now, no dodging


def _session(name, *args, **kwargs):
    if name.startswith(_RETIRED):
        return None
    return _plain_session(name, *args, **kwargs)


def ramp_cases():
    """The step05 barricade cases that still apply (X and jump), plus any lane (D10-05)."""
    for y in (82, 83, 96, 97):
        session(f"ramp-y{y}", fixture(y=y, o=106) + check(1, FallLeft=15))
    for o, hit in ((107, False), (106, True), (95, True), (94, False)):
        session(f"ramp-x{o}", fixture(o=o) + check(1, FallLeft=15 if hit else 0))
    for age, z, hit in ((0, 0, False), (3, 2, False), (12, 10, False), (33, 1, True)):
        session(f"ramp-age{age}", fixture(o=106, JumpAge=age, PlayerZ=z) +
                check(1, FallLeft=15 if hit else 0))
    session("ramp-held-ground", fixture(o=106, FireHeld=128) + ["joy0Fire #0"] +
            check(1, FallLeft=15, JumpAge=34))
    session("ramp-start-jump", fixture(o=106) + ["joy0Fire #0"] +
            check(1, FallLeft=0, JumpAge=0, PlayerZ=0))
    session("ramp-cross", fixture(o=122) + ["joy0Fire #0", at(11), "joy0Right #0"] +
            check(14, PlayerZ=10, FallLeft=0, PassState=1) +
            check(20, PlayerZ=10, FallLeft=0, Crossings=1) + check(21, Crossings=1))
    session("jump-duration", START + ["joy0Fire #0"] + check(1, JumpAge=0) +
            check(13, PlayerZ=10) + check(22, PlayerZ=10) + check(23, PlayerZ=9) +
            check(34, PlayerZ=1) + check(35, JumpAge=34, PlayerZ=0, CurrentPose=0) +
            check(36, JumpAge=34))


def column_cases():
    """D10-05: the barricade is a column on the ball: any lane hits, X is clamped,
    ENABL follows the barricade and P1 stays free for the coin."""
    for y in (72, 82, 96, 97, 144):
        session(f"column-risk-{y}", fixture(y=y) + check(14, Active=1, ObstacleX=106) +
                check(15, Active=1, FallLeft=15))
    for name, start, x in (("center", 121, 121), ("right", 159, 152), ("left", 251, 0)):
        session(f"column-{name}", fixture(o=start) + check(1, Active=1, P1Top=127))
        data = h.ram_of((h.BASE / f"column-{name}" / "state" / f"{h.ROM.stem}.st0").read_bytes())
        rows = data[h.SYM["Rows"] - 128:h.SYM["Rows"] - 128 + 12]
        if (rows[10], rows[11]) != (x, 2) or list(rows[:10]) != [255] * 4 + [0] * 6:   # D10-07 stripe
            raise AssertionError((name, list(rows)))
        h.RESULTS.append(dict(session=f"column-{name}", rows=list(rows)))
    session("column-hole-off", fixture(o=121, kind=0) + check(1, Active=1, P1Top=118))
    data = h.ram_of((h.BASE / "column-hole-off" / "state" / f"{h.ROM.stem}.st0").read_bytes())
    rows = data[h.SYM["Rows"] - 128:h.SYM["Rows"] - 128 + 12]
    if (rows[10], rows[11]) != (0, 0) or not any(rows[:10]):
        raise AssertionError(("hole", list(rows)))
    # The coin is not shown in turns with a barricade: always P1Kind coin.
    session("column-coin", fixture(o=125, CoinActive=1, CoinX=50, CoinY=136) +
            check(2, P1Kind=2) + check(3, P1Kind=2))


def inherited():
    h.session = _session
    s6.lives_cases = lives_cases
    s6.random_start_cases = random_start_cases
    h.jump_cases()
    h.contact_cases()
    ramp_cases()
    h.timing()
    s6.lives_cases()
    s6.score_cases()
    s6.coin_cases()
    s6.random_start_cases()
    s6.timing_cases()
    h.session = _plain_session
    column_cases()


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
    for y, hit in ((82, True), (83, True), (96, True), (97, True)):     # D10-05: any lane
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
            check(131, GameState=3, Lives=3, PlayerX=16))
    expect("time-up", 1, "TimeLeft", 0x00)
    expect("time-up", 2, "TimeLeft", 0x00)
    expect("time-up", 3, "TimeLeft", 0x60)
    expect("time-up", 3, "Distance", 0x10, 0x00)
    session("arrive", clocks(10, distance=(0x00, 0x01)) + check(3, GameState=0) +
            check(4, GameState=2) + check(70, GameState=2))
    expect("arrive", 1, "Distance", 0x00, 0x00)
    expect("arrive", 2, "TimeLeft", 0x60)
    expect("arrive", 1, "Score", 0x00, 0x08, 0x00)  # 200 + 60 s * 10
    expect("arrive", 2, "Score", 0x00, 0x08, 0x00)  # credited once
    expect("arrive", 2, "Day", 0x02)
    # Distance and time end together: arrival wins (TC07).
    session("arrive-priority", clocks(10, distance=(0x00, 0x01), time=0x01) +
            h.poke(UnitAcc=9, SecFrames=59) + check(1, GameState=2))
    expect("arrive-priority", 0, "Score", 0x00, 0x02, 0x00)
    # Held FIRE does not restart an ended run.
    session("arrive-held-fire", clocks(10, distance=(0x00, 0x01)) + h.poke(FireHeld=0x80) + [FIRE] +
            check(80, GameState=2) + [RELEASE, at(81), FIRE] +
            check(82, GameState=0, Day=2, TimeLeft=0x55, PlayerX=16, JumpAge=34) + check(90, JumpAge=34))
    # A press during the 1 s lock is ignored; holding it through does not advance.
    session("arrive-lock", clocks(10, distance=(0x00, 0x01)) + check(30, GameState=2) + [FIRE] +
            check(40, GameState=2) + check(80, GameState=2) + [RELEASE, at(81), FIRE] +
            check(82, GameState=0, Day=2))
    # Fatal fall wins over arrival and nightfall (D01-47, TC08).
    session("fatal-vs-arrival", clocks(10, distance=(0x00, 0x04), time=0x01, Lives=1, Active=1,
                                       ObstacleX=30, ObstacleY=96, ObstacleType=1, PlayerY=96,
                                       Protection=0) + h.poke(UnitAcc=0, SecFrames=45) +
            check(15, Lives=0, FallLeft=15, GameState=0) + check(30, GameState=1))
    expect("fatal-vs-arrival", 1, "Distance", 0x00, 0x00)
    expect("fatal-vs-arrival", 1, "TimeLeft", 0x00)
    expect("fatal-vs-arrival", 1, "Score", 0x00, 0x00, 0x00)
    expect("fatal-vs-arrival", 1, "Day", 0x01)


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
                                  ("bar-0001", (0x00, 0x01), (0x01, 0x00, 0x00))):   # 0 ends the day (message screen)
        session(name, clocks(10, distance=distance) + bytes_at("Score", 0x12, 0x34, 0x56) + check(3) +
                ["saveSnap", f"stepWhile {{pc != ${h.SYM['WaitVBlank']:04x}}}", {}])
        expect(name, 0, "Digit", masks[0], page, masks[1], page, masks[2])
        expect(name, 1, "Digit", *pointers((0x12, 0x34, 0x56)))


def scenery_cases():
    """Sun position per time left (D07-12) and road scroll (D07-10)."""
    for pos, top in ((27, 35), (20, 49), (13, 63), (6, 77), (1, 87), (0, 89)):
        session(f"sun-{pos}", clocks(10, SunPos=pos, GameState=1) + check(3, SunTop=top))
    session("road", clocks(10, RoadPos=0, Active=0) + check(10, RoadPos=10) +
            h.poke(PlayerX=100, PixAcc=0) + check(18, RoadPos=21) +
            h.poke(GameState=1) + check(30, RoadPos=21))
    # Obstacle at both screen edges: it is positioned behind the horizon now.
    for o in (0, 152, 159, 0xF9):
        session(f"edge-{o}", clocks(40, Active=1, ObstacleX=o, ObstacleY=136, PlayerY=76) +
                check(2) + check(6))


def one_second(n):
    """One clock second per frame."""
    return [c for i in range(n) for c in (h.poke(SecFrames=59)[0], at(i + 1))]


def next_day(name, day, time, tier, **keep):
    """Arrive with `day` in progress and start the following one with FIRE."""
    session(name, clocks(10, distance=(0x00, 0x01), Day=day, Lives=4, Seed=0x33, CoinSeed=0x44) +
            check(70, GameState=2, Lives=4) + [FIRE] +
            check(71, GameState=0, Lives=4, Tier=tier, TimeLeft=time, SunPos=27,
                  Seed=0x33, CoinSeed=0x44, PlayerX=16, PlayerY=96, Active=0, CoinActive=0, **keep))
    expect(name, 1, "Distance", 0x10, 0x00)
    expect(name, 1, "Score", 0x00, 0x08, 0x00)


def day_cases():
    for day, after, time, tier in ((0x01, 0x02, 0x55, 1), (0x02, 0x03, 0x50, 2),
                                          (0x03, 0x04, 0x45, 3), (0x04, 0x05, 0x40, 4),
                                          (0x05, 0x06, 0x40, 4), (0x09, 0x10, 0x40, 4),
                                          (0x10, 0x11, 0x40, 4), (0x98, 0x99, 0x40, 4),
                                          (0x99, 0x99, 0x40, 4)):
        next_day(f"day-{day:02x}", day, time, tier, Day=after)
    # Time bonus in BCD and the extra life it can cross.
    session("bonus", clocks(10, distance=(0x00, 0x01), time=0x45, Lives=3) +
            bytes_at("Score", 0x00, 0x19, 0x00) + bytes_at("NextLife", 0x00, 0x20) +
            check(4, GameState=2, Lives=4))
    expect("bonus", 0, "Score", 0x00, 0x25, 0x50)
    # After GAME OVER, FIRE starts a new game on day 1.
    session("over-new-game", clocks(10, time=0x01, Day=0x07, Lives=2) + bytes_at("Score", 1, 2, 3) +
            check(60, GameState=1) + [FIRE] +
            check(61, GameState=3, Day=1, Lives=3, Tier=0, TimeLeft=0x60))
    expect("over-new-game", 1, "Score", 0x00, 0x00, 0x00)
    # D10-01: the spawn gap stays 32 px on days 1 and 2, then shrinks 8 px per day class (1 px a frame in the slow zone).
    for tier, frames in ((1, 32), (2, 24), (3, 16), (4, 8)):
        session(f"gap-tier{tier}", clocks(10, Tier=tier, Active=0, WorldGap=0) +
                check(frames - 1, Active=0) + check(frames, Active=1, ObstacleX=159))
    # The cloud drift (one row per frame) must not disturb the road phase.
    for tick in (31, 0, 1, 2, 3):
        name = f"road-phase-{tick}"
        session(name, clocks(10, RoadPos=13, GameState=1) + check(2) + h.poke(CloudTick=tick) +
                [f"stepWhile {{pc != ${h.SYM['SunLine']:04x}}}", {}])
        data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st1").read_bytes())
        if data[h.SYM["Temp"] - 128] != 3:
            raise AssertionError((name, data[h.SYM["Temp"] - 128]))
        h.RESULTS.append(dict(session=name, road=3))
    # The sun follows the share of the day left (27 positions per day).
    for tier, seconds, day_time in ((0, 1, 60), (0, 30, 60), (4, 1, 40), (4, 8, 40), (4, 40, 40)):
        bcd = day_time // 10 * 16
        session(f"sun-day-{day_time}-{seconds}", clocks(10, time=bcd, Tier=tier, SunPos=27, SunRem=0) +
                one_second(seconds) + [dict(SunPos=(day_time - seconds) * 27 // day_time)])
    # Sky phase (X at SkyState): more than 75, 50 and 25 percent of the day.
    for tier, limits in ((0, (0x46, 0x31, 0x16)), (1, (0x42, 0x28, 0x14)), (2, (0x38, 0x26, 0x13)),
                         (3, (0x34, 0x23, 0x12)), (4, (0x31, 0x21, 0x11))):
        for phase, limit in enumerate(limits):
            below = limit - 1 if limit & 15 else limit - 7
            for time, want in ((limit, phase), (below, phase + 1)):
                name = f"sky-{tier}-{time:02x}"
                session(name, clocks(10, time=time, Tier=tier, GameState=1) + check(2) +
                        [f"stepWhile {{pc != ${h.SYM['SkyState']:04x}}}", "ram $ec x", {}])
                data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st1").read_bytes())
                if data[0xEC - 128] != want:
                    raise AssertionError((name, data[0xEC - 128], want))
                h.RESULTS.append(dict(session=name, sky=want))
    # Arrival screen: message during the lock, then it alternates with "DIA nn".
    font = h.SYM["Font"]

    def low(symbol, offset=0):
        return (h.SYM[symbol] + offset) & 0xFF

    day = (low("GlyphD"), low("GlyphI"), low("GlyphA"), low("GlyphSpace"), low("Font", 8), low("Font", 16))
    message = tuple(low("Message", 7 * i) for i in range(6))
    for name, frames, tick, want in (("screen-lock", 0, 64, message), ("screen-day", 60, 64, day),
                                     ("screen-message", 60, 0, message)):
        session(name, clocks(10, GameState=2, Day=0x12) + h.poke(SecFrames=frames) +
                h.poke(CloudTick=tick) +
                [f"stepWhile {{pc != ${h.SYM['MessageLine'] + 2:04x}}}", {}])
        data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st0").read_bytes())
        got = tuple(data[h.SYM["Digit"] - 128 + 2 * i] for i in range(6))
        if got != want:
            raise AssertionError((name, got, want, font))
        h.RESULTS.append(dict(session=name, digits=got))


def title_screen_cases():
    for name, symbol, state in (("screen-title", "Title", 3), ("screen-lost", "Lost", 1)):
        session(name, clocks(10, GameState=state) +
                [f"stepWhile {{pc != ${h.SYM['MessageLine'] + 2:04x}}}", {}])
        data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st0").read_bytes())
        got = tuple(data[h.SYM["Digit"] - 128 + 2 * i] for i in range(6))
        want = tuple((h.SYM[symbol] + 7 * i) & 0xFF for i in range(6))
        if got != want:
            raise AssertionError((name, got, want))
        h.RESULTS.append(dict(session=name, digits=got))


def house_cases():
    """Stage 08: the house appears with 100 units left and nothing new is generated."""
    for hi, lo, shown, x in ((0x01, 0x01, 0, 4), (0x01, 0x00, 0xff, 127), (0x00, 0x99, 0xff, 127),
                             (0x00, 0x50, 0xff, 66), (0x00, 0x00, 0xff, 4)):
        name = f"house-{hi:02x}{lo:02x}"
        session(name, clocks(10, distance=(hi, lo), GameState=1) + check(3))
        data = h.ram_of((h.BASE / name / "state" / f"{h.ROM.stem}.st0").read_bytes())
        got = (data[h.SYM["XFinish"] - 128], data[h.SYM["XStart"] - 128])
        if got != (shown, x):
            raise AssertionError((name, got, (shown, x)))
        h.RESULTS.append(dict(session=name, house=got))
    # Arrival when the skater reaches the middle of the house (D08-14): X = house + 12.
    for name, x, distance, state in (("door-reached", 70, (0x00, 0x40), 2), ("door-before", 50, (0x00, 0x40), 0),
                                     ("door-leftmost", 16, (0x00, 0x00), 2)):
        session(name, clocks(x, distance=distance) + check(3, GameState=state))
    session("near-no-obstacle", clocks(10, distance=(0x01, 0x00), Active=0, WorldGap=31) +
            check(40, Active=0))
    session("far-obstacle", clocks(10, distance=(0x02, 0x00), Active=0, WorldGap=31) +
            check(2, Active=1))
    for name, distance, coin in (("near-no-coin", (0x00, 0x90), 0), ("far-coin", (0x02, 0x00), 1)):
        session(name, clocks(10, distance=distance, Active=1, ObstacleX=120, 
                             CoinActive=0) + h.poke(CoinTrigger=119) + check(3, Active=1, CoinActive=coin))


def timing_cases():
    pc = h.SYM["FrameMeasured"]
    positive = (ROOT / "scripts/stella-step05-control.script").read_text().replace("$f033", h.PC).splitlines()
    negative = (ROOT / "scripts/stella-step05-negative.script").read_text().replace("$f033", h.PC).splitlines()
    for name, commands, final in (
            ("timing-fast", clocks(120, CoinActive=1, CoinX=151, CoinY=136, CoinType=1, PlayerY=76), {}),
            ("timing-nightfall", clocks(50, time=0x02, distance=(0x09, 0x99)), dict(GameState=1)),
            ("timing-arrival", clocks(100, distance=(0x00, 0x20)), dict(GameState=2)),
            ("timing-day10", clocks(120, time=0x40, Day=0x10, Tier=4, CoinActive=1,
                                    CoinX=151, CoinY=136, PlayerY=76), {})):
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
    day_cases()
    house_cases()
    title_cases()
    title_screen_cases()
    timing_cases()
    print(f"PASS: {len(h.RESULTS)} checks", flush=True)
