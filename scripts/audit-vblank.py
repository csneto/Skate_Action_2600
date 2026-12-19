#!/usr/bin/env python3
"""Static worst-case VBLANK audit for Skate Action 2600 ROMs (standard library only).

Usage:
    python scripts/audit-vblank.py build/step05/step05.bin build/step05/step05.sym

Method (see docs/AUDIT_VBLANK_STEP05.md):
  * Loop-free routines (Update, MoveJoystick, Sweep) are bounded by the longest
    path of their control-flow graph, disassembled from the BIN. Every taken
    branch costs +1 (+1 more when the target is on another page) and every
    indexed read is charged the page-crossing cycle even when it cannot occur,
    so the result is a sound upper bound. A back edge aborts the analysis.
  * Prepare and SetHorizPos contain bounded loops. They are executed on a
    cycle-counting 6502 interpreter for every reachable value of the inputs
    that select their paths (Active, ObstacleType, ObstacleX, Protection,
    CurrentPose; horizontal positions 0..159), which yields their exact maximum.
  * The frame segment from the TIM64T write to the first INTIM read is then
    composed with WSYNC rounding to 76-cycle lines.
Only documented 6502 instructions are supported (D01-77); an unknown opcode stops
the audit.
"""
import sys

# opcode: (mnemonic, mode, base cycles, page-cross penalty applies)
OPS = {}
def _op(m, mode, pairs):
    for code, cyc, pen in pairs:
        OPS[code] = (m, mode, cyc, pen)
for m, base in (('ORA', 0x00), ('AND', 0x20), ('EOR', 0x40), ('ADC', 0x60),
                ('LDA', 0xA0), ('CMP', 0xC0), ('SBC', 0xE0)):
    _op(m, 'izx', [(base + 0x01, 6, False)]); _op(m, 'zp', [(base + 0x05, 3, False)])
    _op(m, 'imm', [(base + 0x09, 2, False)]); _op(m, 'abs', [(base + 0x0D, 4, False)])
    _op(m, 'izy', [(base + 0x11, 5, True)]); _op(m, 'zpx', [(base + 0x15, 4, False)])
    _op(m, 'aby', [(base + 0x19, 4, True)]); _op(m, 'abx', [(base + 0x1D, 4, True)])
_op('STA', 'izx', [(0x81, 6, False)]); _op('STA', 'zp', [(0x85, 3, False)])
_op('STA', 'abs', [(0x8D, 4, False)]); _op('STA', 'izy', [(0x91, 6, False)])
_op('STA', 'zpx', [(0x95, 4, False)]); _op('STA', 'aby', [(0x99, 5, False)])
_op('STA', 'abx', [(0x9D, 5, False)])
for m, base in (('ASL', 0x00), ('ROL', 0x20), ('LSR', 0x40), ('ROR', 0x60)):
    _op(m, 'acc', [(base + 0x0A, 2, False)]); _op(m, 'zp', [(base + 0x06, 5, False)])
    _op(m, 'abs', [(base + 0x0E, 6, False)]); _op(m, 'zpx', [(base + 0x16, 6, False)])
    _op(m, 'abx', [(base + 0x1E, 7, False)])
for m, base in (('DEC', 0xC0), ('INC', 0xE0)):
    _op(m, 'zp', [(base + 0x06, 5, False)]); _op(m, 'abs', [(base + 0x0E, 6, False)])
    _op(m, 'zpx', [(base + 0x16, 6, False)]); _op(m, 'abx', [(base + 0x1E, 7, False)])
_op('LDX', 'imm', [(0xA2, 2, False)]); _op('LDX', 'zp', [(0xA6, 3, False)])
_op('LDX', 'abs', [(0xAE, 4, False)]); _op('LDX', 'zpy', [(0xB6, 4, False)])
_op('LDX', 'aby', [(0xBE, 4, True)])
_op('LDY', 'imm', [(0xA0, 2, False)]); _op('LDY', 'zp', [(0xA4, 3, False)])
_op('LDY', 'abs', [(0xAC, 4, False)]); _op('LDY', 'zpx', [(0xB4, 4, False)])
_op('LDY', 'abx', [(0xBC, 4, True)])
_op('STX', 'zp', [(0x86, 3, False)]); _op('STX', 'abs', [(0x8E, 4, False)])
_op('STX', 'zpy', [(0x96, 4, False)])
_op('STY', 'zp', [(0x84, 3, False)]); _op('STY', 'abs', [(0x8C, 4, False)])
_op('STY', 'zpx', [(0x94, 4, False)])
for m, code in (('CPX', 0xE0), ('CPY', 0xC0)):
    _op(m, 'imm', [(code, 2, False)]); _op(m, 'zp', [(code + 4, 3, False)])
    _op(m, 'abs', [(code + 0x0C, 4, False)])
