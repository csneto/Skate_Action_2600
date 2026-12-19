        PROCESSOR 6502
VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
NUSIZ0  = $04
NUSIZ1  = $05
COLUP0  = $06
COLUP1  = $07
COLUPF  = $08
COLUBK  = $09
REFP0   = $0b
CTRLPF  = $0a
REFP1   = $0c
PF0     = $0d
PF1     = $0e
PF2     = $0f
RESP0   = $10
RESP1   = $11
RESBL   = $14
GRP0    = $1b
GRP1    = $1c
ENABL   = $1f
VDELP0  = $25
VDELP1  = $26
HMP0    = $20
HMP1    = $21
HMCLR   = $2b
HMBL    = $24
HMOVE   = $2a
INPT4   = $03C
SWCHA   = $0280
SWCHB   = $0282
INTIM   = $0284
TIM64T  = $0296
JumpDuration = 34
StartLives = 3               ; D01-35
MaxLives = 5                 ; D01-37
JumpPoints = $10             ; D01-33: +10 per valid jump (BCD)
LifeStep = $20               ; D01-37: one life every 2000 points (BCD hundreds)
HudX = 48                    ; 06.5: score P0 at 48, P1 at 56, three close copies each
ScoreColor = $0e
BarColor = $28               ; distance bar (D07-21)
BarLines = 4
BarHalf = $50                 ; BCD: 20 blocks of 50 units = 1000
SkyColor = $ac               ; 07: turquoise day sky, as in the original
CoinSeedStart = $5b          ; 06.6: own LFSR, fixed seed (D06-06/14)
CoinTriggerStart = 119
; Stage 07 tuning, all in one place (RNF18, D07-03/04/05)
        IFCONST FORCE_SLOW       ; test build: inherited start and right limit
StartX = 112
MaxX = 120
        ELSE
StartX = 16                  ; D07-17: start at 10% of the screen from the left
MaxX = 112                   ; right edge of the 8-px skater at 75% of the screen
        ENDIF
SlowEnd = 38                 ; PlayerX 0..37 slow, 38..75 medium, 76..112 fast
MediumEnd = 76
StartDistanceHi = $10        ; 1000 units (BCD, D01-38)
StartTime = $60              ; 60 s on day 1 (BCD, D01-40)
SecondFrames = 60
UnitSize = 12                ; accumulator units per distance unit (R01-10)
SkyKernelStart = 60          ; the skater cannot appear above line 62
PoseGap = 86                 ; rows 24..109 below a pose, 83 above it
; Scenery (D07-10..13, layout revised by D07-18 to follow the original screen)
SunX = 96                    ; between the two clouds
SunHm = $00                  ; SetHorizPos arithmetic for X=96: remainder -9
SunHeight = 10
SunFirstLine = 63
HorizonTop = 94              ; sun is clipped here; grass starts (D07-24)
CloudColor = $0e
GrassColor = $c8
GrassDark = $00              ; line 55: thin dark line that hides the HMOVE bar
LineColor = $0e              ; sidewalk edges and joints
WalkColor = $06
StreetColor = $0a             ; light gray asphalt (D07-25)
LaneColor = $1e              ; yellow dashes on the street
WalkEnd = 88                 ; joints on lines 66..88, edges on 64 and 89
BandLines = 6                ; height of each step of the slanted joint
RoadPeriod = 40              ; RoadPos wraps here (two 20-px periods)
DashTop = 128                ; middle of the street: dashes on game lines 128..130
DashEnd = 131
RoadLowLine = 170            ; lower sidewalk from game line 170 (screen line 212)
CloudFrames = 31             ; clouds move 4 px every 32 frames (mask)
; D07-22: the picture ends on screen line 199; Update runs on the 21 static
; sidewalk lines that remain (201..221 of 192 + 30).
OverscanTime = 25
OverscanLines = 21           ; read by scripts/audit-vblank.py
OverscanWrite = 35           ; latest cycle of the TIM64T write, same use
MessageColor = $1e
; D07-24: the picture starts 12 lines earlier. VBLANK is shorter, so the obstacle
; and pose preparation moved to a block of 31 plain sky lines (28..58).
VBlankTime = 29              ; was 43
SkyTime = 37
SkyLines = 31                ; read by scripts/audit-vblank.py
SkyWrite = 24                ; latest cycle of the TIM64T write, same use

        SEG.U Vars
        ORG $80
PlayerX ds 1
PlayerY ds 1
JoyState ds 1
PosePhase ds 1
CurrentPose ds 1             ; Normal=0, Impulso=1, Salto=2, Queda=3
MoveFlag ds 1
FireHeld ds 1
FireEdge ds 1
JumpAge ds 1                 ; JumpDuration = grounded
PlayerZ ds 1
OldX ds 1
OldY ds 1
OldZ ds 1
FallLeft ds 1                ; remaining frozen updates AFTER this one
Protection ds 1              ; includes this update
WorldGap ds 1                ; inactive world advances
Active ds 1
ObstacleX ds 1               ; 159..0, then $ff..$f8
ObstacleY ds 1
ObstacleType ds 1
Seed ds 1
PassState ds 1               ; 0 waiting, 1 frontal crossing, 2 invalid
Crossings ds 1
XStart ds 1
XFinish ds 1
XLower ds 1
XUpper ds 1
XLowerMid ds 1
XUpperMid ds 1
YStart ds 1
YFinish ds 1
YLimit ds 1
Threshold ds 1
MidZ ds 1
FirstHalf ds 1
SecondHalf ds 1
PosePtr ds 2
ColorPtr ds 2
ScreenX ds 1
P1Top ds 1
Rows ds 12
Line ds 1
NextP1 ds 1
P0Top ds 1
Lives ds 1                   ; 06.3: remaining lives (D06-12)
GameState ds 1               ; 0 playing, 1 GAME OVER, 2 arrived (07, D07-15)
ResetHeld ds 1               ; 06.3: RESET switch level of the previous update
Score ds 3                   ; 06.4: six BCD digits, Score = 100000s/10000s (D01-34)
NextLife ds 2                ; 06.4: next extra-life threshold /100, BCD; $FFFF = none left
Facing ds 1                  ; 06.5: skater REFP0 value (P0 is shared with the score)
CoinActive ds 1              ; 06.6: one coin at a time (D06-05)
CoinX ds 1                   ; left edge, 151 down to 1; gone at 0 (D06-07)
CoinY ds 1                   ; ground line in PlayerY units
CoinType ds 1                ; 0 common (40, gold), 1 special (100, cyan); both 8x8
CoinSeed ds 1                ; own LFSR: obstacle sequence unchanged (D06-06)
CoinTrigger ds 1             ; obstacle column that spawns the next coin
WorldStep ds 1               ; 07: world pixels moved in this update (1 or 2)
PixAcc ds 1                  ; 07: quarter-pixel remainder
UnitAcc ds 1                 ; 07: distance remainder (kept across speed changes)
SecFrames ds 1               ; 07: frames of the current second
Distance ds 2                ; 07: remaining units, 4 BCD digits
TimeLeft ds 1                ; 07: seconds, BCD; must follow Distance (BuildDigits)
RamEnd ds 0
; Per-frame HUD scratch (rebuilt in every VBLANK; not cleared by InitGame)
Digit ds 12                  ; six font pointers, most significant digit first
Temp ds 1
LoopCount ds 1
HmP1 ds 1                    ; HMP1 for the obstacle, written in HUD line 8
HmBL ds 1                    ; HMBL for the coin, written in HUD line 8
CoinPtr ds 2                 ; Ball enable rows, biased like PosePtr
SunTop ds 1                  ; 07: first line of the sun in this frame
RoadPos ds 1                 ; 07: world pixels scrolled, modulo RoadPeriod
CloudPF ds 9                 ; 07: PF0..PF2 of: empty row, narrow row, wide row
CloudTick ds 1               ; 07: frame counter of the cloud drift

        SEG Code
        ORG $f000
