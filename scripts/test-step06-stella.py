"""Directed Stella debugger tests for step06 (standard library only).

Runs the whole inherited step05 suite on the step06 ROM (behaviour that must not
change) and then the Stage 06 cases. Usage, from the repository root:

    python scripts/test-step06-stella.py

STELLA_PATH selects the emulator (default .tools/stella/expanded/Stella-7.0c/Stella.exe).
Results, scripts and saved states are kept in build/step06/stella-*/.
"""
import importlib.util
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
os.environ.setdefault("SKATE_ROM", str(ROOT / "build/step06/step06.bin"))
_spec = importlib.util.spec_from_file_location("suite05", ROOT / "scripts/test-step05-stella.py")
h = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(h)

START, session, fixture, check, at = h.START, h.session, h.fixture, h.check, h.at
FIRE, RELEASE = "joy0Fire #0", "joy0Fire #1"


def lives_cases():
    """06.3: lives, GAME OVER and FIRE restart (D06-12/13/14)."""
    session("lives-start", START + check(1, Lives=3, GameState=0, FireHeld=0))
    # Barricade at the default fixture hits on frame 15 (see impact-retains-1).
    session("lives-impact", fixture() + check(14, Lives=3, FallLeft=0) +
            check(15, Lives=2, FallLeft=15) + check(29, Lives=2, FallLeft=1) +
            check(30, Lives=2, FallLeft=0, Protection=90, GameState=0))
    # A second contact while protected costs nothing; after protection it costs one.
    inject = h.poke(Active=1, ObstacleX=105, ObstacleY=96, PassState=0)
    session("lives-protected", fixture() + check(15, Lives=2, FallLeft=15) +
            [at(29)] + inject + check(30, Lives=2, Protection=90) +
            check(31, Lives=2, FallLeft=0) + [at(118)] + inject +
            check(119, Lives=2, Protection=1) + check(120, Lives=1, FallLeft=15))
    # Last life: the fall is played, then the world freezes (GAME OVER).
    session("game-over", fixture(Lives=1) + check(15, Lives=0, FallLeft=15, GameState=0) +
            check(29, FallLeft=1, GameState=0, ObstacleX=91) +
            check(30, FallLeft=0, GameState=1, CurrentPose=3, ObstacleX=91, Protection=0) +
            ["joy0Right #0", "joy0Down #0"] +
            check(40, GameState=1, PlayerX=100, PlayerY=96, ObstacleX=91, Lives=0, CurrentPose=3) +
            ["joy0Right #1", "joy0Down #1"] +
            # A new FIRE press restarts with the power-on state; the held FIRE does not jump.
            [FIRE] + check(41, GameState=0, Lives=3, PlayerX=112, PlayerY=96, JumpAge=34,
                           PlayerZ=0, Active=0, WorldGap=1, Seed=0xA7, FireHeld=0x80, FallLeft=0) +
            check(42, JumpAge=34, WorldGap=2) + [RELEASE, at(43), FIRE] + check(44, JumpAge=0))
    # FIRE held through the end of the fall does not restart: a new press is required.
    session("game-over-held-fire", fixture(Lives=1) + check(15, FallLeft=15) + [at(16), FIRE] +
            check(30, GameState=1) +
            check(35, GameState=1, Lives=0) + [RELEASE, at(36), FIRE] + check(37, GameState=0, Lives=3))



def bytes_at(name, *values):
    """Debugger commands writing consecutive RAM bytes from a symbol."""
    base = h.SYM[name]
    return [f"ram \u0024{base + i:02x} #{v}" for i, v in enumerate(values)]


def score_case(name, score, expect_score, lives=3, next_life=(0x00, 0x20), **expected):
    """A valid barricade jump (as in ramp-cross) awards +10 on frame 20."""
    commands = (fixture(o=122, Lives=lives) + bytes_at("Score", *score) + bytes_at("NextLife", *next_life) +
                [FIRE, at(11), "joy0Right #0"] + check(19, Crossings=0) +
                check(20, Crossings=1, FallLeft=0, **expected))
    session(name, commands)
    data = (h.BASE / name / "state" / f"{h.ROM.stem}.st1").read_bytes()
    ram = data[data.index(bytes.fromhex("abcded")) - 0x67:][:128]
    got = tuple(ram[h.SYM["Score"] - 128:h.SYM["Score"] - 128 + 3])
    if got != expect_score:
        raise AssertionError((name, [hex(v) for v in got], [hex(v) for v in expect_score]))
    h.RESULTS.append(dict(session=name, score=[hex(v) for v in got]))


