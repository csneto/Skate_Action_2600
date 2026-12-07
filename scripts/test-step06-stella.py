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
    timing_cases()
    print(f"PASS: {len(h.RESULTS)} checks", flush=True)