Reset:
        sei
        cld
        ldx #$ff
        txs
        lda #0
        ldx #0
ClearRAM:
        sta $80,x
        inx
        bpl ClearRAM
        ldx #$2c
ClearTIA:
        sta $00,x
        dex
        bpl ClearTIA
        lda #>Font
        ldx #10
FontHigh:
        sta Digit+1,x
        dex
        dex
        bpl FontHigh
        ldx #5
InitClouds:
        lda CloudInit,x
        sta CloudPF+3,x
        dex
        bpl InitClouds
        jsr InitGame            ; 06.3: same initial state as RESET and FIRE restart
        jsr Update              ; 06.2: logic for the first frame before its render
Frame:
        lda #2
        sta VBLANK              ; the lower sidewalk was shown until here (D07-21)
        sta VSYNC
        lda #0
        sta PF0
        sta PF1
        sta PF2
        lda #2
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
FrameMeasured:
        lda #2
        sta VBLANK
        lda #VBlankTime
        sta WSYNC
        sta TIM64T
        jsr Prepare
        lda #HudX               ; 06.5: VBLANK positions the score sprites;
        ldx #0                  ; the game sprites are positioned in HUD lines 13-14
        jsr SetHorizPos
        lda #HudX+8
        ldx #1
        jsr SetHorizPos
        sta WSYNC
VBlankTail:
        sta HMOVE
        lda #0
        sta COLUBK              ; HUD band is black
        sta REFP0
        sta GRP0                ; with VDEL both copies of GRP0/GRP1 must be clear
        sta GRP1
        sta GRP0
        lda #ScoreColor
        sta COLUP0
        sta COLUP1
        lda #3                  ; three copies, close: 48-pixel score
        sta NUSIZ0
        sta NUSIZ1
        lda #1
        sta VDELP0
        sta VDELP1
        lda #0
        sta ENABL
WaitVBlank:
        lda INTIM
        bne WaitVBlank
        sta WSYNC
        sta VBLANK                ; HUD line 0
; ---- HUD (06.5, D06-15; layout D07-21): lines 0-27, black band ----
; Lines 1-7: score (48-pixel kernel, VDEL); 11-14: distance bar (Playfield, 20
; blocks from pixel 48, shrinking as the house gets closer); 17-22: one skater
; head per life; 24-26: game sprites positioned with the same timing as
; SetHorizPos; 27: HMOVE. Digit low bytes are scratch after the score.
        ldy #6
        sty LoopCount
        jsr DigitLoop           ; returns at the start of line 8
        lda GameState           ; line 8
        cmp #2
        bne BarStart
        jsr Arrived             ; lines 8..22: message instead of bar and heads
        jmp HudSprites
BarStart:
        lda Distance            ; blocks = distance / 50, rounded up
        cmp #$10                ; BCD hundreds 00..10
        bne BarHundreds
        lda #10
BarHundreds:
        asl
        ldx Distance+1
        beq BarCounted
        clc
        adc #1
        cpx #BarHalf+1          ; BCD keeps the order
        bcc BarCounted
        clc
        adc #1
BarCounted:
        sta Temp
        sta WSYNC               ; end of line 8
        lda Temp                ; line 9: PF2 = blocks 0..7
        cmp #8
        bcc BarPF2
        lda #8
BarPF2:
        tax
        lda LowBits,x
        sta Digit
        lda Temp                ; right PF0 = blocks 8..11
        sec
        sbc #8
        bcs BarPF0
        lda #0
BarPF0:
        cmp #4
        bcc BarPF0Ready
        lda #4
BarPF0Ready:
        tax
        lda LowBits,x
        asl
        asl
        asl
        asl
        sta Digit+2
        sta WSYNC               ; end of line 9
        lda Temp                ; line 10: right PF1 = blocks 12..19
        sec
        sbc #12
        bcs BarPF1
        lda #0
BarPF1:
        tax
        lda HighBits,x
        sta Digit+4
        lda #BarColor
        sta COLUPF
        ldy #BarLines
BarLine:
        sta WSYNC               ; ends lines 10..13
        lda #0                  ; clear what the line above left for the right half
        sta PF0
        sta PF1                 ; 8
        lda Digit
        sta PF2                 ; 14: pixels 48-79
        nop
        nop
        nop
        nop
        nop
        nop                     ; 26
        lda Digit+2
        sta PF0                 ; 32: after the left copy, before pixel 80
        lda Digit+4
        nop
        sta PF1                 ; 40: after pixel 47, before pixel 96
        nop
        nop
        nop
        nop
        nop
        lda #0                  ; 52
        sta PF2                 ; 55: before the right copy (pixel 128)
        dey
        bne BarLine             ; 60
        sta WSYNC               ; end of line 14
        lda #0                  ; line 15: heads setup (P0 at 48, P1 at 56)
        sta PF0
        sta PF1
        sta PF2
        sta VDELP0
        sta VDELP1
        sta Temp                ; P0 heads mask
        sta LoopCount           ; P1 heads mask
        ldx Lives
        beq HeadsReady
        dec Temp
        cpx #2
        bcc HeadsReady
        dec LoopCount
HeadsReady:
        lda HeadCopies0,x       ; heads alternate P0/P1, 8 px apart
        sta NUSIZ0
        lda HeadCopies1,x
        sta NUSIZ1
        sta WSYNC               ; end of line 15
        ldy #5
HeadLine:                       ; prepares in one line, shows on lines 17..22
        lda HeadShape,y
        and LoopCount
        sta Digit+6
        ldx HeadColors,y
        lda HeadShape,y
        and Temp
        sta WSYNC
        sta GRP0                ; 3
        lda Digit+6
        sta GRP1                ; 9
        stx COLUP0
        stx COLUP1              ; 15, long before pixel 48
        dey
        bpl HeadLine
        sta WSYNC               ; end of line 22
HudSprites:
        lda #0                  ; line 23
        sta GRP0
        sta GRP1
        lda #SunHm              ; P1 draws the sun first (D07-12)
        sta HMP1
        lda HmBL
        sta HMBL
        sta WSYNC               ; end of line 23
        lda CoinX               ; line 24: coin (Ball), same cycles as SetHorizPos
        sec
HudDivideB:
        sbc #15
        bcs HudDivideB
        eor #7
        asl
        asl
        asl
        asl
        sta.w RESBL             ; at most cycle 73 (CoinX = 155)
        sta WSYNC               ; end of line 24
        IF >HudDivideB != >(HudDivideB+4)
          ERR
        ENDIF
        lda PlayerX             ; line 25: same cycles as SetHorizPos (bit $00)
        sec
