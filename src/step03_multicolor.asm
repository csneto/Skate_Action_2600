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
PlayerX = $80             ; posicionamento horizontal grosseiro, 4..28
PlayerY = $81             ; deslocamento vertical logico na rua, 4..40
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
        LDA     #$08             ; X inicial = 8, Y logico inicial = 20
        STA     PlayerX
        LDA     #$14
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

        ; VBLANK: amostra o joystick uma vez e atualiza X/Y.
        LDA     SWCHA
        STA     JoyState

        LDA     JoyState
        AND     #$80             ; direita P0, D7 (ativo baixo)
        BNE     NoRight
        LDA     PlayerX
        CMP     #$1C
        BCS     NoRight
        CLC
        ADC     #$01
        STA     PlayerX
NoRight:
        LDA     JoyState
        AND     #$40             ; esquerda P0, D6
        BNE     NoLeft
        LDA     PlayerX
        CMP     #$04
        BCC     NoLeft
        BEQ     NoLeft
        SEC
        SBC     #$01
        STA     PlayerX
NoLeft:
        LDA     JoyState
        AND     #$10             ; cima P0, D4
        BNE     NoUp
        LDA     PlayerY
        CMP     #$04
        BEQ     NoUp
        BCC     NoUp
        SEC
        SBC     #$01
        STA     PlayerY
NoUp:
        LDA     JoyState
        AND     #$20             ; baixo P0, D5
        BNE     NoDown
        LDA     PlayerY
        CMP     #$28
        BCS     NoDown
        CLC
        ADC     #$01
        STA     PlayerY
NoDown:

        ; Duas linhas reservadas a posicionamento horizontal e HMOVE.
        ; O atraso e reduzido para 1..7 iteracoes: nunca pode atravessar
        ; uma scanline e alterar a contagem fixa do VBLANK.
        LDA     PlayerX
        LSR
        LSR
        STA     $84
        LDA     #$08
        SEC
        SBC     $84              ; X maior = menor atraso = direita
        TAX
PositionDelay:
        DEX
        BNE     PositionDelay
        STA     RESP0
        STA     WSYNC
        STA     HMOVE
        STA     WSYNC

        ; Completa as 37 linhas de VBLANK (as duas anteriores + 35).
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

        ; Rua estatica, sem playfield repetido: o marrom e a superficie da rua.
        LDA     #$32
        STA     COLUBK
        LDA     #$00
        STA     PF0
        STA     PF1
        STA     PF2

        ; Cada passo Y representa duas scanlines fisicas.
        LDX     PlayerY
        TXA
        ASL
        TAX
RoadBefore:
        STA     WSYNC
        DEX
        BNE     RoadBefore

        ; Kernel 2LK: 12 linhas logicas x 2 scanlines. Cor e bitmap
        ; sao buscados por linha; cada entrada permanece abaixo de 76 ciclos.
        LDY     #$00
Sprite2LK:
        LDA     SpriteColors,Y
        STA     COLUP0
        LDA     SpriteBitmap,Y
        STA     GRP0
        STA     WSYNC
        STA     WSYNC
        INY
        CPY     #$0C
        BNE     Sprite2LK
        LDA     #$00
        STA     GRP0

        ; 104 - (2 * Y) linhas restantes de rua.
        LDA     PlayerY
        ASL
        STA     $83
        LDA     #$68
        SEC
        SBC     $83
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

; 8 pixels por linha logica. O contraste entre as cores evidencia a
; mudanca de COLUP0 no mesmo quadro (pele, camisa, calca e skate).
SpriteBitmap:
        .byte   %00111000
        .byte   %01111100
        .byte   %00111000
        .byte   %01111100
        .byte   %11111110
        .byte   %10111010
        .byte   %00111000
        .byte   %01111100
        .byte   %11010110
        .byte   %10000010
        .byte   %01000100
        .byte   %11111110

SpriteColors:
        .byte   $1E, $1E, $1E, $C6, $C6, $C6
        .byte   $C6, $C6, $0E, $0E, $0E, $0E

        ORG     $FFFA
        .word   Reset
        .word   Reset
        .word   Reset
