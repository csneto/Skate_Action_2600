        PROCESSOR 6502
AUDC0   = $15
AUDC1   = $16
AUDF0   = $17
AUDF1   = $18
AUDV0   = $19
AUDV1   = $1a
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
; 09 sound (D09-05/07): Sound = effect*32 + frames left; a higher effect wins.
JumpSound = 1*32+12
CoinSound = 2*32+14             ; 40 points
SpecialSound = 3*32+20          ; 100 points
LifeSound = 4*32+31
CrashSound = 5*32+20            ; this one and above also mute the alert
OverSound = 6*32+31
SoundVolume = 8
AlertSeconds = $10              ; BCD: the alert starts with 10 s left (owner, 20/12/2026)
AlertFrames = 8                 ; one beep a second, last 10 seconds (D10-04)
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
BoxLeft = 2                  ; collision: X biased by 8, both use [O+1,O+7)
BoxRight = 14
BoxHeight = 14
HoleZ = 3                    ; height that clears a hole
CoinStartX = 151             ; enters whole at the right edge (D06-07)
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
        IFCONST SHORT_DAY        ; visual test build: 200 units per day
StartDistanceHi = $02
        ELSE
StartDistanceHi = $10        ; 1000 units (BCD, D01-38)
        ENDIF
SecondFrames = 60
UnitSize = 12                ; accumulator units per distance unit (R01-10)
SkyKernelStart = 60          ; the skater cannot appear above line 62
PoseGap = 86                 ; zero rows 24..109 after a pose
PoseLead = 83                ; zero rows -83..-1 before a pose
BlankGap = 97                ; with Fall's 14 empty rows: 111 zeros (Blank)
; Scenery (D07-10..13, layout revised by D07-18 to follow the original screen)
SunX = 127                   ; centre at 80% of the screen (D08-11)
SunHeight = 10
SunSteps = 27                ; D10-03: 2 lines per step, the sun sets only at time 0
SkyFirstLine = 29            ; first line of the sky kernel
CloudTop = 35                ; first cloud line; the sun starts here
HorizonTop = 94              ; grass starts (D07-24)
MountTop = 76                ; 08: mountains and house, lines 76..93 (D08-12/13)
MountBands = 6               ; 3 lines each
SunClip = 88                 ; mountain crest at the sun's column: it sets behind
MountColor = $c4             ; darker than the grass
HouseLeft = 4                ; house X = 4 + 1.25 * remaining units, at most 127
HouseRight = 127
HouseDoor = 12               ; skater and house centres meet (D08-14)
HouseSize = 7                ; NUSIZ0: quad width, 32 pixels
CloudColor = $0e
GrassColor = $c8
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
PassState ds 1               ; 0 waiting, 1 frontal crossing, 2 invalid
Crossings ds 1
XStart ds 1
XFinish ds 1
YStart ds 1
YFinish ds 1
FirstHalf ds 1
SecondHalf ds 1
PosePtr ds 2
ColorPtr ds 2
ScreenX ds 1
P1Top ds 1
Rows ds 12                   ; 0..9 P1 bitmap; 10: column X, 11: ENABL (D10-05)
Line ds 1
NextP1 ds 1
P0Top ds 1
GameState ds 1               ; 0 playing, 1 GAME OVER, 2 arrived, 3 title (09)
ResetHeld ds 1               ; 06.3: RESET switch level of the previous update
Facing ds 1                  ; 06.5: skater REFP0 value (P0 is shared with the score)
CoinActive ds 1              ; 06.6: one coin at a time (D06-05)
CoinX ds 1                   ; left edge, 151 down to 1; gone at 0 (D06-07)
CoinY ds 1                   ; ground line in PlayerY units
CoinType ds 1                ; 0 common (40, gold), 1 special (100, cyan); both 8x8
CoinTrigger ds 1             ; obstacle column that spawns the next coin
WorldStep ds 1               ; 07: world pixels moved in this update (1 or 2)
PixAcc ds 1                  ; 07: quarter-pixel remainder
UnitAcc ds 1                 ; 07: distance remainder (kept across speed changes)
SecFrames ds 1               ; 07: frames of the current second
Distance ds 2                ; 07: remaining units, 4 BCD digits
TimeLeft ds 1                ; 07: seconds, BCD
Tier ds 1                    ; 08: day length class 0..4 = min(Level, 4)
SunPos ds 1                  ; 08: SunSteps (high) .. 0, proportional to the time left
SunRem ds 1
RamEnd ds 0
; Kept from one day to the next (cleared only by a new game).
Day ds 1                     ; 08: BCD 1..99
Lives ds 1                   ; 06.3: remaining lives (D06-12)
Score ds 3                   ; 06.4: six BCD digits (D01-34)
NextLife ds 2                ; 06.4: next extra-life threshold /100, BCD; $FFFF = none left
Seed ds 1                    ; obstacle LFSR
CoinSeed ds 1                ; own LFSR: obstacle sequence unchanged (D06-06)
; Per-frame HUD scratch (rebuilt in every VBLANK; not cleared by InitGame)
Digit ds 12                  ; six font pointers, most significant digit first
Temp ds 1
LoopCount ds 1
HmP1 ds 1                    ; HMP1 for the obstacle, written in HUD line 8
P1Kind ds 1                  ; 07: what P1 shows: ObstacleType, or 2+CoinType
SunTop ds 1                  ; 07: first line of the sun in this frame
RoadPos ds 1                 ; 07: world pixels scrolled, modulo RoadPeriod
CloudPF ds 15                ; 08: PF0..PF2 of the five cloud rows, top first
CloudTick ds 1               ; 07: frame counter of the cloud drift
DoorX ds 1                   ; 08: skater X that ends the day ($ff: no house)
Sound ds 1                   ; 09: effect on channel 0

        SEG Code
        ORG $f000