HudDivide0:
        sbc #15
        bcs HudDivide0
        eor #7
        asl
        asl
        asl
        asl
        sta.w RESP0             ; 4 cycles, like sta RESP0,x
        sta HMP0
        sta WSYNC               ; end of line 25
        lda #SunX               ; line 26
        sec
HudDivide1:
        sbc #15
        bcs HudDivide1
        eor #7
        asl
        asl
        asl
        asl
        sta.w RESP1             ; at most cycle 73 (ScreenX = 152)
        sta WSYNC               ; end of line 26
        IF >HudDivide0 != >(HudDivide0+4)
          ERR                   ; divide loops must not cross a page (timing as SetHorizPos)
        ENDIF
        IF >HudDivide1 != >(HudDivide1+4)
          ERR
        ENDIF
        sta HMOVE               ; line 27 (black, so the HMOVE bar is invisible)
        lda #0
        sta VDELP0
        sta VDELP1
        sta NUSIZ0
        sta NUSIZ1
        lda Facing
        sta REFP0
        lda #CloudColor
        sta COLUPF
        ldx #0                  ; line 27: 0 day, 1 afternoon, 2 dusk, 3 twilight
        lda TimeLeft            ; BCD keeps the order: >45, >30, >15 s (D01-51/52)
        cmp #$46
        bcs SkyState
        inx
        cmp #$31
        bcs SkyState
        inx
        cmp #$16
        bcs SkyState
        inx
SkyState:
        sta WSYNC               ; end of line 27
; ---- Sky (07): lines 28-105. Time of day, clouds, sun, grass; the obstacle sprite
; is repositioned behind the grass. Per-frame scenery maths runs here, not in
; VBLANK or overscan.
        lda SkyColors,x         ; line 28, in the horizontal blank
        sta COLUBK
        lda SunColors,x
        sta COLUP1
        lda #SkyTime
        sta TIM64T
        jsr PrepareSky          ; lines 28..58 are plain sky
WaitSky:
        lda INTIM
        bne WaitSky
        sta WSYNC               ; end of line 58
        lda TimeLeft            ; line 59: seconds in binary / 4 = sun position 15..0
        and #$f0
        lsr
        sta Temp                ; tens*8
        lsr
        lsr
        clc
        adc Temp                ; tens*10
        sta Temp
        lda TimeLeft
        and #$0f
        clc
        adc Temp
        lsr
        lsr
        asl
        eor #$ff
        clc
        adc #94                 ; 93 - 2*position: 63 (high sun) .. 93
        sta SunTop
        sta WSYNC               ; end of line 59
        lda GameState           ; line 60; the road stops with the world
        bne RoadStill
        lda RoadPos
        clc
        adc WorldStep
        cmp #RoadPeriod
        bcc RoadKeep
        sbc #RoadPeriod
RoadKeep:
        sta RoadPos
RoadStill:
        lda RoadPos             ; one of 5 phases, 4 pixels apart
        lsr
        lsr
        cmp #5
        bcc RoadPhase
        sbc #5
RoadPhase:
        sta Temp                ; sidewalk joint phase of the first band
        sta WSYNC               ; end of line 60
        lda #0                  ; line 61: clouds drift left, 4 px at a time;
        sta LoopCount           ; one row per frame keeps this inside one line
        inc CloudTick
        lda CloudTick
        and #CloudFrames
        beq CloudNarrow
        cmp #1
        bne CloudStill
        ldx #6
        bne CloudMove
CloudNarrow:
        ldx #3
CloudMove:                      ; rotate the 20-block ring one block to the left
        lda CloudPF,x
        and #$10                ; block 0 (PF0 bit 4) goes to block 19
        cmp #$10
        ror CloudPF+2,x
        rol CloudPF+1,x
        ror CloudPF,x
CloudStill:
        sta WSYNC               ; end of line 61
        ldy #SunFirstLine
SunLine:                        ; prepares line Y, shows it after WSYNC
        tya
        sec
        sbc SunTop
        cmp #SunHeight
        bcs SunBlank
        tax
        lda SunShape,x
        bne SunShow             ; always (no empty row)
SunBlank:
        lda #0
SunShow:
        sta WSYNC
        sta GRP1                ; 3
        ldx LoopCount           ; cloud row of this line
        lda CloudPF,x
        sta PF0                 ; 13
        lda CloudPF+1,x
        sta PF1                 ; 20
        lda CloudPF+2,x
        sta PF2                 ; 27
        iny
        tya                     ; row of the next line, 4 lines each
        lsr
        lsr
        tax
        lda CloudSel-15,x
        sta LoopCount
        cpy #HorizonTop
        bne SunLine
        sta WSYNC               ; end of line 51
        lda #GrassColor         ; line 52: grass
        sta COLUBK
        lda #0
        sta GRP1
        nop                     ; keep ObsDivide inside one page
        nop
        nop
        sta WSYNC               ; end of line 52
        lda ScreenX             ; line 53: obstacle position, same cycles as SetHorizPos
        sec
ObsDivide:
        sbc #15
        bcs ObsDivide
        eor #7
        asl
        asl
        asl
        asl
        sta.w RESP1             ; at most cycle 73 (ScreenX = 152)
        sta WSYNC               ; end of line 53
        IF >ObsDivide != >(ObsDivide+4)
          ERR
        ENDIF
        sta HMCLR               ; line 54: only P1 may move
        lda HmP1
        sta HMP1
        ldx ObstacleType
        lda P1Colors,x
        sta COLUP1
        sta WSYNC               ; end of line 54
        sta HMOVE               ; line 55
        lda #GrassDark
        sta COLUBK
        sta WSYNC               ; end of line 55
        lda #GrassColor         ; line 56
        sta COLUBK
        sta WSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC               ; end of line 59
        ldy #SkyKernelStart
        jmp NextLine
        ALIGN 64
PrepareLine:
        tya
        sec
        sbc P1Top
        cmp #12
        bcc HasP1
        lda #0
        beq P1Ready
HasP1:
        tax
        lda Rows,x
P1Ready:
        sta NextP1
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        ldy NextP1
        sta WSYNC
        sta GRP0
        stx COLUP0
        sty GRP1
        ldy Line
        cpy #64
        bne NextLine
        lda #LineColor          ; line 64: upper edge of the sidewalk
        sta COLUBK
        jmp Sidewalk            ; 07: then the loop with obstacle and coin
NextLine:
        iny
        sty Line
        bne PrepareLine         ; always (sky lines 17..64)
        ALIGN 64
StreetLine:
        tya                     ; same as PrepareLine, plus the Ball (coin) per line
        sec
        sbc P1Top
        cmp #12
        bcc StreetHasP1
        lda #0
        beq StreetP1Ready
StreetHasP1:
        tax
        lda Rows,x
StreetP1Ready:
        sta NextP1
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        ldy NextP1
        sta WSYNC
        sta GRP0                ; 3
        stx COLUP0              ; 6
        sty GRP1                ; 9
        ldy Line                ; 12
        lda (CoinPtr),y         ; 18 at most
        sta ENABL               ; 21 at most, still in HBLANK (22.7)
StreetNext:
        iny
        sty Line
        cpy Temp                ; DashTop, DashEnd or RoadLowLine
        bne StreetLine          ; 73 of 76 cycles at most per line
        IF >StreetLine != >*
          ERR
        ENDIF
        cpy #DashTop
        beq DashOn
        cpy #DashEnd
        beq DashOff
        jmp LowerWalk
