        PROCESSOR 6502

; Skate Action 2600 - Etapa 02 diagnostic cartridge
; NTSC: 3 VSYNC + 37 VBLANK + 192 visible + 30 overscan = 262 lines.
; This is an environment/timing diagnostic only; it contains no gameplay.

VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
COLUBK  = $09

        ORG     $F000

Reset:
        SEI
        CLD
        LDX     #$FF
        TXS

        ; Initialize all 128 RIOT RAM bytes ($80-$FF) before any stack use.
        LDX     #$00
InitRAM:
        LDA     #$00
        STA     $80,X
        INX
        BPL     InitRAM

        LDA     #$00
        STA     VSYNC
        STA     VBLANK
        STA     COLUBK

Frame:
        ; 3 VSYNC lines.
        LDA     #$02
        STA     VSYNC
        STA     WSYNC
        STA     WSYNC
        STA     WSYNC
        LDA     #$00
        STA     VSYNC

        ; 37 VBLANK lines.
        LDA     #$02
        STA     VBLANK
        LDX     #$25
VBlankLines:
        STA     WSYNC
        DEX
        BNE     VBlankLines

        ; 192 visible lines. Color bands make frame stability observable.
        LDA     #$00
        STA     VBLANK
        LDX     #$40
VisibleBand1:
        LDA     #$1E
        STA     COLUBK
        STA     WSYNC
        DEX
        BNE     VisibleBand1
        LDX     #$40
VisibleBand2:
        LDA     #$2E
        STA     COLUBK
        STA     WSYNC
        DEX
        BNE     VisibleBand2
        LDX     #$40
VisibleBand3:
        LDA     #$4E
        STA     COLUBK
        STA     WSYNC
        DEX
        BNE     VisibleBand3

        ; 30 overscan lines.
        LDA     #$02
        STA     VBLANK
        LDX     #$1E
OverscanLines:
        STA     WSYNC
        DEX
        BNE     OverscanLines
        JMP     Frame

        ; Keep the image exactly 4 KiB and make every unused byte explicit.
        ORG     $FFFA
        .word   Reset       ; NMI
        .word   Reset       ; RESET
        .word   Reset       ; IRQ/BRK
