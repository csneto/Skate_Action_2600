"""Run directed Stella 7.0c debugger sessions on Windows. Retain scripts, PNGs and states."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
ROM = ROOT / "build/step05/step05.bin"
STELLA = ROOT / ".tools/stella/expanded/Stella-7.0c/Stella.exe"
SYM = {k: int(v, 16) for k, v in re.findall(r"^(\w+)\s+([0-9a-f]{4})\b",
                                            ROM.with_suffix(".sym").read_text(), re.M)}
PC = f"\u0024{SYM['FrameMeasured']:04x}"
BASE = Path(tempfile.mkdtemp(prefix="stella-", dir=ROM.parent))
RESULTS = []


def poke(**fields):
    return [f"ram \u0024{SYM[k]:02x} #{v}" for k, v in fields.items()]


def at(frame):
    return f"stepWhile {{!(pc == {PC} && _fCount == #{6 + frame})}}"


def session(name, commands, rom=ROM):
    directory = BASE / name
    directory.mkdir()
    lines = []
    expected = []
    for command in commands:
        if isinstance(command, dict):
            slot = len(expected)
            expected.append(command)
            lines += ["ram $d0 {_fCount & $ff} {_fCount >> #8} {_scanEnd & $ff} "
                      "{_scanEnd >> #8} {pc & $ff} {pc >> #8} sp $ab $cd $ed",
                      f"saveState {slot}"]
        else:
            lines.append(command)
    (directory / "autoexec.script").write_text("\n".join(lines) + "\n", encoding="ascii")
    proc = subprocess.Popen([STELLA, "-basedir", directory, "-snapsavedir", directory,
                             "-ss1x", "1", "-debug", rom], cwd=directory)
    try:
        last = directory / f"state/{rom.stem}.st{len(expected)-1}"
        deadline = time.monotonic() + 180
        while not last.exists() or last.stat().st_size < 2048:
            if proc.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError(f"Stella did not finish {directory}")
            time.sleep(.1)
        for i, checks in enumerate(expected):
            state = (directory / f"state/{rom.stem}.st{i}").read_bytes()
            start = state.index(bytes.fromhex("abcded")) - 0x57
            ram = state[start:start+128]
            values = {k: ram[v-128] for k,v in SYM.items() if 128 <= v < 0xd0}
            values.update({k:int.from_bytes(ram[a:a+2], "little") for k,a in
                           [("frame",80), ("lines",82), ("pc",84)]}, sp=ram[86])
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
            check(13, PlayerZ=10) + [release] + check(30, PlayerZ=1) +
            [fire] + check(31, PlayerZ=0, CurrentPose=0, JumpAge=30) +
            check(35, JumpAge=30) + [release, at(36), fire] + check(37, JumpAge=0))
    for name, kind, edge, impact in [("low-hole",0,11,False), ("low-bar",1,11,True),
                                     ("full-bar",1,7,False)]:
        session(name, fixture(kind=kind) + [at(edge-1), fire] +
                check(15, FallLeft=15 if impact else 0, OldZ=3 if edge==11 else 8) +
                check(25, Crossings=0) + check(26, Crossings=int(not impact)) +
                check(27, Crossings=int(not impact)))


def contact_cases():
    for y in (96,92,91):
        hit = y != 91
        session(f"risk-{y}", fixture(y=y) + check(14, Active=1, ObstacleX=106) +
                check(15, Active=int(not hit), FallLeft=15 if hit else 0))
    session("reaction",fixture(x=120,o=159) + check(33,Active=1,ObstacleX=126) +
            check(34,FallLeft=15))
    session("dodge",fixture(x=120,o=159) + [at(28),"joy0Up #0"] +
            check(33,PlayerY=91) + ["joy0Up #1"] + check(34,Active=1,FallLeft=0) +
            check(166,Active=1,ObstacleX=249) + check(167,Active=0,ObstacleX=248) +
            check(198,WorldGap=31) + check(199,Active=1,ObstacleX=159,Crossings=0))
    session("landing",fixture(o=106,JumpAge=29,PlayerZ=1) +
            check(1,FallLeft=15,JumpAge=30,PlayerZ=0,Active=0))
    session("half-entry",fixture(o=107,JumpAge=6,PlayerZ=8) + ["joy0Right #0"] +
            check(1,Active=1,PassState=1,PlayerZ=8))
    # dx=-5 -> -7 exits at t=1/2; dy=-5 -> -4 enters immediately.
    session("between",fixture(o=95,y=91) + ["joy0Right #0","joy0Down #0"] +
            check(1,FallLeft=15))
    # dx=-6 -> -8 and dy=-5 -> -4: only the initial corner coincides.
    session("corner",fixture(o=94,y=91) + ["joy0Right #0","joy0Down #0"] +
            check(1,FallLeft=0,Active=1,Crossings=0))
    inject = poke(Active=1,ObstacleX=105,ObstacleY=96,PassState=0)
    session("recovery",fixture() + check(15,FallLeft=15,Active=0,CurrentPose=3) +
            ["joy0Fire #0","joy0Right #0"] + check(29,PlayerX=100,FallLeft=1,CurrentPose=3) +
            inject + check(30,PlayerX=101,CurrentPose=0,Protection=90,PassState=2,JumpAge=30) +
            ["joy0Right #1"] + check(33,Protection=87) + check(34,Protection=86) +
            [at(118)] + inject + check(119,Protection=1,FallLeft=0) +
            check(120,FallLeft=15,Active=0,Protection=0))


def timing():
    for name, commands in [("cross",fixture(o=114)+["joy0Fire #0"]),("fall",fixture())]:
        positive = (ROOT/"scripts/stella-step05-control.script").read_text().splitlines()
        negative = (ROOT/"scripts/stella-step05-negative.script").read_text().splitlines()
        session("timing-"+name,commands+[dict(frame=6,pc=SYM["FrameMeasured"],lines=262)] +
                positive+[dict(frame=306,pc=SYM["FrameMeasured"],lines=262),
                          "loadState 0"] + negative+[dict(frame=7,pc=SYM["FrameMeasured"],lines=262)])


if __name__ == "__main__":
    print(BASE, flush=True)
    jump_cases()
    contact_cases()
    timing()