; Middle dashes (D07-19). There is no time to write the Playfield inside the
; street loop, so the line that turns it on (and the one that turns it off), plus
; the line after, update only the skater: obstacle and coin repeat the line above.
DashOn:
        lda (PosePtr),y
        ldx LoopCount
        sta WSYNC
        sta GRP0                ; 3
        lda #LaneColor
        sta COLUPF              ; 8 (the Ball shares it while the dashes show)
        lda DashPF0,x
        sta PF0                 ; 15
        lda DashPF1,x
        sta PF1                 ; 22
        lda DashPF2,x
        sta PF2                 ; 29
        lda #DashEnd
        sta Temp
        iny
        jsr SkaterLine
        jmp StreetNext
DashOff:
        lda (PosePtr),y
        sta WSYNC
        sta GRP0                ; 3
        lda #0
        sta PF0                 ; 8
        sta PF1
        sta PF2
        ldx CoinType
        lda CoinColors,x
        sta COLUPF
        lda #RoadLowLine
        sta Temp
        iny
        jsr SkaterLine
        jmp StreetNext
; ---- Lower sidewalk (D07-22): from game line 170 (screen line 200), 14 lines in
; the Stella window. Its picture is static, so Update runs while it is shown
; (picture on until VSYNC); that is also why its joints are vertical.
LowerWalk:
        sta WSYNC               ; end of game line 169
        lda #LineColor          ; edge
        sta COLUBK
        sta COLUPF
        lda #0
        sta ENABL
        sta GRP0
        sta GRP1
        ldx LoopCount           ; same joint phase as the upper sidewalk
        sta WSYNC
        lda #WalkColor
        sta COLUBK
        lda JointPF0,x
        sta PF0
        lda JointPF1,x
        sta PF1
        lda JointPF2,x
        sta PF2
        lda #OverscanTime
        sta TIM64T
        jsr Update              ; 06.2 (D06-02): game logic runs in the overscan
WaitOverscan:
        lda INTIM
        bne WaitOverscan
        sta WSYNC               ; ends overscan line 29 (30 lines in total)
        jmp Frame


; Lines 65..91 hold only the skater (obstacle >= 98, coin >= 92), which leaves
; time for the sidewalk: gray with slanted joints that scroll with the world.
Sidewalk:                       ; during line 64, Y = 64
        lda #LineColor
        sta COLUPF
        lda #BandLines
        sta LoopCount
        iny
        jsr SkaterLine          ; line 65
        lda #WalkColor
        sta COLUBK              ; before cycle 22
WalkLine:                       ; lines 66..WalkEnd
        iny
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        sta WSYNC
        sta GRP0                ; 3
        stx COLUP0              ; 6
        ldx Temp                ; 9
        lda JointPF0,x
        sta PF0                 ; 16 (17 at most), before 22
        lda JointPF1,x
        sta PF1                 ; 23 (24), before 28
        lda JointPF2,x
        sta PF2                 ; 30 (31), before 38
        dec LoopCount
        bne WalkSame
        lda #BandLines          ; next band: 4 pixels to the left ("/")
        sta LoopCount
        inc Temp
WalkSame:
        cpy #WalkEnd
        bne WalkLine
        iny                     ; line 89: lower edge
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        sta WSYNC
        sta GRP0                ; 3
        stx COLUP0              ; 6
        lda #LineColor
        sta COLUBK              ; 11
        lda #0
        sta PF0                 ; 16
        sta PF1                 ; 19
        sta PF2                 ; 22
        lda Temp                ; three bands later: back to the dash phase
        sec
        sbc #3
        sta LoopCount
        iny
        jsr SkaterLine          ; line 90: street
        lda #StreetColor
        sta COLUBK              ; before cycle 22
        ldx CoinType            ; coin colour by value from here down
        lda CoinColors,x
        sta COLUPF
        lda #DashTop
        sta Temp                ; end of the first street segment
        iny
        jsr SkaterLine          ; line 91: no time for anything else
        jmp StreetNext

SkaterLine:                     ; prepares line Y, shows it, returns early in it
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        sta WSYNC
        sta GRP0
        stx COLUP0
        rts

; Six-digit kernel shared by the score (lines 1-7) and the bottom indicators.
; Enter with LoopCount = 6; draws 7 lines and returns after the next WSYNC.
DigitLoop:
HudLoop:
        ldy LoopCount           ; 62 (cycles at the end of each instruction, loop body)
        lda (Digit),y           ; 67
        sta GRP0                ; 70
        sta WSYNC
        lda (Digit+2),y         ; 5
        sta GRP1                ; 8
        lda (Digit+4),y         ; 13
        sta GRP0                ; 16
        lda (Digit+10),y        ; 21
        sta Temp                ; 24
        lda (Digit+8),y         ; 29
        tax                     ; 31
        lda (Digit+6),y         ; 36
        ldy Temp                ; 39
        sta GRP1                ; 42 digit 2 (P0 copy 2)
        stx GRP0                ; 45 digit 3 (P1 copy 2)
        sty GRP1                ; 48 digit 4 (P0 copy 3)
        sta GRP0                ; 51 digit 5 (P1 copy 3)
        dec LoopCount           ; 56
        bpl HudLoop             ; 59
        IF >HudLoop != >*
          ERR                   ; the HUD loop branch must not cross a page
        ENDIF
        lda #0                  ; after the last copy
        sta GRP0
        sta GRP1
        sta GRP0
        sta WSYNC
        rts

; X = zero page address of 3 BCD bytes: six font pointers (font stride 8).
BuildDigits:
        lda $00,x
        and #$f0
        lsr
        ora #<Font
        sta Digit
        lda $00,x
        and #$0f
        asl
        asl
        asl
        ora #<Font
        sta Digit+2
        lda $01,x
        and #$f0
        lsr
        ora #<Font
        sta Digit+4
        lda $01,x
        and #$0f
        asl
        asl
        asl
        ora #<Font
        sta Digit+6
        lda $02,x
        and #$f0
        lsr
        ora #<Font
        sta Digit+8
        lda $02,x
        and #$0f
        asl
        asl
        asl
        ora #<Font
        sta Digit+10
        rts

PrepareSky:                     ; sky block (D07-24): pose, obstacle rows, HMP1
        jsr PrepareGame
        ; HMP1 of the obstacle: same arithmetic as SetHorizPos
        lda ScreenX
        sec
HmDivide:
        sbc #15
        bcs HmDivide
        eor #7
        asl
        asl
        asl
        asl
        sta HmP1
        rts
Prepare:                        ; VBLANK: score digits and coin
        ldx #Score              ; 06.5: score digit pointers (Font aligned to 128)
        jsr BuildDigits
        ; 06.6: coin. Bottom row at CoinY+23, like the skater's wheels.
        ldx CoinType
        lda CoinSizes,x
        sta CTRLPF              ; Ball 4 or 8 px (D06-04)
        lda CoinActive
        bne ShowCoin
        lda #<Blank
        sta CoinPtr
        lda #>Blank
        sta CoinPtr+1
        bne CoinHm
ShowCoin:
        lda CoinY
        clc
        adc CoinTopOffsets,x
        sta Temp                ; first coin line
        lda CoinRowsLow,x
        sec
        sbc Temp
        sta CoinPtr
        lda CoinRowsHigh,x
        sbc #0
        sta CoinPtr+1