; 09: the two aligned loops open the ROM (no padding before them).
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

PrepareLine:
        tya
        sec
        sbc P1Top
        cmp #10                 ; D10-05: rows 10 and 11 of Rows hold the barricade column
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
; 09: small tables fill the gap before the aligned street loop.
Lanes:
        .byte 88,104,120,136
; Hole uses [Yo+22,Yo+34); the barricade spans the whole street (D10-05).
CoinLanes:
        .byte 76,96,116,136
CoinPointsLow:
        .byte $40,$00            ; BCD: 40 and 100 points (D01-25)
CoinPointsHigh:
        .byte $00,$01
        ALIGN 64
StreetLine:
        tya                     ; same as PrepareLine, plus the coin or obstacle on P1
        sec
        sbc P1Top
        cmp #10                 ; D10-05: rows 10 and 11 of Rows hold the barricade column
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
        sta COLUPF              ; 8 (middle dashes)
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
        lda #0                  ; black again: the column is drawn with COLUPF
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
        sta GRP0
        sta GRP1
        sta ENABL               ; the column ends with the street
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


Reset:
        sei
        cld
        ldx #0
        txa
ClearAll:                       ; TIA and RAM; ends with SP=$ff
        dex
        txs
        pha
        bne ClearAll
        lda #4                  ; 09: the tone of the tune and of the time alert
        sta AUDC1
        lda #$30                ; D10-05: the ball is 8 pixels wide
        sta CTRLPF
        lda #>Font
        ldx #10
FontHigh:
        sta Digit+1,x
        dex
        dex
        bpl FontHigh
        ldx #14
InitClouds:
        lda CloudInit,x
        sta CloudPF,x
        dex
        bpl InitClouds
        jsr ToTitle             ; 09: title screen over the first scene (D09-01)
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
        beq BarStart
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
        lda XStart              ; line 23: P0 draws the house first (D08-12)
        ldx #0
        jsr SetHorizPos         ; WSYNC = end of line 23, strobes on line 24
        sta WSYNC               ; end of line 24 (XStart <= 127: no overrun)
        lda #SunX-3             ; P1 draws the sun first (D07-12); 3 px: same
        ldx #1                  ; place as in step08 (its code was 1 cycle shorter)
        jsr SetHorizPos         ; WSYNC = end of line 25, strobes on line 26
        sta WSYNC               ; end of line 26
        sta HMOVE               ; line 27 (black, so the HMOVE bar is invisible)
        lda #0
        sta VDELP0
        sta VDELP1
        sta NUSIZ1
        lda #HouseSize
        sta NUSIZ0
        lda #0
        sta REFP0
        lda #CloudColor
        sta COLUPF
        ldx #0                  ; line 27: 0 day, 1 afternoon, 2 dusk, 3 twilight
        ldy Tier                ; 08: thresholds follow the day length (D01-52)
        lda TimeLeft            ; BCD keeps the order: >75, >50, >25 % of the day
        cmp SkyAfternoon,y
        bcs SkyState
        inx
        cmp SkyDusk,y
        bcs SkyState
        inx
        cmp SkyTwilight,y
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
        lda RoadPos             ; one of 5 phases, 4 pixels apart
        lsr
        lsr
        cmp #5
        bcc RoadPhase
        sbc #5
RoadPhase:
        sta Temp                ; sidewalk joint phase of the first band
        ldy #SkyFirstLine
; 08 (D08-10): lines 29..93 are one continuous kernel, so the sun (P1) can come
; down from the height of the clouds to the horizon.
AboveClouds:
        jsr SunStep
        cpy #CloudTop
        bne AboveClouds
        lda #0
        sta LoopCount           ; cloud row*3
CloudRow:                       ; lines 35..49, 3 lines per row
        jsr SunByte
        ldx LoopCount
        sta WSYNC
        sta GRP1                ; 3
        lda CloudPF,x
        sta PF0                 ; 10, before cycle 22
        lda CloudPF+1,x
        sta PF1                 ; 17, before 28
        lda CloudPF+2,x
        sta PF2                 ; 24, before 38
        iny
        jsr SunStep
        jsr SunStep
        lda LoopCount
        clc
        adc #3
        sta LoopCount
        cmp #15
        bne CloudRow
        jsr SunByte             ; line 50: plain sky again
        sta WSYNC
        sta GRP1
        lda #0
        sta PF0
        sta PF1
        sta PF2
        lda #MountColor
        sta COLUPF
        lda #1                  ; GRP0 waits for the GRP1 write of the next line
        sta VDELP0
        iny
