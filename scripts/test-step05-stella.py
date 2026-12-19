"""Run directed Stella 7.0c debugger sessions on Windows. Retain scripts, PNGs and states."""
from pathlib import Path
import hashlib
import json
import os
import re
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
ROM = Path(os.environ.get("SKATE_ROM") or ROOT / "build/step05/step05.bin")  # 06.2: also runs on step06
STELLA = Path(os.environ.get("STELLA_PATH") or ROOT / ".tools/stella/expanded/Stella-7.0c/Stella.exe")
SYM = {k: int(v, 16) for k, v in re.findall(r"^(\w+)\s+([0-9a-f]{4})\b",
                                            ROM.with_suffix(".sym").read_text(), re.M)}
PC = f"\u0024{SYM['FrameMeasured']:04x}"
BASE = Path(tempfile.mkdtemp(prefix="stella-", dir=ROM.parent))
RESULTS = []
# Debugger scratch area in RAM; step07 moves it because its variables reach $E0.
SCRATCH = 0xE0
# No window by default (hundreds of sessions would flash on the desktop): SDL's
# dummy video driver with Stella's software renderer. STELLA_VISIBLE=1 shows them.
if os.environ.get("STELLA_VISIBLE"):
    HIDDEN = []
else:
    os.environ.setdefault("SDL_VIDEODRIVER", "dummy")
    HIDDEN = ["-video", "software", "-audio.enabled", "0"]


def ram_of(data):
    """The 128 RAM bytes inside a save state, located by the scratch marker."""
    return data[data.index(bytes.fromhex("abcded")) - (SCRATCH - 0x80 + 7):][:128]


def poke(**fields):
    return [f"ram \u0024{SYM[k]:02x} #{v}" for k, v in fields.items()]


def at(frame):
    return f"stepWhile {{!(pc == {PC} && _fCount == #{6 + frame})}}"


def session(name, commands, rom=None, extra=()):
    rom = rom or ROM
    directory = BASE / name
    directory.mkdir()
    lines = []
    expected = []
    for command in commands:
        if isinstance(command, dict):
            slot = len(expected)
            expected.append(command)
            lines += [f"ram \u0024{SCRATCH:02x} " "{_fCount & $ff} {_fCount >> #8} {_scanEnd & $ff} "
                      "{_scanEnd >> #8} {pc & $ff} {pc >> #8} sp $ab $cd $ed",
                      f"saveState {slot}"]
        else:
            lines.append(command)
    (directory / "autoexec.script").write_text("\n".join(lines) + "\n", encoding="ascii")
    proc = subprocess.Popen([STELLA, "-basedir", directory, "-snapsavedir", directory,
                             "-ss1x", "1", *HIDDEN, *extra, "-debug", rom], cwd=directory)
    try:
        last = directory / f"state/{rom.stem}.st{len(expected)-1}"
        deadline = time.monotonic() + 180
        while not last.exists() or last.stat().st_size == 0:
            if proc.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError(f"Stella did not finish {directory}")
            time.sleep(.1)
        size = last.stat().st_size
        time.sleep(.2)
        while last.stat().st_size != size:
            if proc.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError(f"Stella did not finish writing {last}")
            size = last.stat().st_size
            time.sleep(.2)
        for i, checks in enumerate(expected):
            state = (directory / f"state/{rom.stem}.st{i}").read_bytes()
            ram = ram_of(state)
            values = {k: ram[v-128] for k,v in SYM.items() if 128 <= v < SCRATCH}
            values.update({k:int.from_bytes(ram[a:a+2], "little") for k,a in
                           [("frame",SCRATCH-128), ("lines",SCRATCH-126), ("pc",SCRATCH-124)]},
                          sp=ram[SCRATCH-122])
            observed = {k:values[k] for k in checks}
            RESULTS.append(dict(session=name, slot=i, observed=observed))
            if observed != checks:
                raise AssertionError((name, i, observed, checks))
    finally:
        proc.terminate()
        proc.wait()
        (BASE / "results.json").write_text(json.dumps(RESULTS, indent=2))


START = ["frame #5", f"runToPc {PC}"]


def fixture(x=100, y=96, o=120, kind=1, yo=96, **extra):
    return START + poke(PlayerX=x, PlayerY=y, Active=1, ObstacleX=o,
                        ObstacleY=yo, ObstacleType=kind, **extra)


def check(n, **expected):
    return [at(n), dict(frame=6+n, lines=262, **expected)]


def jump_cases():
    fire = "joy0Fire #0"
    release = "joy0Fire #1"
    session("jump", START + [fire] + check(1, JumpAge=0) +
            ["joy0Right #0", "joy0Down #0"] + check(5, PlayerX=116, PlayerY=100) +
            ["joy0Right #1", "joy0Down #1", release, at(9), fire] +
            check(13, PlayerZ=10) + [release] + check(34, PlayerZ=1) +
            [fire] + check(35, PlayerZ=0, CurrentPose=0, JumpAge=34) +
            check(39, JumpAge=34) + [release, at(40), fire] + check(41, JumpAge=0))
    for name, kind, edge, impact_frame in [("low-hole",0,11,None), ("low-bar",1,11,None)]:
        session(name, fixture(kind=kind) + [at(edge-1), fire] +
                check(impact_frame or 15, FallLeft=15 if impact_frame else 0) +
                check(25, Crossings=0) + check(26, Crossings=int(not impact_frame)) +
                check(27, Crossings=int(not impact_frame)))