CoinHm:
        lda CoinX
        sec
HmDivideB:
        sbc #15
        bcs HmDivideB
        eor #7
        asl
        asl
        asl
        asl
        sta HmBL
        rts

PrepareGame:
        ; Each 24-row table has blank neighbours throughout the visible range.
        ; Bias both pointers so a physical scanline indexes the pose directly.
        lda PlayerY
        sec
        sbc PlayerZ
        sta P0Top
        ldx CurrentPose
        lda PoseLow,x
        sec
        sbc P0Top
        sta PosePtr
        lda PosePages,x
        sbc #0
        sta PosePtr+1
        lda #<Colors
        sec
        sbc P0Top
        sta ColorPtr
        lda #>Colors
        sbc #0
        sta ColorPtr+1
        lda Protection
        beq ShowPlayer
        eor #$ff
        clc
        adc #91                  ; elapsed = 90 - Protection
        and #4
        beq ShowPlayer
        lda #<Blank
        sta PosePtr
        lda #>Blank
        sta PosePtr+1
ShowPlayer:
        lda #0
        sta ScreenX
        sta P1Top                ; inactive rows cleared below
        ldx #11
ClearRows:
        sta Rows,x
        dex
        bpl ClearRows
        lda Active
        bne PrepareObstacle
        rts
PrepareObstacle:
        ldx ObstacleType
        lda ObstacleY
        clc
        adc TopOffsets,x
        sta P1Top
        lda ObstacleX
        cmp #$f8
        bcs ClipLeft
        cmp #153
        bcs ClipRight
        sta ScreenX
        ldx #0
        beq CopyRows
ClipLeft:
        eor #$ff
        tax
        inx
        bne CopyRows
ClipRight:
        sec
        sbc #152
        tax
        lda #152
        sta ScreenX
CopyRows:
        lda ObstacleType
        bne RampRows
        lda #$7e                ; ring like the original "(    )"
        sta Rows
        lda #$c3
        sta Rows+1
        lda #$81
        sta Rows+2
        jmp ShiftRows
RampRows:
        ldy #11
CopyRamp:
        lda RampBitmap,y
        sta Rows,y
        dey
        bpl CopyRamp
        cpx #0
        beq RampReady
        lda ScreenX
        beq RampShiftLeft
RampShiftRight:
        ldy #11
RampRightRow:
        lda Rows,y
        lsr
        sta Rows,y
        dey
        bpl RampRightRow
        dex
        bne RampShiftRight
RampReady:
        rts
RampShiftLeft:
        ldy #11
RampLeftRow:
        lda Rows,y
        asl
        sta Rows,y
        dey
        bpl RampLeftRow
        dex
        bne RampShiftLeft
        rts
ShiftRows:
        cpx #0
        beq ExpandRows
        lda ScreenX
        beq ShiftLeft
ShiftRight:
        lsr Rows
        lsr Rows+1
        lsr Rows+2
        dex
        bne ShiftRight
        beq ExpandRows
ShiftLeft:
        asl Rows
        asl Rows+1
        asl Rows+2
        dex
        bne ShiftLeft
ExpandRows:
Hole:
        lda Rows+1
        sta Rows+10
        lda Rows
        sta Rows+11
        lda Rows+2
        ldx #7
HoleBody:
        sta Rows+2,x
        dex
        bpl HoleBody
GraphicsReady:
        rts
TopOffsets:
        .byte 22,10
P1Colors:
        .byte $46,$0e            ; red hole, white fence
RampBitmap:                     ; low white fence: two posts, two slanted rails (D07-20)
        .byte %11000000,%11000000,%11110000,%11111100,%11001111,%11000011
        .byte %11000011,%11110011,%11111111,%11001111,%11000011,%00000011
PoseLow:
        .byte <Normal,<Impulse,<Jump,<Fall
PosePages:
        .byte >Normal,>Impulse,>Jump,>Fall

; Power-on state shared by Reset, the RESET switch and the FIRE restart
; (D06-14). FIRE and RESET are treated as held, so the press that restarts
; neither jumps nor restarts again (TC12, TC13).
InitGame:
        lda #0
        ldx #RamEnd-PlayerX-1
ClearGame:
        sta PlayerX,x
        dex
        bpl ClearGame
        lda #StartX     ; D07-17
        sta PlayerX
        lda #96         ; PlayerY = 96
        sta PlayerY
        lda #JumpDuration
        sta JumpAge
        lda #$a7        ; seed para LFSR
        sta Seed
        lda #StartLives
        sta Lives
        lda #CoinSeedStart
        sta CoinSeed
        lda #CoinTriggerStart
        sta CoinTrigger
        lda #LifeStep            ; first extra life at 2000 points
        sta NextLife+1
        lda #StartDistanceHi
        sta Distance
        lda #StartTime
        sta TimeLeft
        lda #$80
        sta FireHeld
        lda #1
        sta ResetHeld
        rts

Update:
        ; RESET has the highest priority (D01-47): restart on its press edge.
        lda SWCHB
        and #1                   ; 0 = pressed
        bne ResetUp
        lda ResetHeld
        bne CheckState
        jsr InitGame
        jsr ReadFire             ; single InitGame per frame on every path
        jmp FreshStep
ResetUp:
        sta ResetHeld            ; A = 0
CheckState:
        jsr ReadFire
        lda GameState
        beq Playing
        lda FireEdge             ; run ended: world frozen until FIRE or RESET
        bne Restart
        rts
Restart:
        jsr InitGame             ; clears FireEdge; FIRE stays held
; First update of a new game: only what Playing can do from that state (no
; jump, obstacle or coin yet), so a restart frame stays cheap (D07-22).
FreshStep:
        lda SWCHA
        sta JoyState
        jsr MoveJoystick
        jsr Clocks
        lda WorldStep
        sta WorldGap
        jmp PoseStart
Playing:
        lda PlayerX
        sta OldX
        lda PlayerY
        sta OldY
        lda PlayerZ
        sta OldZ
        lda SWCHA
        sta JoyState
        lda FallLeft
        beq CheckProtection
        dec FallLeft
        bne World
        lda Lives
        bne Recover
        inc GameState            ; last life lost: GAME OVER after the fall
        rts
Recover:
        lda #90
        sta Protection
        bne Control
CheckProtection:
        lda Protection
        beq Control
        dec Protection
Control:
        jsr MoveJoystick
        ldx JumpAge
        cpx #JumpDuration
        bcc AdvanceJump
        lda FireEdge
        beq World
        ldx #0
        beq SetAge
AdvanceJump:
        inx
SetAge:
        stx JumpAge
        lda Heights,x
        sta PlayerZ
        lda #0
        sta PosePhase
World:
        jsr Clocks               ; sets WorldStep from the current X
        lda Active
        bne AdvanceObstacle
        lda WorldGap             ; 07: the gap is measured in world pixels
        clc
        adc WorldStep
        sta WorldGap
        cmp #32
        bcc SelectPose
        lda #0
        sta WorldGap
        sta PassState
        lda #1
        sta Active
        lda #159
        sta ObstacleX
        lda Seed
        lsr
        bcc NextSeed
        eor #$b8
NextSeed:
        sta Seed
        and #1
        sta ObstacleType
        lda Seed
        lsr
        and #3
        tax
        lda Lanes,x
        sta ObstacleY
        jmp SelectPose