SunLine:
        jsr SunStep
        cpy #MountTop
        bne SunLine
        lda HouseGfx            ; first house row
        and XFinish
        sta GRP0
        lda #0
        sta LoopCount           ; mountain band
MountRow:                       ; lines 76..93: mountains (PF), house (P0), sun (P1)
        jsr SunByte
        ldx LoopCount
        sta WSYNC
        sta GRP1                ; 3, also shows the house row
        lda HouseColors,x
        sta COLUP0              ; 10
        lda MountPF0,x
        sta PF0                 ; 17, before cycle 22
        lda MountPF1,x
        sta PF1                 ; 24, before 28
        lda MountPF2,x
        sta PF2                 ; 31, before 38
        iny
        jsr SunByte
        sta WSYNC
        sta GRP1
        iny
        jsr SunByte
        sta WSYNC
        sta GRP1                ; 3
        iny
        ldx LoopCount
        inx
        stx LoopCount
        lda HouseGfx,x
        and XFinish
        sta GRP0                ; delayed: seen from the next band on
        cpx #MountBands
        bne MountRow
        sta WSYNC               ; end of line 93
        lda #GrassColor         ; line 94: grass
        sta COLUBK
        lda #0
        sta PF0
        sta PF1
        sta PF2                 ; 16
        sta GRP1
        sta VDELP0
        sta GRP0
        sta NUSIZ0
        lda #LineColor
        sta COLUPF
        sta HMCLR               ; only P0 and P1 may move now
        lda HmP1
        sta HMP1
        lda Facing
        sta REFP0
        ldx P1Kind
        lda P1Colors,x
        sta COLUP1
        sta WSYNC               ; end of line 94
        lda ScreenX             ; line 95: obstacle position, X+8 (late HMOVE)
        sec
        adc #8
ObsDivide:
        sbc #15
        bcs ObsDivide
        cmp ($80,x)             ; 8 cycles in 3 bytes (reads only): RESP1 as
        nop                     ; late as SetHorizPos minus 2
        sta.w RESP1             ; at most cycle 73 (ScreenX = 152)
        sta WSYNC               ; end of line 95
        lda PlayerX             ; line 96: P0 back to the skater, same timing
        sec
        adc #5                  ; 09: X+5, and RESP0 one cycle later than before
SkaterDivide:
        sbc #15
        bcs SkaterDivide
        eor #7
        asl
        asl
        asl
        asl
        sta RESP0
        sta HMP0
        sta WSYNC               ; end of line 96
        IF >ObsDivide != >(ObsDivide+4)
          ERR
        ENDIF
        IF >SkaterDivide != >(SkaterDivide+4)
          ERR
        ENDIF
        lda Rows+10             ; line 97 (D10-05): the barricade column, on the ball,
        sec                     ; same arithmetic as the obstacle above; +1 because the
        adc #9                  ; ball sits one pixel left of a player for the same strobe
BallDivide:
        sbc #15
        bcs BallDivide
        cmp ($80,x)
        nop
        sta.w RESBL
        sta WSYNC               ; end of line 97
        eor #7                  ; line 98: fine position of the ball
        asl
        asl
        asl
        asl
        sta HMBL
        nop
        ldx #11                 ; HMOVE on cycle 74, so no black comb
LateHmove:                      ; appears and the grass lines stay grass
        dex
        bne LateHmove           ; 54 cycles
        sta HMOVE               ; write on cycle 74
        sta WSYNC               ; end of line 98
        IF >BallDivide != >(BallDivide+4)
          ERR
        ENDIF
        IF >LateHmove != >*
          ERR
        ENDIF
; 09: sound, one channel per line (99 and 100); each half is under 70 cycles.
        lda Sound
        and #$1f                ; frames left
        bne SoundOn
        sta Sound               ; finished: any effect may start again
        beq SoundVol            ; always, A = 0
SoundOn:
        dec Sound
        lda Sound
        lsr
        lsr
        lsr
        lsr
        lsr
        tax                     ; effect 1..7
        lda Sound
        and SoundMask-1,x
        eor SoundPitch-1,x      ; pitch follows the frames left
        sta AUDF0
        lda SoundTone-1,x
        sta AUDC0
        lda #SoundVolume
SoundVol:
        sta AUDV0
        sta WSYNC               ; end of line 99
        ldx #0                  ; channel 1: the two tunes and the time alert
        lda GameState
        beq InPlay
        lsr
        bcs AlertVol            ; 1: GAME OVER and 3: title are silent
        lda SecFrames           ; arrived: fast tune in the 1 s FIRE lock
        lsr
        lsr                     ; 0..15, the last entry is silence
        bpl Note                ; always
InPlay:
        lda TimeLeft
        cmp #$60                ; only the first second of day 1 has 60 s
        bne AlertTime
        lda SecFrames
        lsr
        lsr
        lsr                     ; 8 notes, 8 frames each
        ora #16                 ; StartTune follows Tune
Note:
        tay                     ; X stays 0: the silent entry mutes
        lda Tune,y
        beq AlertVol
        bne PlayTone            ; always