_op('BIT', 'zp', [(0x24, 3, False)]); _op('BIT', 'abs', [(0x2C, 4, False)])
for m, code in (('BPL', 0x10), ('BMI', 0x30), ('BVC', 0x50), ('BVS', 0x70),
                ('BCC', 0x90), ('BCS', 0xB0), ('BNE', 0xD0), ('BEQ', 0xF0)):
    _op(m, 'rel', [(code, 2, False)])
_op('JMP', 'abs', [(0x4C, 3, False)]); _op('JMP', 'ind', [(0x6C, 5, False)])
_op('JSR', 'abs', [(0x20, 6, False)]); _op('RTS', 'imp', [(0x60, 6, False)])
_op('RTI', 'imp', [(0x40, 6, False)]); _op('BRK', 'imp', [(0x00, 7, False)])
_op('PHA', 'imp', [(0x48, 3, False)]); _op('PLA', 'imp', [(0x68, 4, False)])
_op('PHP', 'imp', [(0x08, 3, False)]); _op('PLP', 'imp', [(0x28, 4, False)])
for m, code in (('CLC', 0x18), ('SEC', 0x38), ('CLI', 0x58), ('SEI', 0x78),
                ('CLV', 0xB8), ('CLD', 0xD8), ('SED', 0xF8), ('TAX', 0xAA),
                ('TXA', 0x8A), ('TAY', 0xA8), ('TYA', 0x98), ('TSX', 0xBA),
                ('TXS', 0x9A), ('INX', 0xE8), ('INY', 0xC8), ('DEX', 0xCA),
                ('DEY', 0x88), ('NOP', 0xEA)):
    _op(m, 'imp', [(code, 2, False)])
LEN = {'imp': 1, 'acc': 1, 'imm': 2, 'zp': 2, 'zpx': 2, 'zpy': 2, 'izx': 2,
       'izy': 2, 'rel': 2, 'abs': 3, 'abx': 3, 'aby': 3, 'ind': 3}
BRANCHES = {'BPL', 'BMI', 'BVC', 'BVS', 'BCC', 'BCS', 'BNE', 'BEQ'}
LINE = 76
VBLANK_TIMER, VBLANK_WRITE = 43, 4
OVERSCAN_WRITE = 11
PLAYER_X_MAX = 120
TIMER_CYCLES = 43 * 64


class Rom:
    def __init__(self, path):
        data = open(path, 'rb').read()
        if len(data) != 4096:
            raise SystemExit('BIN must be 4096 bytes')
        self.data = data

    def byte(self, addr):
        return self.data[addr & 0x0FFF]

    def decode(self, pc):
        code = self.byte(pc)
        if code not in OPS:
            raise SystemExit(f'undocumented or unsupported opcode ${code:02X} at ${pc:04X}')
        m, mode, cyc, pen = OPS[code]
        n = LEN[mode]
        operand = self.byte(pc + 1) if n == 2 else (self.byte(pc + 1) | self.byte(pc + 2) << 8) if n == 3 else None
        return m, mode, cyc, pen, n, operand


def read_sym(path):
    sym = {}
    for line in open(path, encoding='latin-1'):
        parts = line.split()
        if len(parts) >= 2:
            try:
                sym[parts[0]] = int(parts[1], 16)
            except ValueError:
                pass
    return sym