AdvanceObstacle:
        lda ObstacleX
        sec
        sbc WorldStep
        sta ObstacleX
        jsr Sweep
        lda ObstacleX            ; gone when it is in 160..248 (left of -7)
        cmp #$f9
        bcs SelectPose
        cmp #160
        bcc SelectPose
        lda #0
        sta Active
        sta WorldGap
SelectPose:
        jsr UpdateCoin
        jsr CheckEnd
PoseStart:
        ldx #3
        lda FallLeft
        bne StorePose
        dex
        lda JumpAge
        cmp #JumpDuration
        bcc StorePose
        ldx #0
        lda PosePhase
        and #8
        beq GroundCadence
        inx
GroundCadence:
        lda MoveFlag
        beq StorePose
        inc PosePhase
        lda PosePhase
        and #15
        sta PosePhase
StorePose:
        stx CurrentPose
        rts

; Relative X never increases. Split at t=1/2. Strict inequalities on the
; open half-frame reject isolated edge/corner touches. Height is linear:
; the infimum on each occupied half is the smaller of its endpoint heights.
Sweep:
        lda ObstacleX
        cmp #128
        bcc NearScreen
        cmp #$f8
        bcc FarAway
NearScreen:
        sec
        sbc PlayerX
        clc
        adc #8
        cmp #17
        bcc InRange
FarAway:
        rts
InRange:
        sta XFinish              ; O-X+8
        ldx ObstacleType
        lda XLowerBounds,x
        sta XLower
        asl
        sta XLowerMid
        lda XUpperBounds,x
        sta XUpper
        asl
        sta XUpperMid
        lda ObstacleX
        sec
        sbc OldX
        clc
        adc #8
        clc
        adc WorldStep            ; previous O = current O + step (1 or 2)
        sta XStart
        clc
        adc XFinish              ; twice biased midpoint
        tax
        lda #0
        sta FirstHalf
        sta SecondHalf
        lda XStart
        cmp XLower
        bcc CheckSecond
        beq CheckSecond
        cpx XUpperMid
        bcs CheckSecond
        inc FirstHalf
CheckSecond:
        cpx XLowerMid
        bcc CheckHalves
        beq CheckHalves
        lda XFinish
        cmp XUpper
        bcs CheckHalves
        inc SecondHalf
CheckHalves:
        lda FirstHalf
        ora SecondHalf
        bne CheckVertical
        jmp SweepDone
CheckVertical:
        ldx ObstacleType
        lda YLimits,x
        sta YLimit
        lda OldY
        sec
        sbc ObstacleY
        clc
        adc YBiases,x
        sta YStart
        lda PlayerY
        sec
        sbc ObstacleY
        clc
        adc YBiases,x
        sta YFinish
        cmp YLimit
        bcc VerticalOverlap
        lda YStart
        cmp YLimit
        bcs Invalidate
VerticalOverlap:
        lda Protection
        bne Invalidate
        lda FallLeft
        bne Invalidate
        ldx ObstacleType
        beq CheckHoleHeight
        lda JumpAge
        cmp #JumpDuration
        bcs Impact
        jmp CheckPass
CheckHoleHeight:
        lda MinHeight,x
        sta Threshold
        asl
        sta MidZ                 ; twice required height
        lda PlayerZ
        clc
        adc OldZ
        cmp MidZ
        bcc Impact
        lda FirstHalf
        beq CheckEndHeight
        lda OldZ
        cmp Threshold
        bcc Impact
CheckEndHeight:
        lda SecondHalf
        beq CheckPass
        lda PlayerZ
        cmp Threshold
        bcc Impact
CheckPass:
        lda PassState
        cmp #2
        beq SweepDone
        cmp #1
        beq ContinuePass
        lda XStart
        cmp XUpper
        bcc Invalidate
        bne FrontEntered
        lda YStart
        cmp YLimit
        bcs Invalidate
FrontEntered:
        inc PassState
ContinuePass:
        lda YFinish
        cmp YLimit
        bcc CheckExit
        ; When X exits strictly before t=1 the late Y tangency is irrelevant.
        lda XFinish
        cmp XLower
        bcs Invalidate
CheckExit:
        lda XFinish
        cmp XLower
        bcc Passed
        bne SweepDone
Passed:
        inc Crossings
        lda #JumpPoints          ; valid jump: +10 once per obstacle (D06-10)
        ldy #0
        jsr AddScore
Invalidate:
        lda #2
        sta PassState
SweepDone:
        rts
Impact:
        dec Lives                ; exactly one life per impact (D06-12)
        lda #15
        sta FallLeft
        lda #JumpDuration
        sta JumpAge
        lda #0
        sta PlayerZ
        sta PosePhase
        lda #2
        sta PassState
        rts

Lanes:
        .byte 88,104,120,136
MinHeight:
        .byte 3,3
; X is biased by 8. Both obstacles use [O+1,O+7).
XLowerBounds:
        .byte 2,2
XUpperBounds:
        .byte 14,14
; Hole uses [Yo+22,Yo+34); ramp uses [Yo+10,Yo+22).
YBiases:
        .byte 1,13
YLimits:
        .byte 14,14
; 06.6: one coin at a time (D06-05). It spawns when the obstacle reaches
; CoinTrigger (56..119), so it enters at the right edge at least 36 px from
; any obstacle and moves with the world. Collected on the ground only, not
; while falling (also not on the impact frame: damage first, D06-08/09).
UpdateCoin:
        lda CoinActive
        bne MoveCoin
        lda Active
        beq CoinDone
        lda CoinTrigger          ; crossed in this update: O <= trigger < O+step
        sec
        sbc ObstacleX
        cmp WorldStep
        bcs CoinDone
        lda CoinSeed
        lsr
        bcc CoinSeedReady
        eor #$b8
CoinSeedReady:
        sta CoinSeed
        ldx #0
        cmp #52                  ; seeds 1..51 of 255: exactly 20% special
        bcs CoinKind
        inx
CoinKind:
        stx CoinType
        lda CoinSpawnX,x
        sta CoinX
        lda CoinSeed
        and #3
        tay
        lda CoinLanes,y
        sta CoinY
        lda CoinSeed
        lsr
        lsr
        and #$3f
        clc
        adc #56
        sta CoinTrigger
        inc CoinActive
        rts
MoveCoin:
        lda CoinX
        sec
        sbc WorldStep
        sta CoinX
        beq CoinGone
        bcc CoinLeft
        lda FallLeft
        bne CoinDone
        lda JumpAge              ; jumping over the coin does not collect it
        cmp #JumpDuration
        bne CoinDone
        lda PlayerY              ; PlayerY in [CoinY-8, CoinY+8)
        sec
        sbc CoinY
        clc
        adc #8
        cmp #16
        bcs CoinDone
        ldx CoinType             ; X overlap: [CoinX, CoinX+w) and [PlayerX, PlayerX+8)
        lda CoinX
        sec
        sbc PlayerX
        clc
        adc CoinWidthM1,x
        cmp CoinXSpan,x
        bcs CoinDone
        lda CoinPointsLow,x
        ldy CoinPointsHigh,x
        jsr AddScore
CoinGone:
        lda #0
        sta CoinActive
CoinDone:
        rts