AlertTime:
        cmp #AlertSeconds+1     ; BCD 1..10: a beep as each of them starts
        bcs AlertVol
        lda SecFrames
        cmp #AlertFrames
        bcs AlertVol
        lda Sound
        cmp #CrashSound-20      ; crash and GAME OVER silence the alert
        bcs AlertVol
        lda #4
PlayTone:
        sta AUDF1
        ldx #SoundVolume
AlertVol:
        stx AUDV1
        sta WSYNC               ; end of line 101 (the extra idle line went to the ball)
        ldy #SkyKernelStart
        jmp NextLine
; 08: per day length (Tier 0..4): clock, seconds and sky thresholds.
DayTime:
        .byte $60,$55,$50,$45,$40
DaySeconds:
        .byte 60,55,50,45,40
SkyAfternoon:
        .byte $46,$42,$38,$34,$31
SkyDusk:
        .byte $31,$28,$26,$23,$21
SkyTwilight:
        .byte $16,$14,$13,$12,$11
Colors:                         ; only colours: needs no zero rows around it
        .byte $46,$46, $46,$46, $2E,$2E, $2E,$2E
        .byte $46,$46, $46,$46, $46,$46, $46,$46
        .byte $86,$86, $86,$86, $1E,$1E, $0E,$0E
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
        lda Rows+11             ; D10-05: the barricade column on (2) or off (0)
        sta ENABL
        lda #0                  ; D10-06: the column is black, a ditch across the street
        sta COLUPF              ; (PF is off in the street, only the ball uses it)
        iny
        jsr SkaterLine          ; line 90: street
        lda #StreetColor
        sta COLUBK              ; before cycle 22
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

; VBLANK: score digit pointers. BuildDigits: X = zero page address of 3 BCD
; bytes, six font pointers (font stride 8).
Prepare:
        jsr PrepareScene
        ldx #Score
BuildDigits:
        ldy #0
DigitByte:
        lda $00,x
        and #$f0
        lsr
        ora #<Font
        sta Digit,y
        lda $00,x
        and #$0f
        asl
        asl
        asl
        ora #<Font
        sta Digit+2,y
        inx
        iny
        iny
        iny
        iny
        cpy #12
        bne DigitByte
        rts

PrepareScene:                   ; VBLANK: pose, P1 rows, HMP1 and scenery state
        jsr PrepareGame
        ; HMP1 of the obstacle: same arithmetic as SetHorizPos
        lda ScreenX
        sec
        adc #8                  ; 09: A = X+9, carry clear: divides X+8 (late HMOVE)
HmDivide:
        sbc #15
        bcs HmDivide
        eor #7
        asl
        asl
        asl
        asl
        sta HmP1
        ; 08: the house (D01-55/56): P0 quad, from the right edge to HouseLeft.
        ; XStart/XFinish are collision scratch, free until Update.
        ldx #$ff
        stx DoorX               ; no house, no door
        inx                     ; X = 0: hidden
        lda #HouseLeft
        sta XStart
        jsr NearHouse
        bcc HouseReady
        dex                     ; X = $ff: shown
        lda #100
        ldy Distance
        bne HouseUnits
        lda Distance+1          ; BCD 00..99 to binary: subtract 6 per ten
        lsr
        lsr
        lsr
        lsr
        sta XStart
        asl
        adc XStart              ; carry clear: tens*3
        asl
        sta XStart
        lda Distance+1
        sec
        sbc XStart
HouseUnits:
        sta XStart
        lsr
        lsr
        clc
        adc XStart
        adc #HouseLeft          ; at most 129, carry clear
        cmp #HouseRight
        bcc HouseInside
        lda #HouseRight
HouseInside:
        sta XStart
        clc
        adc #HouseDoor
        sta DoorX