def score_cases():
    """06.4: BCD score, +10 per valid jump, extra lives, saturation (D06-10/11/12)."""
    score_case("score-jump", (0, 0, 0), (0, 0, 0x10), Lives=3)
    score_case("score-carry-100", (0, 0, 0x95), (0, 0x01, 0x05))
    score_case("score-carry-100000", (0x09, 0x99, 0x90), (0x10, 0x00, 0x00), next_life=(0xFF, 0xFF), Lives=3)
    score_case("score-life-2000", (0, 0x19, 0x90), (0, 0x20, 0x00), Lives=4, NextLife=0x00)
    score_case("score-life-cap", (0, 0x19, 0x90), (0, 0x20, 0x00), lives=5, Lives=5)
    score_case("score-life-last", (0x99, 0x79, 0x90), (0x99, 0x80, 0x00), next_life=(0x99, 0x80),
               Lives=4, NextLife=0xFF)
    score_case("score-saturate", (0x99, 0x99, 0x95), (0x99, 0x99, 0x99), next_life=(0xFF, 0xFF), Lives=3)
    # Below the threshold nothing is awarded; the start value is the first threshold.
    session("score-start", START + check(1, Lives=3, NextLife=0x00))
    # A jump made while protected never scores (validity rule of D01-33).
    session("score-protected", fixture(o=122, Protection=60) + [FIRE, at(11), "joy0Right #0"] +
            check(20, Crossings=0, FallLeft=0))


def hud_case(name, score, lives):
    """06.5: the digit pointers built in VBLANK follow the score (D06-15)."""
    commands = fixture(Lives=lives) + bytes_at("Score", *score) + check(3, Lives=lives)
    session(name, commands)
    slot = sum(isinstance(c, dict) for c in commands) - 1
    data = (h.BASE / name / "state" / f"{h.ROM.stem}.st{slot}").read_bytes()
    ram = data[data.index(bytes.fromhex("abcded")) - 0x67:][:128]
    base = h.SYM["Digit"] - 128
    font = h.SYM["Font"]
    digits = [n for b in score for n in (b >> 4, b & 15)]
    expect = [v for d in digits for v in ((font + 8 * d) & 0xFF, font >> 8)]
    got = list(ram[base:base + 12])
    if got != expect:
        raise AssertionError((name, [hex(v) for v in got], [hex(v) for v in expect]))
    h.RESULTS.append(dict(session=name, digits=digits))


def hud_cases():
    hud_case("hud-digits-123456", (0x12, 0x34, 0x56), 5)
    hud_case("hud-digits-789008", (0x78, 0x90, 0x08), 1)
    hud_case("hud-digits-999999", (0x99, 0x99, 0x99), 0)


def slot_ram(name, slot):
    data = (h.BASE / name / "state" / f"{h.ROM.stem}.st{slot}").read_bytes()
    return data[data.index(bytes.fromhex("abcded")) - 0x67:][:128]


def score_of(name, slot):
    ram = slot_ram(name, slot)
    base = h.SYM["Score"] - 128
    return tuple(ram[base:base + 3])


def coin_session(name, commands, scores):
    """Runs a session and compares the 3 score bytes at the given check slots."""
    session(name, commands)
    for slot, expect in scores.items():
        got = score_of(name, slot)
        if got != expect:
            raise AssertionError((name, slot, [hex(v) for v in got], [hex(v) for v in expect]))
    h.RESULTS.append(dict(session=name, scores={k: [hex(v) for v in v] for k, v in scores.items()}))


def coin(x, y=96, kind=0, **extra):
    """An active coin poked at FrameMeasured; the obstacle is inactive at START."""
    return h.poke(CoinActive=1, CoinX=x, CoinY=y, CoinType=kind, PlayerX=100, PlayerY=96, **extra)


def lfsr(s):
    return (s >> 1) ^ (0xB8 if s & 1 else 0)