CoinLeft:
        lda #0                   ; a 2-pixel step can pass zero
        sta CoinX
        beq CoinGone

; 07: world speed from the skater's X (D07-03/05), distance (D07-04) and
; time (D07-07). Both stop at zero. Runs in every playing update, falls and
; protection included (D07-08).
Clocks:
        ldx #0
        lda PlayerX
        cmp #SlowEnd
        bcc ZoneReady
        inx
        cmp #MediumEnd
        bcc ZoneReady
        inx
ZoneReady:
        lda PixAcc
        clc
        adc PixelRate,x
        tay
        and #3
        sta PixAcc
        tya
        lsr
        lsr
        sta WorldStep            ; 1 or 2, never 0
        lda UnitAcc
        clc
        adc UnitRate,x
        cmp #UnitSize
        bcc KeepUnit
        sbc #UnitSize
        sta UnitAcc
        lda Distance
        ora Distance+1
        beq ClockSecond
        sed
        sec
        lda Distance+1
        sbc #1
        sta Distance+1
        lda Distance
        sbc #0
        sta Distance
        cld
        jmp ClockSecond
KeepUnit:
        sta UnitAcc
ClockSecond:
        inc SecFrames
        lda SecFrames
        cmp #SecondFrames
        bcc ClockDone
        lda #0
        sta SecFrames
        lda TimeLeft
        beq ClockDone
        sed
        sec
        sbc #1
        sta TimeLeft
        cld
ClockDone:
        rts

; Priority (D01-47): a fatal fall plays out; then arrival; then time (D07-15).
CheckEnd:
        lda Lives
        beq EndDone
        lda Distance
        ora Distance+1
        bne CheckTime
        lda #2                   ; arrived: provisional until the house (Stage 08)
        bne EndRun
CheckTime:
        lda TimeLeft
        bne EndDone
        lda #1                   ; nightfall: GAME OVER (D01-43)
EndRun:
        sta GameState
        lda #0
        sta Protection           ; never freeze on a blinked-out frame
EndDone:
        rts

; Slow, medium, fast. Quarter pixels per frame: 1.0, 1.25, 1.5 (D07-05).
; Distance units/12 per frame: 15, 20 and 30 units per second (D01-39).
        IFCONST FORCE_SLOW       ; test build only: inherited 1 px per frame
PixelRate:
        .byte 4,4,4
UnitRate:
        .byte 3,3,3
        ELSE
PixelRate:
        .byte 4,5,6
UnitRate:
        .byte 3,4,6
        ENDIF

CoinSpawnX:
        .byte 151,151            ; enters whole at the right edge (D06-07)
CoinLanes:
        .byte 76,96,116,136
CoinWidthM1:
        .byte 7,7
CoinXSpan:
        .byte 15,15              ; 7 + width
CoinPointsLow:
        .byte $40,$00            ; BCD: 40 and 100 points (D01-25)
CoinPointsHigh:
        .byte $00,$01
; Owner decision 07/12/2026: both coins 8 px x 8 lines, value by colour
; (revises D01-68 size rule for now; round coins deferred to Stage 07, P06-01).
CoinSizes:
        .byte $30,$30            ; CTRLPF Ball width 8 px
CoinTopOffsets:
        .byte 16,16              ; 8 lines, bottom at CoinY+23
CoinRowsLow:
        .byte <CoinRows8,<CoinRows8
CoinRowsHigh:
        .byte >CoinRows8,>CoinRows8
CoinColors:
        .byte $1e,$ae            ; gold 40, cyan 100 (COLUPF, shared with the lives in the HUD)

ReadFire:
        lda INPT4
        and #$80
        eor #$80
        tax
        eor FireHeld
        and #$80
        stx FireHeld
        and FireHeld
        sta FireEdge
        rts

; Adds A (BCD tens/ones) and Y (BCD thousands/hundreds) to Score, saturating
; at 999999 (D06-11). Each threshold of 2000 points gives one life up to
; MaxLives; a threshold reached at the maximum is consumed (TC10). Awards are
; at most 100 points, so one call crosses at most one threshold. After 998000
; no threshold remains (R01-12).
AddScore:
        sed
        clc
        adc Score+2
        sta Score+2
        tya
        adc Score+1
        sta Score+1
        lda #0
        adc Score
        sta Score
        cld
        bcc CheckLife
        lda #$99
        sta Score
        sta Score+1
        sta Score+2
CheckLife:
        lda Score+1              ; Score/100 >= NextLife ? (binary compare of BCD)
        cmp NextLife+1
        lda Score
        sbc NextLife
        bcc ScoreDone
        lda Lives
        cmp #MaxLives
        bcs ConsumeLife
        inc Lives
ConsumeLife:
        sed
        clc
        lda NextLife+1
        adc #LifeStep
        sta NextLife+1
        lda NextLife
        adc #0
        sta NextLife
        cld
        bcc ScoreDone
        lda #$ff                 ; past 998000: no further thresholds
        sta NextLife
        sta NextLife+1
ScoreDone:
        rts

Heights:
        .byte 0,0,0,3,3,3,8,8,8,9,9,9,10,10,10
        .byte 10,10,10,10,10,10,10,9,9,9,8,8,8,3,3,3,1,1,1,0

MoveJoystick:
        LDA     #$00
        STA     MoveFlag

        ; Verifica se travado por impacto
        LDA     FallLeft
        BNE     MoveExit
        
        ; Horizontal: somente direita pressionada.
        LDA     JoyState
        AND     #%11000000
        CMP     #%01000000
        BNE     CheckLeftMove
        LDX     PlayerX
        CPX     #MaxX           ; limite direito (D07-17)
        BCS     CheckVerticalMove
        INX
        STX     PlayerX
        LDA     #$00
        STA     Facing
        INC     MoveFlag
        JMP     CheckVerticalMove
CheckLeftMove:
        ; Somente esquerda pressionada.
        LDA     JoyState
        AND     #%11000000
        CMP     #%10000000
        BNE     CheckVerticalMove
        LDX     PlayerX
        CPX     #$00
        BEQ     CheckVerticalMove
        DEX
        STX     PlayerX
        LDA     #$08
        STA     Facing
        INC     MoveFlag

CheckVerticalMove:
        ; Somente baixo pressionado.
        LDA     JoyState
        AND     #%00110000
        CMP     #%00010000
        BNE     CheckUpMove
        LDX     PlayerY
        CPX     #$90            ; limite Y=144
        BCS     CheckUpMove
        INX
        STX     PlayerY
        INC     MoveFlag
        JMP     UpdatePhaseMove
CheckUpMove:
        ; Somente cima pressionada.
        LDA     JoyState
        AND     #%00110000
        CMP     #%00100000
        BNE     UpdatePhaseMove
        LDX     PlayerY
        CPX     #$48            ; limite Y=72
        BCC     UpdatePhaseMove
        BEQ     UpdatePhaseMove
        DEX
        STX     PlayerY
        INC     MoveFlag

UpdatePhaseMove:
        LDA     MoveFlag
        BNE     AdvancePhaseMove
        LDA     #$00
        STA     PosePhase
        JMP     MoveExit
AdvancePhaseMove:
MoveExit:
        RTS


; Sky and sun colours for day, afternoon, dusk and twilight (D07-11).
SkyColors:
        .byte SkyColor,$98,$36,$64
SunColors:
        .byte $1e,$1c,$2a,$34