HouseReady:
        stx XFinish
        lda SunPos              ; 27 (top of the clouds) .. 0 (set)
        asl
        eor #$ff
        clc
        adc #90                 ; 89 - 2*position: 35 .. 89 (hidden from 88)
        sta SunTop
        lda GameState           ; the road stops with the world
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
        inc CloudTick           ; clouds drift left, 4 px at a time, all rows
        lda CloudTick           ; in the same frame (one row per frame made them
        and #CloudFrames        ; wobble for five frames)
        bne CloudStill
        lda Active              ; not while the obstacle is clipped at an edge,
        beq CloudNow            ; the longest VBLANK: try again next frame
        lda ObstacleX
        cmp #153
        bcc CloudNow
        dec CloudTick
        bcs CloudStill          ; always
CloudNow:
        ldx #12                 ; five rows of three bytes
CloudMove:                      ; rotate the 20-block ring one block to the left
        lda CloudPF,x
        and #$10                ; block 0 (PF0 bit 4) goes to block 19
        cmp #$10
        ror CloudPF+2,x
        rol CloudPF+1,x
        ror CloudPF,x
        dex
        dex
        dex
        bpl CloudMove
CloudStill:
        rts
NearHouse:                      ; carry set when 100 units or less remain
        lda Distance
        beq NearYes
        cmp #1
        bne NearNo
        lda Distance+1
        bne NearNo
NearYes:
        sec
        rts
NearNo:
        clc
        rts
MountPF0:                       ; top band first; two copies of one range
        .byte $00,$00,$80,$c0,$e0,$f0
MountPF1:
        .byte $40,$e0,$f0,$f8,$ff,$ff
MountPF2:
        .byte $00,$10,$3c,$7e,$ff,$ff
HouseGfx:                       ; roof, eaves, walls, windows, door (+ a blank row)
        .byte %00011000,%01111110,%11111111,%01111110,%01011010,%01100110,0
HouseColors:
        .byte $44,$46,$42,$1c,$1c,$1c
SunStep:                        ; shows line Y of the sun, returns early in it
        jsr SunByte
        sta WSYNC
        sta GRP1                ; 3
        iny
        rts
SunByte:                        ; sun row of line Y (clobbers X)
        cpy #SunClip
        bcs SunBlank
        tya
        sec
        sbc SunTop
        cmp #SunHeight
        bcs SunBlank
        tax
        lda SunShape,x
        rts
SunBlank:
        lda #0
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
        ldx ObstacleType
        stx P1Kind
        ; D07-26: the coin is a "$" on P1. With a hole on screen they take turns,
        ; one frame each (30 Hz flicker). D10-05: the barricade is a column on the
        ; ball (the whole street), so the coin always has P1 to itself then.
        lda Active
        beq CoinOnly
        lda ObstacleX            ; D10-05: no partial clipping at the edges: the
        cmp #$f8                 ; hole and the column stay whole at X 0 or 152
        bcs EdgeLeft
        cmp #153
        bcc EdgeSet
        lda #152
        bne EdgeSet              ; always
EdgeLeft:
        lda #0
EdgeSet:
        sta ScreenX
        txa
        beq HoleOnP1
        lda ScreenX              ; barricade: the column's X and ENABL
        sta Rows+10
        lda #2
        sta Rows+11
        lda #127                 ; D10-07: P1, black, covers the yellow dash lines of
        sta P1Top                ; the ditch (127..132) unless the coin has P1
        lda #$ff
        sta Rows
        sta Rows+1
        sta Rows+2
        sta Rows+3
CoinOnly:
        lda CoinActive
        bne ShowCoin
        rts
HoleOnP1:
        lda CoinActive
        beq PrepareObstacle
        lda CloudTick           ; counts every frame
        lsr
        bcc PrepareObstacle
ShowCoin:
        lda CoinType
        clc
        adc #2
        sta P1Kind
        lda CoinY
        clc
        adc #16                  ; 8 rows, bottom at CoinY+23 like the wheels
        sta P1Top
        lda CoinX                ; 1..151: never clipped
        sta ScreenX
        ldy #19                  ; CoinShape ends 19 bytes after HoleBitmap
        ldx #7
        jsr CopyBitmap
        rts
PrepareObstacle:                ; the hole only
        lda ObstacleY
        clc
        adc #22
        sta P1Top
        ldy #9                  ; HoleBitmap rows 0..9 (the last two are empty)
        ldx #9
CopyBitmap:                     ; X = last row, Y = its offset from HoleBitmap
        lda HoleBitmap,y
        sta Rows,x
        dey
        dex
        bpl CopyBitmap
        rts
P1Colors:
        .byte $00,$00            ; black hole, black ditch stripe
        .byte $1e,$ae            ; gold 40, cyan 100 coin
HoleBitmap:                     ; flat filled ellipse, 8 lines inside the 12-line box (D08-09)
        .byte %00000000,%00000000,%00111100,%01111110,%11111111,%11111111
        .byte %11111111,%11111111,%01111110,%00111100,%00000000,%00000000
CoinShape:                      ; "$", top row first (D07-26)
        .byte %00011000,%01111110,%11011000,%01111100
        .byte %00011110,%00011011,%01111110,%00011000
PoseLow:
        .byte <Normal,<Impulse,<Jump,<Fall
PosePages:
        .byte >Normal,>Impulse,>Jump,>Fall

; New game: shared by Reset, the RESET switch and the FIRE restart after GAME
; OVER (D06-14). Falls into InitDay.
InitGame:
        ldx #8
NewGameLoop:
        lda NewGameValues,x
        sta Day,x
        dex
        bpl NewGameLoop
; Start of a day. Score, lives, day and both LFSRs stay. FIRE and RESET are
; treated as held, so the press that starts neither jumps nor restarts again
; (TC12, TC13).
InitDay:
        lda #0
        ldx #RamEnd-PlayerX-1
ClearGame:
        sta PlayerX,x
        dex
        bpl ClearGame
        sta Sound
        lda #StartX     ; D07-17
        sta PlayerX
        lda #96         ; PlayerY = 96
        sta PlayerY
        lda #JumpDuration
        sta JumpAge
        lda #CoinTriggerStart
        sta CoinTrigger
        lda #StartDistanceHi
        sta Distance
        lda #$80
        sta FireHeld
        lda #1
        sta ResetHeld
        ldx Day                  ; BCD 1..99: from day 5 on the tier is 4
        dex
        cpx #4
        bcc TierReady
        ldx #4
TierReady:
        stx Tier
        lda #$ff
        sta DoorX
        lda DayTime,x            ; max(40, 60 - 5*(day-1)) s (D01-41)
        sta TimeLeft
        lda #SunSteps
        sta SunPos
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
        lda #0                   ; 09: was 1 here, so RESET never restarted
        sta ResetHeld
CheckState:
        jsr ReadFire
        lda GameState
        beq Playing
        cmp #2                   ; arrived: FIRE counts only after 1 s (D08-04)
        bne Ended
        lda SecFrames
        cmp #SecondFrames
        bcs Ended
        inc SecFrames
        rts
Ended:
        lda FireEdge             ; world frozen until FIRE or RESET
        bne Restart
        rts
Restart:
        lda GameState
        cmp #2
        beq NextDay
        cmp #1
        bne NewGame
ToTitle:                         ; after GAME OVER and at power on
        jsr InitGame             ; FIRE stays "held": only a new press starts
        lda #3
        sta GameState
        rts
NewGame:                         ; from the title
        jsr InitGame             ; clears FireEdge; FIRE stays held
        jmp FreshStep
NextDay:
        jsr InitDay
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
        lda #1                   ; last life lost: GAME OVER after the fall
        jmp EndRun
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
        lda #JumpSound
        jsr PlaySound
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
        lda Tier                ; D10-01: days 1 and 2 keep 32 px, then 8 px less
        sec                     ; per day class: 32, 32, 24, 16, 8 (day 5 on)
        sbc #1
        bcs GapTier
        lda #0
GapTier:
        asl
        asl
        asl
        clc
        adc WorldGap
        cmp #32
        bcc SelectPose
        jsr NearHouse
        bcs SelectPose          ; 08: no new obstacle near the house (D01-57)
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
        cmp #BoxLeft
        bcc CheckSecond
        beq CheckSecond
        cpx #BoxRight*2
        bcs CheckSecond
        inc FirstHalf
CheckSecond:
        cpx #BoxLeft*2
        bcc CheckHalves
        beq CheckHalves
        lda XFinish
        cmp #BoxRight
        bcs CheckHalves
        inc SecondHalf
CheckHalves:
        lda FirstHalf
        ora SecondHalf
        bne CheckVertical
        rts
CheckVertical:
        lda ObstacleType
        bne VerticalOverlap     ; D10-05: the barricade column ignores the lane
        lda OldY
        sec
        sbc ObstacleY
        clc
        adc #1
        sta YStart
        lda PlayerY
        sec
        sbc ObstacleY
        clc
        adc #1
        sta YFinish
        cmp #BoxHeight
        bcc VerticalOverlap
        lda YStart
        cmp #BoxHeight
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
        bcc CheckPass
CheckHoleHeight:
        lda PlayerZ
        clc
        adc OldZ
        cmp #HoleZ*2
        bcc Impact
        lda FirstHalf
        beq CheckEndHeight
        lda OldZ
        cmp #HoleZ
        bcc Impact
CheckEndHeight:
        lda SecondHalf
        beq CheckPass
        lda PlayerZ
        cmp #HoleZ
        bcc Impact
CheckPass:
        lda PassState
        cmp #2
        beq SweepDone
        cmp #1
        beq ContinuePass
        lda XStart
        cmp #BoxRight
        bcc Invalidate
        bne FrontEntered
        lda YStart
        cmp #BoxHeight
        bcs Invalidate
FrontEntered:
        inc PassState
ContinuePass:
        lda YFinish
        cmp #BoxHeight
        bcc CheckExit
        ; When X exits strictly before t=1 the late Y tangency is irrelevant.
        lda XFinish
        cmp #BoxLeft
        bcs Invalidate
CheckExit:
        lda XFinish
        cmp #BoxLeft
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
        lda #CrashSound          ; only GAME OVER outranks it, and the world is
        sta Sound                ; frozen then
        rts

; 06.6: one coin at a time (D06-05). It spawns when the obstacle reaches
; CoinTrigger (56..119), so it enters at the right edge at least 36 px from
; any obstacle and moves with the world. Collected on the ground only, not
; while falling (also not on the impact frame: damage first, D06-08/09).
UpdateCoin:
        lda CoinActive
        bne MoveCoin
        lda Active
        beq CoinDone
        jsr NearHouse
        bcs CoinDone            ; and no new coin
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
        lda #CoinStartX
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
        adc #7
        cmp #15                  ; 7 + coin width
        bcs CoinDone
        lda CoinSounds,x
        jsr PlaySound            ; keeps X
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
        lda SunRem               ; SunPos = seconds left * SunSteps / day length
        sec
        sbc #SunSteps
        bcs SunKeep
        ldx Tier
        adc DaySeconds,x         ; carry clear
        dec SunPos
SunKeep:
        sta SunRem
ClockDone:
        rts

; Priority (D01-47): a fatal fall plays out; then arrival; then time (D07-15).
CheckEnd:
        lda Lives
        beq EndDone
        lda PlayerX              ; 08: at the middle of the house (D08-14)...
        cmp DoorX                ; column computed with the picture, this frame
        bcs AtHome
        lda Distance             ; ...or at distance zero (D01-58)
        ora Distance+1
        bne CheckTime
AtHome:
        lda #0
        sta SecFrames            ; lock FIRE for 1 s
        sed
        lda Day
        clc
        adc #1
        cld
        bcs DayKept              ; stays at 99
        sta Day
DayKept:
        lda TimeLeft             ; 200 + 10 per second left (BCD)
        lsr
        lsr
        lsr
        lsr
        clc
        adc #2
        tay
        lda TimeLeft
        asl
        asl
        asl
        asl
        jsr AddScore
        lda #2
        bne EndRun
CheckTime:
        lda TimeLeft
        bne EndDone
        lda #1                   ; nightfall: GAME OVER (D01-43)
EndRun:
        sta GameState
        lsr                      ; 1: GAME OVER (carry); 2: arrived, tune only
        bcc Arrival
        lda #OverSound
        sta Sound
Arrival:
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
        lda #LifeSound           ; only scoring play gets here; an arrival or
        sta Sound                ; crash sound of the same frame is set later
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

PlaySound:                      ; A = effect*32 + frames; keeps X and Y
        cmp Sound
        bcc KeepSound
        sta Sound
KeepSound:
        rts
CoinSounds:
        .byte CoinSound,SpecialSound
Heights:
        .byte 0,0,0,3,3,3,8,8,8,9,9,9,10,10,10
        .byte 10,10,10,10,10,10,10,9,9,9,8,8,8,3,3,3,1,1,1,0

MoveJoystick:
        lda #0
        sta MoveFlag
        lda FallLeft            ; locked while falling
        bne MoveExit
        lda JoyState
        asl                     ; C = right bit, N = left bit (0 = pressed)
        bcs NotRight
        bpl Vertical            ; both pressed
        ldx PlayerX
        cpx #MaxX               ; right limit (D07-17)
        bcs Vertical
        inc PlayerX
        lda #0
        beq Turned
NotRight:
        bmi Vertical            ; neither
        ldx PlayerX
        beq Vertical
        dec PlayerX
        lda #8
Turned:
        sta Facing
        inc MoveFlag
Vertical:
        lda JoyState
        and #$30
        cmp #$10                ; down only
        bne NotDown
        lda PlayerY
        cmp #$90                ; Y limit 144
        bcs MovePhase
        inc PlayerY
        bne Moved               ; always
NotDown:
        cmp #$20                ; up only
        bne MovePhase
        lda PlayerY
        cmp #$49                ; Y limit 72
        bcc MovePhase
        dec PlayerY
Moved:
        inc MoveFlag
MovePhase:
        lda MoveFlag
        bne MoveExit
        sta PosePhase           ; A = 0
MoveExit:
        rts

; Sky and sun colours for day, afternoon, dusk and twilight (D07-11).
SkyColors:
        .byte SkyColor,$98,$36,$64
SunColors:
        .byte $1e,$1c,$2a,$34
SunShape:
        .byte $18,$3c,$7e,$ff,$ff,$ff,$ff,$7e,$3c,$18
; Clouds: two (repeated Playfield), puffy with a flat base, five 3-line rows,
; drifting.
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
; Score font: 10 digits x 8 bytes, row 0 = bottom, row 7 unused (06.5).
; 09: the three texts fill the space before the font, in its page.
        IF . > $fc02
          ERR                   ; code grew into the texts: move tables after the poses
        ENDIF
        ORG $fc02,0
Message:                        ; bottom row first, 7 bytes per sprite
        .byte %11101000,%10101000,%10101000,%10101100,%10101000,%10101000,%10101110   ; UF
        .byte %10100000,%10100000,%10100000,%11100000,%10100000,%10100000,%01000000   ; A 
        .byte %01101010,%10001010,%10001010,%10001110,%10001010,%10001010,%01101010   ; CH
        .byte %11100110,%10001010,%10001010,%11001010,%10001000,%10001000,%11100110   ; EG
        .byte %11101110,%10101000,%10101000,%10101100,%10101000,%10101000,%10101110   ; UE
        .byte %11100100,%01000000,%01000100,%01000100,%01000100,%01000100,%11100100   ; I!
Title:                          ; D09-01
        .byte %11001010,%00101010,%00101100,%01001000,%10001100,%10001010,%01101010   ; SK
        .byte %10100100,%10100100,%10100100,%11100100,%10100100,%10100100,%01001110   ; AT
        .byte %11100000,%10000000,%10000000,%11000000,%10000000,%10000000,%11100000   ; E 
        .byte %10100110,%10101000,%10101000,%11101000,%10101000,%10101000,%01000110   ; AC
        .byte %01001110,%01000100,%01000100,%01000100,%01000100,%01000100,%11101110   ; TI
        .byte %01001010,%10101010,%10101110,%10101110,%10101110,%10101110,%01001010   ; ON
Lost:                           ; D09-10, same 3x7 letters
        .byte %01000100,%10101010,%10101010,%10101010,%10101010,%10101010,%10100100   ; VO
        .byte %01101110,%10001000,%10001000,%10001100,%10001000,%10001000,%01101110   ; CE
        .byte %00001000,%00001000,%00001000,%00001100,%00001010,%00001010,%00001100   ;  P
        .byte %11101010,%10001010,%10001100,%11001100,%10001010,%10001010,%11101100   ; ER
        .byte %11001110,%10101000,%10101000,%10101100,%10101000,%10101000,%11001110   ; DE
        .byte %11100100,%10100000,%10100100,%10100100,%10100100,%10100100,%10100100   ; U!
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
        IF >Message != >Font
          ERR                   ; ShowMessage keeps the font's high byte
        ENDIF

GlyphD:                         ; same page as Font, bottom row first
        .byte %01111000,%01000100,%01000100,%01000100,%01000100,%01000100,%01111000,%00000000
GlyphI:
        .byte %00111000,%00010000,%00010000,%00010000,%00010000,%00010000,%00111000,%00000000
GlyphA:
        .byte %01000100,%01000100,%01111100,%01000100,%01000100,%00101000,%00010000,%00000000
GlyphSpace:                     ; the zero rows before the first pose
        ds PoseLead,0
        IF >Font != >(GlyphSpace+7)
          ERR
        ENDIF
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

        ds PoseGap,0
Jump:
        .byte 60,60,126,126,60,60,62,62,24,24,126,126,219,219,60,60,102,102,60,60,255,255,66,66
JumpEnd:
        ds BlankGap,0
Fall:
        .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,60,60,126,126,120,120,239,239,66,66
        ds PoseGap,0
Blank = JumpEnd-61              ; blink: rows 61..171 read 111 zeros
; "UFA CHEGUEI!" (D07-23), and since 09 the title and "VOCE PERDEU!", with the
; 48-pixel kernel: two 3x7 letters per sprite, 7 bytes each. The three texts sit
; in the font page, so only the low bytes of the digit pointers change.
; Called on line 8 of the HUD; returns after the end of line 22.
Arrived:
        ldx #<Title
        lda GameState
        cmp #2
        beq ArrivedScreen
        bcs ShowMessage          ; 3: title (D09-01)
        ldx #<Lost               ; 1: GAME OVER, by lives or nightfall (D09-10)
        bcc ShowMessage          ; always
ArrivedScreen:
        ldx #<Message
        lda SecFrames            ; line 8: the message alone during the FIRE lock
        cmp #SecondFrames
        bcc ShowMessage
        lda CloudTick            ; then 64 frames each
        and #64
        beq ShowMessage
        sta WSYNC                ; end of line 8
        lda #<GlyphD
        sta Digit
        lda #<GlyphI
        sta Digit+2
        lda #<GlyphA
        sta Digit+4
        lda #<GlyphSpace
        sta Digit+6
        lda Day
        and #$f0
        lsr
        ora #<Font
        sta Digit+8
        lda Day
        and #$0f
        asl
        asl
        asl
        ora #<Font
        sta Digit+10
        jmp MessageLine
ShowMessage:                     ; X = low byte of the first of six letter pairs
        sta WSYNC                ; end of line 8
        txa
        clc
        sta Digit
        adc #7
        sta Digit+2
        adc #7
        sta Digit+4
        adc #7
        sta Digit+6
        adc #7
        sta Digit+8
        adc #7
        sta Digit+10
MessageLine:
        sta WSYNC               ; end of line 9
        lda #MessageColor       ; line 10
        sta COLUP0
        sta COLUP1
        ldy #6
        sty LoopCount
        jsr DigitLoop           ; text on lines 11..17, returns on line 18
        ldy #5
MessageWait:
        sta WSYNC               ; ends lines 18..22
        dey
        bne MessageWait
        rts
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
; By effect: jump, coin, special coin, extra life, crash, GAME OVER.
; AUDF = (frames left & mask) ^ pitch (a larger AUDF is a lower note).
SoundTone:
        .byte 12,4,4,4,8,6
SoundMask:
        .byte $0f,$08,$04,$06,$00,$18
SoundPitch:
        .byte $10,$04,$02,$06,$08,$1f
Tune:                           ; arrival: original arpeggios (AUDF, smaller is higher)
        .byte 29,23,19,23, 22,17,14,17, 19,15,12,15, 14,14,14, 0
StartTune:                      ; 09: slower, cheerful, original
        .byte 19,23,19,14, 17,22,19,19
NewGameValues:                  ; in RAM order, from Day
        .byte 1                  ; Day
        .byte StartLives
        .byte 0,0,0              ; Score
        .byte 0,LifeStep         ; NextLife: first extra life at 2000 points
        .byte $a7                ; Seed
        .byte CoinSeedStart
; 08: small tables kept here so Font stays on its earlier boundary.
; Skater head, bottom row first: neck, face, nose, face, brim, hat.
HeadShape:
        .byte $18,$3c,$3e,$3c,$7e,$3c
HeadColors:
        .byte $2e,$2e,$2e,$2e,$46,$46
HeadCopies0:                    ; NUSIZ by lives 0..5: P0 draws heads 1, 3, 5
        .byte 0,0,0,1,1,3
HeadCopies1:                    ; P1 draws heads 2, 4
        .byte 0,0,0,0,1,1
CloudInit:                      ; PF0..PF2 per row, top first
        .byte $00,$06,$00
        .byte $00,$0f,$0c
        .byte $00,$0f,$0f
        .byte $00,$1f,$1f
        .byte $00,$0e,$0f
RomEnd:
        ORG $fffa
        .word Reset,Reset,Reset
