        PROCESSOR 6502
VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
NUSIZ0  = $04
COLUP0  = $06
COLUP1  = $07
COLUBK  = $09
REFP0   = $0b
REFP1   = $0c
RESP0   = $10
RESP1   = $11
GRP0    = $1b
GRP1    = $1c
HMP0    = $20
HMP1    = $21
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
OverscanTime = 36            ; 06.2: INTIM reaches 0 about 11+35*64 cycles after the write, in overscan line 29 (cycle ~47)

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
GameState ds 1               ; 06.3: 0 playing, 1 GAME OVER (D06-13)
ResetHeld ds 1               ; 06.3: RESET switch level of the previous update
Score ds 3                   ; 06.4: six BCD digits, Score = 100000s/10000s (D01-34)
NextLife ds 2                ; 06.4: next extra-life threshold /100, BCD; $FFFF = none left
RamEnd ds 0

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
        jsr InitGame            ; 06.3: same initial state as RESET and FIRE restart
        jsr Update              ; 06.2: logic for the first frame before its render
Frame:
        lda #2
        sta VSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC
FrameMeasured:
        lda #2
        sta VBLANK
        lda #43
        sta WSYNC
        sta TIM64T
        jsr Prepare
        lda PlayerX
        ldx #0
        jsr SetHorizPos
        lda ScreenX
        ldx #1
        jsr SetHorizPos
        sta WSYNC
        sta HMOVE
        lda #$9c
        sta COLUBK
        ldy #0
        sty Line
WaitVBlank:
        lda INTIM
        bne WaitVBlank
        sta WSYNC
        sta VBLANK                ; line 0, both sprites already clear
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
        lda #$0a
        sta COLUBK
NextLine:
        iny
        sty Line
        cpy #192
        bne PrepareLine
        sta WSYNC
        lda #2
        sta VBLANK
        lda #OverscanTime
        sta TIM64T
        jsr Update              ; 06.2 (D06-02): game logic runs in the overscan
WaitOverscan:
        lda INTIM
        bne WaitOverscan
        sta WSYNC               ; ends overscan line 29 (30 lines in total)
        jmp Frame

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
        rts

Prepare:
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
        lda P1Colors,x
        sta COLUP1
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
        lda #$18
        sta Rows
        lda #$7e
        sta Rows+1
        lda #$ff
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
        .byte $00,$44
RampBitmap:
        .byte %00000111,%00001111,%00011111,%00111011,%01110011
        .byte %11100011,%11000011,%11000011,%11000000,%11000000
        .byte %11000000,%11000000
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
        lda #112        ; PlayerX = 112
        sta PlayerX
        lda #96         ; PlayerY = 96
        sta PlayerY
        lda #JumpDuration
        sta JumpAge
        lda #$a7        ; seed para LFSR
        sta Seed
        lda #StartLives
        sta Lives
        lda #LifeStep            ; first extra life at 2000 points
        sta NextLife+1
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
        jmp Playing
ResetUp:
        sta ResetHeld            ; A = 0
CheckState:
        jsr ReadFire
        lda GameState
        beq Playing
        lda FireEdge             ; GAME OVER: world frozen until FIRE or RESET
        bne Restart
        rts
Restart:
        jsr InitGame             ; clears FireEdge; FIRE stays held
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
        lda Active
        bne AdvanceObstacle
        inc WorldGap
        lda WorldGap
        cmp #32
        bne SelectPose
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
        dec ObstacleX
        jsr Sweep
        lda ObstacleX
        cmp #$f8
        bne SelectPose
        lda #0
        sta Active
        sta WorldGap
SelectPose:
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
        adc #9                   ; previous O = current O + 1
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
; Adds A (BCD tens/ones) and Y (BCD thousands/hundreds) to Score, saturating
; at 999999 (D06-11). Each threshold of 2000 points gives one life up to
; MaxLives; a threshold reached at the maximum is consumed (TC10). Awards are
; at most 100 points, so one call crosses at most one threshold. After 998000
; no threshold remains (R01-12).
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
        CPX     #$78            ; limite X=120
        BCS     CheckVerticalMove
        INX
        STX     PlayerX
        LDA     #$00
        STA     REFP0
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
        STA     REFP0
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




        ds 168,0
Normal:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011010,%11011010, %00011000,%00011000
        .byte %00111100,%00111100, %11000011,%11000011
        .byte %11111111,%11111111, %01000010,%01000010

; Impulso: mesma cabeca, tronco, bracos, shape e rodas; a silhueta muda
; somente na calca/perna, evitando animar o corpo.
        ds 168,0
Impulse:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011100,%11011100, %00011000,%00011000
        .byte %00111100,%00111100, %11001100,%11001100
        .byte %11111111,%11111111, %01000010,%01000010

; 24 bytes compartilhados: 72 bytes de dados graficos ao todo.
        ds 168,0
Colors:
        .byte $46,$46, $46,$46, $2E,$2E, $2E,$2E
        .byte $46,$46, $46,$46, $46,$46, $46,$46
        .byte $86,$86, $86,$86, $1E,$1E, $0E,$0E

        ds 168,0
Jump:
        .byte 60,60,126,126,60,60,62,62,24,24,126,126,219,219,60,60,102,102,60,60,255,255,66,66
        ds 168,0
Fall:
        .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,60,60,126,126,120,120,239,239,66,66
Blank:
        ds 192,0
RomEnd:
        ORG $fffa
        .word Reset,Reset,Reset