def contact_cases():
    for y in (82,83,96,97):
        hit = 83 <= y <= 96
        session(f"risk-{y}", fixture(y=y) + check(14, Active=1, ObstacleX=106) +
                check(15, Active=1, FallLeft=15 if hit else 0))
    for y, hit in ((104, True), (109, False)):
        session(f"hole-vertical-{y}", fixture(y=y, kind=0) +
                check(15, Active=1, FallLeft=15 if hit else 0))
    for kind in (0, 1):
        impact_frame = 15
        session(f"impact-retains-{kind}", fixture(kind=kind) +
                check(impact_frame, Active=1, ObstacleX=120-impact_frame, FallLeft=15, PassState=2, Crossings=0) +
                check(impact_frame+14, Active=1, ObstacleX=106-impact_frame, FallLeft=1, Crossings=0) +
                check(impact_frame+15, Active=1, ObstacleX=105-impact_frame, Protection=90, Crossings=0) +
                check(impact_frame+104, Active=1, ObstacleX=16-impact_frame, Protection=1, Crossings=0) +
                check(127, Active=1, ObstacleX=249, Crossings=0) +
                check(128, Active=0, ObstacleX=248, WorldGap=0, Crossings=0) +
                check(159, Active=0, WorldGap=31) +
                check(160, Active=1, ObstacleX=159, WorldGap=0))
    session("reaction",fixture(x=120,o=159) + check(33,Active=1,ObstacleX=126) +
            check(34,FallLeft=15))
    session("dodge",fixture(x=120,o=159) + [at(28),"joy0Down #0"] +
            check(33,PlayerY=101) + ["joy0Down #1"] + check(34,Active=1,FallLeft=0) +
            check(166,Active=1,ObstacleX=249) + check(167,Active=0,ObstacleX=248) +
            check(198,WorldGap=31) + check(199,Active=1,ObstacleX=159,Crossings=0))
    session("landing",fixture(o=105,JumpAge=33,PlayerZ=1) +
            check(1,FallLeft=15,JumpAge=34,PlayerZ=0,Active=1))
    session("half-entry",fixture(o=106,JumpAge=12,PlayerZ=10) + ["joy0Right #0"] +
            check(1,Active=1,PassState=1,PlayerZ=10))
    # dx=-5 -> -7 exits at t=1/2; dy=-14 -> -13 enters immediately.
    session("between",fixture(o=95,y=82) + ["joy0Right #0","joy0Down #0"] +
            check(1,FallLeft=15))
    # dx=-6 -> -8 and dy=-14 -> -13: only the initial corner coincides.
    session("corner",fixture(o=94,y=82) + ["joy0Right #0","joy0Down #0"] +
            check(1,FallLeft=0,Active=1,Crossings=0))
    inject = poke(Active=1,ObstacleX=105,ObstacleY=96,PassState=0)
    session("recovery",fixture() + check(15,FallLeft=15,Active=1,CurrentPose=3) +
            ["joy0Fire #0","joy0Right #0"] + check(29,PlayerX=100,FallLeft=1,CurrentPose=3) +
            inject + check(30,PlayerX=101,CurrentPose=0,Protection=90,PassState=2,JumpAge=34) +
            ["joy0Right #1"] + check(33,Protection=87) + check(34,Protection=86) +
            [at(118)] + inject + check(119,Protection=1,FallLeft=0) +
            check(120,FallLeft=15,Active=1,Protection=0))


# Barricade bitmap; step07 replaces it with its fence (D07-20).
RAMP_PATTERNS = [0x07, 0x0f, 0x1f, 0x3b, 0x73, 0xe3, 0xc3, 0xc3, 0xc0, 0xc0, 0xc0, 0xc0]


def ramp_cases():
    for y, hit in ((82, False), (83, True), (96, True), (97, False)):
        session(f"ramp-y{y}", fixture(y=y, o=106) +
                check(1, FallLeft=15 if hit else 0))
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
    patterns = RAMP_PATTERNS
    cases = (("center", 121, 0), ("right", 160, -7), ("left", 252, 5))
    # With the logic in the overscan (step06), Prepare runs before the next
    # Update, so the rows for the poked state are read one frame later.
    late = 1 if "WaitOverscan" in SYM else 0
    if "LsrChain" in SYM:
        # step08 clips through a shift chain for reachable columns only (at most
        # 159): poke positions the game can hold and read that frame's rows.
        cases, late = (("center", 121, 0), ("right", 159, -7), ("left", 251, 5)), 0
    for name, start, shift in cases:
        session(f"ramp-clip-{name}", fixture(o=start) + check(1 + late, Active=1, P1Top=106))
        data = (BASE / f"ramp-clip-{name}" / "state" / f"{ROM.stem}.st0").read_bytes()
        ram = ram_of(data)
        actual = list(ram[SYM["Rows"] - 128:SYM["Rows"] - 128 + 12])
        expected = [((v << shift) & 255) if shift > 0 else (v >> -shift)
                    for v in patterns]
        if actual != expected:
            raise AssertionError((name, actual, expected))


def timing():
    for name, commands in [("cross",fixture(o=108,JumpAge=12,PlayerZ=10)+["joy0Right #0"]),
                           ("fall",fixture())]:
        # The scripts were written for step05 ($f033); use this ROM's boundary.
        positive = (ROOT/"scripts/stella-step05-control.script").read_text().replace("$f033", PC).splitlines()
        negative = (ROOT/"scripts/stella-step05-negative.script").read_text().replace("$f033", PC).splitlines()
        final = dict(frame=306,pc=SYM["FrameMeasured"],lines=262)
        if name == "cross":
            final["Crossings"] = 1
        session("timing-"+name,commands+[dict(frame=6,pc=SYM["FrameMeasured"],lines=262)] +
                positive+[final, "loadState 0"] +
                negative+[dict(frame=7,pc=SYM["FrameMeasured"],lines=262)])


if __name__ == "__main__":
    print(BASE, flush=True)
    jump_cases()
    contact_cases()
    ramp_cases()
    timing()