SunShape:
        .byte $18,$3c,$7e,$ff,$ff,$ff,$ff,$7e,$3c,$18
; Clouds: two (repeated Playfield), 4-line rows on lines 36..47, drifting.
CloudInit:                      ; PF0..PF2 of the narrow row, then of the wide row
        .byte $00,$01,$0f
        .byte $00,$03,$3f
CloudSel:                       ; CloudPF offset by line/4, from line 60: clouds 68..79
        .byte 0,0,3,6,6,0,0,0,0
; Street dashes: 8 px on, 12 off. Phase p+1 is 4 px to the left of phase p.
DashPF0:
        .byte $30,$10,$80,$c0,$60
DashPF1:
        .byte $63,$c6,$8c,$18,$31
DashPF2:
        .byte $18,$8c,$c6,$63,$31
; Sidewalk joints: 4 px every 20. Index = phase (0..4) + band (0..3).
JointPF0:
        .byte $10,$00,$80,$40,$20,$10,$00,$80
JointPF1:
        .byte $42,$84,$08,$10,$21,$42,$84,$08
JointPF2:
        .byte $08,$84,$42,$21,$10,$08,$84,$42
; Distance bar: low n bits and high n bits (n = 0..8).
LowBits:
        .byte $00,$01,$03,$07,$0f,$1f,$3f,$7f,$ff
HighBits:
        .byte $00,$80,$c0,$e0,$f0,$f8,$fc,$fe,$ff
; Skater head, bottom row first: neck, face, nose, face, brim, hat.
HeadShape:
        .byte $18,$3c,$3e,$3c,$7e,$3c
HeadColors:
        .byte $2e,$2e,$2e,$2e,$46,$46
HeadCopies0:                    ; NUSIZ by lives 0..5: P0 draws heads 1, 3, 5
        .byte 0,0,0,1,1,3
HeadCopies1:                    ; P1 draws heads 2, 4
        .byte 0,0,0,0,1,1
; Score font: 10 digits x 8 bytes, row 0 = bottom, row 7 unused (06.5).
        ALIGN 128
Font:
        .byte %00111000,%01000100,%01100100,%01010100,%01001100,%01000100,%00111000,%00000000   ; 0
        .byte %00111000,%00010000,%00010000,%00010000,%00010000,%00110000,%00010000,%00000000   ; 1
        .byte %01111100,%00100000,%00010000,%00001000,%00000100,%01000100,%00111000,%00000000   ; 2
        .byte %00111000,%01000100,%00000100,%00001000,%00010000,%00001000,%01111100,%00000000   ; 3
        .byte %00001000,%00001000,%01111100,%01001000,%00101000,%00011000,%00001000,%00000000   ; 4
        .byte %00111000,%01000100,%00000100,%00000100,%01111000,%01000000,%01111100,%00000000   ; 5
        .byte %00111000,%01000100,%01000100,%01111000,%01000000,%00100000,%00011000,%00000000   ; 6
        .byte %00100000,%00100000,%00100000,%00010000,%00001000,%00000100,%01111100,%00000000   ; 7
        .byte %00111000,%01000100,%01000100,%00111000,%01000100,%01000100,%00111000,%00000000   ; 8
        .byte %00110000,%00001000,%00000100,%00111100,%01000100,%01000100,%00111000,%00000000   ; 9
        IF >Font != >(Font+79)
          ERR
        ENDIF

        ds PoseGap,0
Normal:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011010,%11011010, %00011000,%00011000
        .byte %00111100,%00111100, %11000011,%11000011
        .byte %11111111,%11111111, %01000010,%01000010

; Impulso: mesma cabeca, tronco, bracos, shape e rodas; a silhueta muda
; somente na calca/perna, evitando animar o corpo.
        ds PoseGap,0
Impulse:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011100,%11011100, %00011000,%00011000
        .byte %00111100,%00111100, %11001100,%11001100
        .byte %11111111,%11111111, %01000010,%01000010

; 24 bytes compartilhados: 72 bytes de dados graficos ao todo.
        ds PoseGap,0
Colors:
        .byte $46,$46, $46,$46, $2E,$2E, $2E,$2E
        .byte $46,$46, $46,$46, $46,$46, $46,$46
        .byte $86,$86, $86,$86, $1E,$1E, $0E,$0E

        ds PoseGap,0
Jump:
        .byte 60,60,126,126,60,60,62,62,24,24,126,126,219,219,60,60,102,102,60,60,255,255,66,66
        ds PoseGap,0
Fall:
        .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,60,60,126,126,120,120,239,239,66,66
Blank:
        ds 172,0                ; read directly on lines 61..171
; 06.6: Ball rows. Coin lines are 92..159 and the street reads lines 65..171,
; so the block needs 87 zero bytes before it (Blank) and 72 after it.
CoinRows8:
        .byte 2,2,2,2,2,2,2,2
        ds 72,0
; "UFA CHEGUEI!" (D07-23) with the 48-pixel kernel: two 3x7 letters per sprite.
; Called on line 8 of the HUD; returns after the end of line 22.
Arrived:
        lda #>Message
        jsr MessagePage
        lda #<Message
        sta Digit
        lda #<Message+8
        sta Digit+2
        lda #<Message+16
        sta Digit+4
        lda #<Message+24
        sta Digit+6
        lda #<Message+32
        sta Digit+8
        lda #<Message+40
        sta Digit+10
        sta WSYNC               ; end of line 9
        lda #MessageColor       ; line 10
        sta COLUP0
        sta COLUP1
        ldy #6
        sty LoopCount
        jsr DigitLoop           ; text on lines 11..17, returns on line 18
        lda #>Font              ; the other HUD digits use the font page
        jsr MessagePage         ; spills into line 19
        ldy #4
MessageWait:
        sta WSYNC               ; ends lines 19..22
        dey
        bne MessageWait
        rts
MessagePage:                    ; high bytes of the six digit pointers
        ldx #10
MessagePageLoop:
        sta Digit+1,x
        dex
        dex
        bpl MessagePageLoop
        rts
Message:                        ; bottom row first, 8 bytes per sprite
        .byte %11101000,%10101000,%10101000,%10101100,%10101000,%10101000,%10101110,0   ; UF
        .byte %10100000,%10100000,%10100000,%11100000,%10100000,%10100000,%01000000,0   ; A 
        .byte %01101010,%10001010,%10001010,%10001110,%10001010,%10001010,%01101010,0   ; CH
        .byte %11100110,%10001010,%10001010,%11001010,%10001000,%10001000,%11100110,0   ; EG
        .byte %11101110,%10101000,%10101000,%10101100,%10101000,%10101000,%10101110,0   ; UE
        .byte %11100100,%01000000,%01000100,%01000100,%01000100,%01000100,%11100100,0   ; I!
        IF >Message != >(Message+47)
          ERR
        ENDIF
SetHorizPos:
        sta WSYNC
        bit $00
        sec
Divide:
        sbc #15
        bcs Divide
        eor #7
        asl
        asl
        asl
        asl
        sta RESP0,x
        sta HMP0,x
        rts                     ; end of SetHorizPos
        IF >Divide != >(Divide+4)
          ERR                   ; a crossing would move the score by 9 pixels
        ENDIF
RomEnd:
        ORG $fffa
        .word Reset,Reset,Reset
