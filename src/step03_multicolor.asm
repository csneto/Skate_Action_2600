        PROCESSOR 6502

; Skate Action 2600 - Etapa 03: fundacao grafica multicolorida
; NTSC, 4 KiB, sem bank switching.
; Cada linha logica do P0 ocupa duas scanlines fisicas no kernel 2LK.

VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
NUSIZ0  = $04
COLUP0  = $06
COLUPF  = $08
COLUBK  = $09
CTRLPF  = $0A
PF0     = $0D
PF1     = $0E
PF2     = $0F
RESP0   = $10
HMP0    = $20
HMOVE   = $2A
GRP0    = $1B
SWCHA   = $0280

; RAM $80-$EF: estado de jogo. $F0-$FF fica reservado para a pilha.
PlayerX = $80             ; coordenada Atari, 16..153
PlayerY = $81             ; linha fisica no quadro, 72..144
JoyState = $82            ; amostra unica do joystick por quadro

        ORG     $F000

Reset:
        SEI
        CLD
        LDX     #$FF
        TXS
        LDX     #$00
InitRAM:
        LDA     #$00
        STA     $80,X
        INX
        BPL     InitRAM

        LDA     #$92             ; ceu NTSC
        STA     COLUBK
        LDA     #$00
        STA     VBLANK
        STA     VSYNC
        STA     GRP0
        STA     PF0
        STA     PF1
        STA     PF2
        STA     HMP0
        LDA     #$00             ; P0 unico, sem copias NUSIZ
        STA     NUSIZ0
        LDA     #$80             ; X inicial = 128
        STA     PlayerX
        LDA     #$60             ; Y inicial = 96
        STA     PlayerY

Frame:
        ; VSYNC: exatamente 3 linhas.
        LDA     #$02
        STA     VSYNC
        STA     WSYNC
        STA     WSYNC
        STA     WSYNC
        LDA     #$00
        STA     VSYNC

        ; VBLANK: mesma estrutura do exemplo controls.a: uma amostra
        ; por quadro, rotina MoveJoystick e posicionamento por RESP0/HMP0.
        LDA     #$02
        STA     VBLANK
        LDA     SWCHA
        STA     JoyState
        JSR     MoveJoystick

        ; Posicionamento horizontal do exemplo: divide X em passos de 15,
        ; converte o resto para HMP0 e aplica HMOVE na scanline seguinte.
        LDA     PlayerX
        JSR     SetHorizPos
        STA     WSYNC
        STA     HMOVE

        ; Completa as 37 linhas de VBLANK.
        LDX     #$23
VBlankLines:
        STA     WSYNC
        DEX
        BNE     VBlankLines
        LDA     #$00             ; encerra VBLANK independentemente de X
        STA     VBLANK

        ; 64 linhas de ceu.
        LDA     #$92
        STA     COLUBK
        LDX     #$40
SkyLines:
        STA     WSYNC
        DEX
        BNE     SkyLines

        ; Rua estatica: o marrom e a superficie da rua.
        LDA     #$32
        STA     COLUBK
        LDA     #$00
        STA     PF0
        STA     PF1
        STA     PF2

        ; PlayerY e uma coordenada fisica, como no exemplo controls.a.
        ; O sprite permanece dentro da rua e ocupa 24 scanlines.
        LDX     PlayerY
        TXA
        SEC
        SBC     #$40             ; remove as 64 linhas de ceu
        TAX
RoadBefore:
        STA     WSYNC
        DEX
        BNE     RoadBefore

        ; Kernel 2LK: dados expandidos para 24 scanlines, no mesmo padrao
        ; de uma busca de bitmap/cor e um WSYNC por linha do exemplo.
        LDY     #$00
Sprite2LK:
        LDA     SpriteBitmap2LK,Y
        STA     GRP0
        LDA     SpriteColors2LK,Y
        STA     COLUP0
        STA     WSYNC
        INY
        CPY     #$18
        BNE     Sprite2LK
        LDA     #$00
        STA     GRP0

        ; 192 - Y - 24 linhas restantes de rua.
        LDA     #$A8
        SEC
        SBC     PlayerY
        TAX
PostSprite:
        STA     WSYNC
        DEX
        BNE     PostSprite

        ; 30 linhas de overscan.
        LDA     #$02
        STA     VBLANK
        LDX     #$1E
OverscanLines:
        STA     WSYNC
        DEX
        BNE     OverscanLines
        JMP     Frame

; Posicionamento copiado estruturalmente de controls.a:
; A = coordenada 0..159; o resto da divisao por 15 vira HMP0.
SetHorizPos:
        STA     WSYNC
        SEC
HorizDivideLoop:
        SBC     #$0F
        BCS     HorizDivideLoop
        EOR     #$07
        ASL
        ASL
        ASL
        ASL
        STA     RESP0
        STA     HMP0
        RTS

; A leitura do exemplo foi mantida, mas feita sobre JoyState para cumprir
; a regra desta etapa de amostrar SWCHA uma vez por quadro.
MoveJoystick:
        ; vertical: coordenada cresce para baixo
        LDX     PlayerY
        LDA     #%00010000       ; cima, D4
        BIT     JoyState
        BNE     SkipMoveUp
        CPX     #$48             ; limite superior: 72
        BCC     SkipMoveUp
        DEX
SkipMoveUp:
        LDA     #%00100000       ; baixo, D5
        BIT     JoyState
        BNE     SkipMoveDown
        CPX     #$90             ; limite inferior: 144
        BCS     SkipMoveDown
        INX
SkipMoveDown:
        STX     PlayerY

        ; horizontal: mesma ordem de testes do exemplo controls.a
        LDX     PlayerX
        LDA     #%01000000       ; esquerda, D6
        BIT     JoyState
        BNE     SkipMoveLeft
        CPX     #$10             ; limite esquerdo: 16
        BCC     SkipMoveLeft
        DEX
SkipMoveLeft:
        LDA     #%10000000       ; direita, D7
        BIT     JoyState
        BNE     SkipMoveRight
        CPX     #$99             ; limite direito: 153
        BCS     SkipMoveRight
        INX
SkipMoveRight:
        STX     PlayerX
        RTS

; 12 linhas logicas, cada uma duplicada em duas scanlines fisicas.
; O contraste entre as cores evidencia a troca de COLUP0 no mesmo quadro.
SpriteBitmap2LK:
        .byte   %00111000, %00111000
        .byte   %01111100, %01111100
        .byte   %00111000, %00111000
        .byte   %01111100, %01111100
        .byte   %11111110, %11111110
        .byte   %10111010, %10111010
        .byte   %00111000, %00111000
        .byte   %01111100, %01111100
        .byte   %11010110, %11010110
        .byte   %10000010, %10000010
        .byte   %01000100, %01000100
        .byte   %11111110, %11111110

SpriteColors2LK:
        .byte   $1E, $1E, $1E, $1E, $1E, $1E
        .byte   $C6, $C6, $C6, $C6, $C6, $C6
        .byte   $C6, $C6, $C6, $C6, $0E, $0E
        .byte   $0E, $0E, $0E, $0E, $0E, $0E

        ORG     $FFFA
        .word   Reset
        .word   Reset
        .word   Reset