# ---------- static longest path for loop-free routines ----------
def wcet_static(rom, entry, cache, stack=()):
    """Longest path (cycles) from entry to its RTS, including the final RTS."""
    if entry in cache:
        return cache[entry]
    if entry in stack:
        raise SystemExit(f'recursion at ${entry:04X}')
    memo, onpath = {}, set()

    def longest(pc):
        if pc in memo:
            return memo[pc]
        if pc in onpath:
            raise SystemExit(f'loop (back edge) reaches ${pc:04X} from ${entry:04X}: not loop-free')
        onpath.add(pc)
        m, mode, cyc, pen, n, opd = rom.decode(pc)
        cost = cyc + (1 if pen else 0)          # conservative page crossing
        nxt = pc + n
        if m == 'RTS':
            res = cost
        elif m == 'JMP':
            if mode != 'abs':
                raise SystemExit('indirect JMP not supported')
            res = cost + longest(opd)
        elif m == 'JSR':
            res = cost + wcet_static(rom, opd, cache, stack + (entry,)) + longest(nxt)
        elif m in BRANCHES:
            target = (nxt + (opd - 256 if opd >= 128 else opd)) & 0xFFFF
            taken = cost + 1 + (1 if (target & 0xFF00) != (nxt & 0xFF00) else 0) + longest(target)
            res = max(taken, cost + longest(nxt))
        elif m in ('BRK', 'RTI'):
            raise SystemExit(f'{m} inside audited routine at ${pc:04X}')
        else:
            res = cost + longest(nxt)
        onpath.discard(pc)
        memo[pc] = res
        return res

    cache[entry] = longest(entry)
    return cache[entry]