def coin_cases():
    """06.6: coin generation, Ball, ground-only collection and points (D06-04..09)."""
    # Model check of the coin LFSR: one full period of 255 seeds holds exactly
    # 51 special coins (seeds 1..51), i.e. 20% (D06-06).
    seen, s = [], 0x5B
    for _ in range(255):
        s = lfsr(s)
        seen.append(s)
    if len(set(seen)) != 255 or sum(v < 52 for v in seen) != 51:
        raise AssertionError("coin LFSR period/ratio")
    h.RESULTS.append(dict(session="coin-lfsr-model", period=255, special=51))
    Z = (0, 0, 0)
    # Spawn: the obstacle reaches column 119 on update 6; seed $5B -> $95: common,
    # X=151, lane 1 (Y=96), next trigger 56+37=93. It moves 1 px per update.
    session("coin-spawn", fixture(o=125) + check(5, CoinActive=0) +
            check(6, CoinActive=1, CoinX=151, CoinType=0, CoinY=96, CoinSeed=0x95, CoinTrigger=93) +
            check(7, CoinX=150, ObstacleX=118))
    # Seeds giving 51 (special, lane 3, trigger 68) and 52 (common, lane 0); both 8 px at X=151.
    session("coin-special-51", fixture(o=125, CoinSeed=0x66) +
            check(6, CoinActive=1, CoinX=151, CoinType=1, CoinY=136, CoinSeed=51, CoinTrigger=68))
    session("coin-common-52", fixture(o=125, CoinSeed=0x68) +
            check(6, CoinActive=1, CoinX=151, CoinType=0, CoinY=76, CoinSeed=52, CoinTrigger=69))
    # No spawn while a coin is active.
    session("coin-one-active", fixture(o=125, CoinActive=1, CoinX=50, CoinY=136) +
            check(6, CoinActive=1, CoinX=44, CoinSeed=0x5B, CoinTrigger=119))
    # Collection: common +40 when [CoinX,CoinX+8) meets [PlayerX,PlayerX+8).
    coin_session("coin-collect-common", START + coin(110) + check(2, CoinActive=1, CoinX=108) +
                 check(3, CoinActive=0), {0: Z, 1: (0, 0, 0x40)})
    coin_session("coin-collect-special", START + coin(112, kind=1) + check(4, CoinActive=1, CoinX=108) +
                 check(5, CoinActive=0), {0: Z, 1: (0, 0x01, 0x00)})
    coin_session("coin-left-edge-in", START + coin(94) + check(1, CoinActive=0), {0: (0, 0, 0x40)})
    coin_session("coin-left-edge-out", START + coin(93) + check(1, CoinActive=1, CoinX=92), {0: Z})
    # Y: PlayerY - CoinY in [-8, 8) collects (half-open).
    for dy, hit in ((7, True), (8, False), (-8, True), (-9, False)):
        coin_session(f"coin-dy{dy}", START + coin(105, y=96 - dy) +
                     check(1, CoinActive=int(not hit)), {0: (0, 0, 0x40) if hit else Z})
    # Ground only: no collection in the air, nor while falling; allowed while protected.
    coin_session("coin-jump-over", START + coin(105, JumpAge=10, PlayerZ=8) +
                 check(1, CoinActive=1), {0: Z})
    coin_session("coin-falling", START + coin(105, FallLeft=5) + check(1, CoinActive=1), {0: Z})
    coin_session("coin-protected", START + coin(105, Protection=50) + check(1, CoinActive=0),
                 {0: (0, 0, 0x40)})
    # Leaves the screen: gone when X reaches 0, nothing awarded.
    coin_session("coin-leaves", START + coin(2) + check(1, CoinActive=1, CoinX=1) +
                 check(2, CoinActive=0, CoinX=0), {1: Z})
    # Damage first (D06-09): the impact update (15) would also collect the coin.
    coin_session("coin-damage-first", fixture(CoinTrigger=200) + [at(14)] +
                 h.poke(CoinActive=1, CoinX=108, CoinY=96, CoinType=0) +
                 check(15, FallLeft=15, Lives=2, CoinActive=1, CoinX=107), {0: Z})
    coin_session("coin-damage-control", fixture(kind=0, o=150, CoinTrigger=200) + [at(14)] +
                 h.poke(CoinActive=1, CoinX=108, CoinY=96, CoinType=0) +
                 check(15, FallLeft=0, Lives=3, CoinActive=0), {0: (0, 0, 0x40)})
    # Widest coin at the right edge for a long stretch: 262 lines every checked frame.
    session("coin-timing", START + h.poke(CoinActive=1, CoinX=151, CoinY=136, CoinType=1,
                                          CoinTrigger=200, PlayerY=144) +
            check(1, CoinX=150) + check(60, CoinX=91) + check(150, CoinX=1) +
            check(151, CoinActive=0))


def random_start_cases():
    """C06-19: power-on with random RAM, CPU registers and TIA (Stella developer
    settings). The random start may shift the frame counter, so these runs compare
    state only after N frames, never an absolute frame number."""
    extra = ("-dev.settings", "1", "-dev.ramrandom", "1", "-dev.cpurandom", "1", "-dev.tiarandom", "1")
    for run in range(3):
        session(f"random-start-{run}", ["frame #5", f"runToPc {h.PC}", "frame #3", f"runToPc {h.PC}",
                dict(Lives=3, GameState=0, CoinActive=0, PlayerX=112, PlayerY=96, Seed=0xA7, CoinSeed=0x5B,
                     lines=262), "frame #200", f"runToPc {h.PC}", dict(lines=262)], extra=extra)


def timing_cases():
    """300 consecutive frames with 262 lines through the last fall and GAME OVER."""
    pc = h.SYM["FrameMeasured"]
    positive = (ROOT / "scripts/stella-step05-control.script").read_text().replace("$f033", h.PC).splitlines()
    negative = (ROOT / "scripts/stella-step05-negative.script").read_text().replace("$f033", h.PC).splitlines()
    session("timing-gameover", fixture(Lives=1) + [dict(frame=6, pc=pc, lines=262)] + positive +
            [dict(frame=306, pc=pc, lines=262, GameState=1, Lives=0), "loadState 0"] + negative +
            [dict(frame=7, pc=pc, lines=262)])


if __name__ == "__main__":
    print(h.BASE, flush=True)
    h.jump_cases()
    h.contact_cases()
    h.ramp_cases()
    h.timing()
    lives_cases()
    score_cases()
    hud_cases()
    coin_cases()
    random_start_cases()
    timing_cases()
    print(f"PASS: {len(h.RESULTS)} checks", flush=True)