# ---------- cycle-counting interpreter (for routines with bounded loops) ----------
class Cpu:
    def __init__(self, rom, ram=None, inputs=None):
        self.rom, self.ram = rom, bytearray(ram or bytes(128))
        self.inputs = inputs or {}
        self.a = self.x = self.y = 0
        self.sp, self.c, self.z, self.n, self.v, self.d = 0xFF, 0, 0, 0, 0, 0
        self.cycles = 0
        self.wsync = 0

    def rd(self, a):
        a &= 0x1FFF
        if a & 0x1000:
            return self.rom.byte(a)
        if (a & 0x1280) == 0x0080:
            return self.ram[a & 0x7F]
        if (a & 0x1280) == 0x0280:
            return self.inputs.get(a & 0x02FF, 0xFF)
        return self.inputs.get(('tia', a & 0x0F), 0x80)

    def wr(self, a, v):
        a &= 0x1FFF
        if (a & 0x1280) == 0x0080:
            self.ram[a & 0x7F] = v & 0xFF
        elif (a & 0x1080) == 0 and (a & 0x3F) == 0x02:   # WSYNC
            self.wsync += 1
            self.cycles = -(-self.cycles // LINE) * LINE

    def nz(self, v):
        v &= 0xFF
        self.z, self.n = int(v == 0), v >> 7
        return v

    def run(self, pc, stop, limit=100000):
        self.ram_check = True
        steps = 0
        while pc != stop:
            steps += 1
            if steps > limit:
                raise SystemExit('step limit')
            m, mode, cyc, pen, n, opd = self.rom.decode(pc)
            nxt = (pc + n) & 0xFFFF
            addr = None
            if mode in ('zp', 'abs'):
                addr = opd
            elif mode in ('zpx', 'zpy'):
                addr = (opd + (self.x if mode == 'zpx' else self.y)) & 0xFF
            elif mode in ('abx', 'aby'):
                addr = (opd + (self.x if mode == 'abx' else self.y)) & 0xFFFF
                if pen and (addr & 0xFF00) != (opd & 0xFF00):
                    cyc += 1
            elif mode == 'izy':
                base = self.ram[opd & 0x7F] | self.ram[(opd + 1) & 0x7F] << 8
                addr = (base + self.y) & 0xFFFF
                if pen and (addr & 0xFF00) != (base & 0xFF00):
                    cyc += 1
            elif mode == 'izx':
                p = (opd + self.x) & 0xFF
                addr = self.ram[p & 0x7F] | self.ram[(p + 1) & 0x7F] << 8
            val = opd if mode == 'imm' else None
            def src():
                return val if val is not None else (self.a if mode == 'acc' else self.rd(addr))
            self.cycles += cyc
            if m in ('LDA', 'LDX', 'LDY'):
                setattr(self, m[2].lower(), self.nz(src()))
            elif m in ('STA', 'STX', 'STY'):
                self.wr(addr, getattr(self, m[2].lower()))
            elif m in ('AND', 'ORA', 'EOR'):
                s = src()
                self.a = self.nz(self.a & s if m == 'AND' else self.a | s if m == 'ORA' else self.a ^ s)
            elif m in ('ADC', 'SBC'):
                if self.d:                      # BCD, valid digits only
                    s = src()
                    if m == 'ADC':
                        lo = (self.a & 15) + (s & 15) + self.c
                        hi = (self.a >> 4) + (s >> 4) + (lo > 9)
                        lo, self.c = (lo - 10 if lo > 9 else lo), int(hi > 9)
                        hi = hi - 10 if hi > 9 else hi
                    else:
                        lo = (self.a & 15) - (s & 15) - (1 - self.c)
                        hi = (self.a >> 4) - (s >> 4) - (lo < 0)
                        lo, self.c = (lo + 10 if lo < 0 else lo), int(hi >= 0)
                        hi = hi + 10 if hi < 0 else hi
                    self.a = self.nz(hi << 4 | lo)
                    pc = nxt
                    continue
                s = src() if m == 'ADC' else src() ^ 0xFF
                r = self.a + s + self.c
                self.v = int(((self.a ^ r) & (s ^ r) & 0x80) != 0)
                self.c, self.a = int(r > 0xFF), self.nz(r)
            elif m in ('CMP', 'CPX', 'CPY'):
                reg = {'CMP': self.a, 'CPX': self.x, 'CPY': self.y}[m]
                r = reg - src()
                self.c = int(r >= 0)
                self.nz(r)
            elif m == 'BIT':
                s = src()
                self.z, self.n, self.v = int((self.a & s) == 0), s >> 7, (s >> 6) & 1
            elif m in ('ASL', 'LSR', 'ROL', 'ROR'):
                s = src()
                if m == 'ASL': r, self.c = s << 1, s >> 7
                elif m == 'LSR': r, self.c = s >> 1, s & 1
                elif m == 'ROL': r, self.c = (s << 1) | self.c, s >> 7
                else: r, self.c = (s >> 1) | (self.c << 7), s & 1
                r = self.nz(r)
                if mode == 'acc': self.a = r
                else: self.wr(addr, r)
            elif m in ('INC', 'DEC'):
                self.wr(addr, self.nz(src() + (1 if m == 'INC' else -1)))
            elif m in ('INX', 'DEX'):
                self.x = self.nz(self.x + (1 if m == 'INX' else -1))
            elif m in ('INY', 'DEY'):
                self.y = self.nz(self.y + (1 if m == 'INY' else -1))
            elif m in ('TAX', 'TAY', 'TXA', 'TYA'):
                v = getattr(self, m[1].lower())
                setattr(self, m[2].lower(), self.nz(v))
            elif m == 'PHA':
                self.wr(0x100 | self.sp, self.a); self.sp = (self.sp - 1) & 0xFF
            elif m == 'TSX': self.x = self.nz(self.sp)
            elif m == 'TXS': self.sp = self.x
            elif m in ('CLC', 'SEC'): self.c = int(m == 'SEC')
            elif m in ('CLD', 'SED'): self.d = int(m == 'SED')
            elif m == 'CLV': self.v = 0
            elif m in ('CLI', 'SEI', 'NOP'): pass
            elif m in BRANCHES:
                flag = {'BPL': not self.n, 'BMI': self.n, 'BVC': not self.v, 'BVS': self.v,
                        'BCC': not self.c, 'BCS': self.c, 'BNE': not self.z, 'BEQ': self.z}[m]
                if flag:
                    target = (nxt + (opd - 256 if opd >= 128 else opd)) & 0xFFFF
                    self.cycles += 1 + (1 if (target & 0xFF00) != (nxt & 0xFF00) else 0)
                    nxt = target
            elif m == 'JMP':
                nxt = opd if mode == 'abs' else self.rd(opd) | self.rd((opd & 0xFF00) | ((opd + 1) & 0xFF)) << 8
            elif m == 'JSR':
                ret = (pc + 2) & 0xFFFF
                self.ram[self.sp & 0x7F] = ret >> 8; self.sp = (self.sp - 1) & 0xFF
                self.ram[self.sp & 0x7F] = ret & 0xFF; self.sp = (self.sp - 1) & 0xFF
                nxt = opd
            elif m == 'RTS':
                self.sp = (self.sp + 1) & 0xFF; lo = self.ram[self.sp & 0x7F]
                self.sp = (self.sp + 1) & 0xFF; hi = self.ram[self.sp & 0x7F]
                nxt = ((hi << 8 | lo) + 1) & 0xFFFF
            else:
                raise SystemExit(f'{m} not modelled at ${pc:04X}')
            pc = nxt
        return self.cycles


def call(rom, entry, ram, regs=None, start_cycle=0):
    """Run a subroutine via a JSR-like frame; returns cycles incl. RTS (not the JSR)."""
    cpu = Cpu(rom, ram)
    cpu.cycles = start_cycle
    for k, v in (regs or {}).items():
        setattr(cpu, k, v)
    cpu.sp = 0xFD
    cpu.ram[0x7F], cpu.ram[0x7E] = 0xFF, 0xFE      # return to $FFFF
    cpu.run(entry, 0xFFFF)
    return cpu.cycles - start_cycle, cpu


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    rom, sym = Rom(sys.argv[1]), read_sym(sys.argv[2])
    need = ['Update', 'Prepare', 'SetHorizPos', 'MoveJoystick', 'Sweep', 'FrameMeasured', 'WaitVBlank']
    missing = [n for n in need if n not in sym]
    if missing:
        raise SystemExit(f'missing symbols: {missing}')
    v = {n: sym[n] - 0x80 for n in ('Active', 'ObstacleX', 'ObstacleType', 'Protection', 'CurrentPose')}

    cache = {}
    # Input-independent routines with a fixed loop (step06 InitGame clears the game
    # RAM) are timed exactly on the interpreter instead of by the loop-free analysis.
    for name in ('InitGame', 'InitDay'):
        if name in sym:
            cache[sym[name]] = call(rom, sym[name], bytearray(128))[0]
            print(f"{name} (fixed loop, interpreted): {cache[sym[name]]} cycles")
    upd_full = wcet_static(rom, sym['Update'], cache)
    sweep_full = cache[sym['Sweep']]
    # Early exit of Sweep when the obstacle is not within 8 px of the player.
    far = sym.get('FarAway')
    sweep_far = longest_to(rom, sym['Sweep'], far) + 6 if far else sweep_full
    cache2 = {k: v for k, v in cache.items() if k not in (sym['Sweep'], sym['Update'], sym['MoveJoystick'])}
    cache2[sym['Sweep']] = sweep_far
    upd_far = wcet_static(rom, sym['Update'], cache2)
    print(f"Update static longest path: {upd_full} cycles with full Sweep ({sweep_full}); "
          f"{upd_far} when Sweep exits early ({sweep_far}); MoveJoystick {cache[sym['MoveJoystick']]}")

    # step08: the frame in which the clouds move is the longest one.
    cloud_ram = {sym['CloudTick'] - 0x80: 31} if 'PrepareScene' in sym else {}

    def prepare(active, typ, ox):
        best = 0
        for prot in range(0, 91):
            for pose in range(4):
                ram = bytearray(128)
                for address, value in cloud_ram.items():
                    ram[address] = value
                ram[v['Active']], ram[v['ObstacleType']] = active, typ
                ram[v['ObstacleX']], ram[v['Protection']], ram[v['CurrentPose']] = ox, prot, pose
                best = max(best, call(rom, sym['Prepare'], ram)[0])
        return best

    def horiz(maxpos):
        return max(call(rom, sym['SetHorizPos'], bytearray(128), {'a': p, 'x': 0}, 1)[0] + 1 - LINE
                   for p in range(maxpos + 1))

    # Reachable obstacle positions while active: 159..0 and $FF..$F9 ($F8 deactivates in Update).
    right = [o for o in range(153, 160)]
    left = list(range(0xF9, 0x100))
    centre = list(range(0, 153))
    # 06.6: the coin part of Prepare runs after the obstacle part and depends only on
    # the coin variables, so its worst extra cost over an inactive coin is added.
    coin_extra = 0
    if 'CoinActive' in sym:
        c = {n: sym[n] - 0x80 for n in ('CoinActive', 'CoinX', 'CoinType', 'CoinY')}
        def with_coin(active, typ, x):
            ram = bytearray(128)
            for address, value in cloud_ram.items():
                ram[address] = value
            ram[c['CoinActive']], ram[c['CoinType']], ram[c['CoinX']], ram[c['CoinY']] = active, typ, x, 136
            return call(rom, sym['Prepare'], ram)[0]
        base = with_coin(0, 0, 0)
        coin_extra = max(with_coin(a, t, x) for a in (0, 1) for t in (0, 1) for x in range(0, 156)) - base
        print(f"Coin part of Prepare: worst {coin_extra} cycles over an inactive coin at X=0")
    p_inactive = prepare(0, 0, 0)
    p_right = max(prepare(1, t, o) for t in (0, 1) for o in right)
    p_left = max(prepare(1, t, o) for t in (0, 1) for o in left)
    p_centre = max(prepare(1, t, o) for t in (0, 1) for o in centre)
    print(f"Prepare exhaustive max: inactive {p_inactive}, centre 0..152 {p_centre}, "
          f"right clip 153..159 {p_right}, left clip $F9..$FF {p_left}")
    h_player, h_right, h_left, h_centre = horiz(PLAYER_X_MAX), horiz(152), horiz(0), horiz(152)

    overscan_logic = 'WaitOverscan' in sym     # step06 (D06-02): Update runs in the overscan

    def compose(upd, prep, h0, h1):
        """Cycle (from the start of the TIM64T line) at which the first INTIM read completes."""
        t = VBLANK_WRITE
        if not overscan_logic:
            t += 6 + upd                        # jsr Update ... rts
        t += 6 + prep                           # jsr Prepare ... rts
        t += 3 + 2 + 6
        t = -(-t // LINE) * LINE + h0           # WSYNC inside SetHorizPos(P0)
        t += 3 + 2 + 6
        t = -(-t // LINE) * LINE + h1           # WSYNC inside SetHorizPos(P1)
        t = -(-t // LINE) * LINE                # sta WSYNC before HMOVE
        t += 3 + 2 + 3 + 2 + 3                  # HMOVE, COLUBK, Line
        return t + 4                            # lda INTIM reads on its last cycle

    def compose_hud(prep):
        """step06 06.5: VBLANK positions the score sprites (fixed X) and sets up the HUD;
        the game sprites are positioned in HUD lines 13-14 (visible kernel)."""
        t = VBLANK_WRITE + 6 + prep             # jsr Prepare ... rts (includes digit pointers, HmP1)
        t += 2 + 2 + 6
        t = -(-t // LINE) * LINE + hud0          # WSYNC inside SetHorizPos(HudX)
        t += 2 + 2 + 6
        t = -(-t // LINE) * LINE + hud1          # WSYNC inside SetHorizPos(HudX+8)
        t = -(-t // LINE) * LINE                 # sta WSYNC before VBlankTail
        t += longest_to(rom, sym['VBlankTail'], sym['WaitVBlank'])
        return t + 4

    # Sweep can run fully only when ObstacleX is in 0..127 or $F8..$FF (NearScreen).
    u_full, u_far = (0, 0) if overscan_logic else (upd_full, upd_far)
    cases = [
        ('obstacle inactive (spawn path included)', u_far, max(p_inactive, p_right), h_player, h_right),
        ('right clip 153..159 (Sweep exits early)', u_far, p_right, h_player, h_right),
        # With ObstacleX = $100-k (k=1..7) Sweep passes its range test only when
        # PlayerX <= 8-k <= 7; otherwise it exits early.
        ('left clip $F9..$FF, PlayerX <= 7 (full Sweep)', u_full, p_left, horiz(7), h_left),
        ('left clip $F9..$FF, PlayerX >= 8 (Sweep exits early)', u_far, p_left, h_player, h_left),
        ('centre 0..152 (full Sweep)', u_full, p_centre, h_player, h_centre),
    ]
    if 'VBlankTail' in sym:
        def horiz_at(p):
            return call(rom, sym['SetHorizPos'], bytearray(128), {'a': p, 'x': 0}, 1)[0] + 1 - LINE
        hud0, hud1 = horiz_at(sym['HudX']), horiz_at(sym['HudX'] + 8)
        if 'PrepareScene' in sym:     # step08: coin and obstacle take turns on P1, never both
            cases = [(n, 0, max(p, p_inactive + coin_extra), None, None) for n, _, p, _, _ in cases]
        else:
            cases = [(n, 0, p + coin_extra, None, None) for n, _, p, _, _ in cases]
        compose = lambda u, p, a0, a1: compose_hud(p)
    ok = True
    ok &= window('VBLANK', sym.get('VBlankTime', VBLANK_TIMER), VBLANK_WRITE, [(n, compose(u, p, a0, a1)) for n, u, p, a0, a1 in cases])
    # step07 (D07-24): pose and obstacle preparation runs in a block of sky lines.
    if 'PrepareSky' in sym:
        def sky(active, typ, ox):
            best = 0
            for prot in range(0, 91):
                for pose in range(4):
                    ram = bytearray(128)
                    ram[v['Active']], ram[v['ObstacleType']] = active, typ
                    ram[v['ObstacleX']], ram[v['Protection']], ram[v['CurrentPose']] = ox, prot, pose
                    best = max(best, call(rom, sym['PrepareSky'], ram)[0])
            return best
        worst = max([sky(0, 0, 0)] + [sky(1, t, o) for t in (0, 1) for o in centre + right + left])
        ok &= window('Sky', sym['SkyTime'], sym['SkyWrite'],
                     [('PrepareSky worst case', sym['SkyWrite'] + 6 + worst + 4)],
                     expected_lines=sym['SkyLines'])
    if overscan_logic:
        if 'OverscanTime' not in sym:
            raise SystemExit('OverscanTime symbol missing')
        # After the kernel's last WSYNC: lda #2, sta VBLANK, lda #N, sta TIM64T (write on cycle 11),
        # jsr Update, then lda INTIM.
        # step07 (D07-22) declares where its shorter window starts: OverscanWrite and
        # OverscanLines. Older targets: write on cycle 11, 30 lines.
        write = sym.get('OverscanWrite', OVERSCAN_WRITE)
        read = write + 6 + upd_full + 4
        ok &= window('Overscan', sym['OverscanTime'], write, [('Update worst path (full Sweep)', read)],
                     expected_lines=sym.get('OverscanLines', 30))
    print("RESULT:", "PASS" if ok else "FAIL",
          "- every window exits its timer wait in the nominal line;",
          "project target is a 10% margin (D01-81)")


def window(name, timer, write, reads, expected_lines=None):
    """RIOT (as modelled by Stella and observed in this project): INTIM reads 0 from
    write + 1 + (N-1)*64 for one 64-cycle interval. The wait loop (lda INTIM / bne,
    7 cycles) then executes sta WSYNC, which must still fall in the line where INTIM
    reached 0, so the first read must complete by the end of that line minus 6 cycles."""
    zero = write + 1 + (timer - 1) * 64
    line = zero // LINE
    limit = (line + 1) * LINE - 6
    budget = limit - write
    ok = True
    print(f"{name}: TIM64T={timer} written on cycle {write}; INTIM reaches 0 on line {line} "
          f"(cycle {zero % LINE}); exit line {line} gives {line + 1} lines in this window"
          + (f" (expected {expected_lines})" if expected_lines else ""))
    if expected_lines and line + 1 != expected_lines:
        print(f"  timer does not end the window on its nominal line")
        ok = False
    worst = 0
    for case, read in reads:
        worst = max(worst, read)
        print(f"  {case}: first INTIM read at cycle {read}, limit {limit}, "
              f"margin {limit - read} ({100 * (limit - read) / budget:.1f}%)")
    margin = limit - worst
    print(f"  worst: {worst - write} of {budget} cycles after the write, margin {margin} "
          f"({100 * margin / budget:.1f}%) - {'10% target MET' if margin >= budget * 0.10 else '10% target NOT met'}")
    return ok and margin >= 0


def longest_to(rom, entry, stop):
    """Longest path from entry to address stop (exclusive), loop-free code only."""
    memo = {}
    def go(pc):
        if pc == stop:
            return 0
        if pc in memo:
            return memo[pc]
        m, mode, cyc, pen, n, opd = rom.decode(pc)
        cost = cyc + (1 if pen else 0)
        nxt = pc + n
        NEG = -10**9
        if m == 'RTS':
            res = NEG
        elif m == 'JMP':
            res = cost + go(opd)
        elif m in BRANCHES:
            target = (nxt + (opd - 256 if opd >= 128 else opd)) & 0xFFFF
            res = max(cost + 1 + (1 if (target & 0xFF00) != (nxt & 0xFF00) else 0) + go(target), cost + go(nxt))
        else:
            res = cost + go(nxt)
        memo[pc] = res
        return res
    return go(entry)


if __name__ == '__main__':
    main()
