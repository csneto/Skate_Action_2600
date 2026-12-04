        PROCESSOR 6502

; Skate Action 2600 - Etapa 04: personagem, poses e movimentacao.
; NTSC, 4 KiB, sem bank switching. Kernel 2LK: 12 linhas logicas,
; cada uma duplicada em duas scanlines fisicas.

VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
NUSIZ0  = $04
COLUP0  = $06
COLUBK  = $09
PF0     = $0D
PF1     = $0E
PF2     = $0F
RESP0   = $10
HMP0    = $20
HMOVE   = $2A
GRP0    = $1B
REFP0   = $0B
SWCHA   = $0280
INTIM   = $0284
TIM64T  = $0296

; RAM $80-$EF: jogo. $F0-$FF permanece reservado para a pilha.
PlayerX     = $80             ; 0..152, P0 de 8 pixels inteiro na tela de 160
PlayerY     = $81             ; 72..144, primeira linha fisica do P0
JoyState    = $82             ; unica leitura de SWCHA por quadro
PosePhase   = $83             ; 0..15: Normal 0..7, Impulso 8..15
_fCount     = $84             ; contador de quadros, low byte
_fCountHi   = $85             ; contador de quadros, high byte
_scanEnd    = $86             ; scanline low byte (262 = $0106)
_scanEndHi  = $87             ; scanline high byte
MoveFlag    = $88             ; deslocamento efetivo no quadro atual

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

        LDA     #$9C
        STA     COLUBK
        LDA     #$00
        STA     VBLANK
        STA     VSYNC
        STA     GRP0
        STA     PF0
        STA     PF1
        STA     PF2
        STA     HMP0
        STA     NUSIZ0
        STA     REFP0           ; orientacao inicial: direita
        STA     _scanEnd
        STA     _scanEndHi
        LDA     #$80             ; X inicial 128
        STA     PlayerX
        LDA     #$60             ; Y inicial 96
        STA     PlayerY

Frame:
        ; 3 linhas VSYNC.
        LDA     #$02
        STA     VSYNC
        STA     WSYNC
        STA     WSYNC
        STA     WSYNC
        LDA     #$00
        STA     VSYNC

FrameMeasured:                  ; Stella atualiza _fCount e _scanEnd no fim do VSYNC
        ; 37 linhas VBLANK. A leitura de SWCHA ocorre uma unica vez.
        LDA     #$02
        STA     VBLANK
        LDA     #$2B
        STA     WSYNC
        STA     TIM64T
        LDA     SWCHA
        STA     JoyState
        JSR     MoveJoystick

        ; Pose e selecionada no VBLANK, depois da atualizacao do estado.
        LDA     PosePhase
        AND     #$08
        BEQ     UseNormal
        LDA     #$01
        STA     CurrentPose
        JMP     PoseSelected
UseNormal:
        LDA     #$00
        STA     CurrentPose
PoseSelected:
        ; O quadro corrente usa a fase anterior; avance somente depois da selecao.
        LDA     MoveFlag
        BEQ     PhaseReady
        LDA     PosePhase
        CLC
        ADC     #$01
        AND     #$0F
        STA     PosePhase
PhaseReady:

        LDA     PlayerX
        LDX     #$00             ; P0, com o mesmo timing indexado do complexscene.a
        JSR     SetHorizPos
        STA     WSYNC
        STA     HMOVE

WaitVBlank:
        LDA     INTIM
        BNE     WaitVBlank
        STA     WSYNC
        LDA     #$00
        STA     VBLANK

        ; 64 linhas de ceu.
        LDA     #$9C
        STA     COLUBK
        LDX     #$40
SkyLines:
        STA     WSYNC
        DEX
        BNE     SkyLines

        ; Rua estatica e sprite P0 multicolorido.
        LDA     #$0A
        STA     COLUBK
        LDA     #$00
        STA     PF0
        STA     PF1
        STA     PF2

        LDX     PlayerY
        TXA
        SEC
        SBC     #$41             ; a primeira WSYNC do sprite encerra a ultima linha da rua
        TAX
RoadBefore:
        STA     WSYNC
        DEX
        BNE     RoadBefore

        LDY     #$00
Sprite2LK:
        LDA     CurrentPose
        BEQ     DrawNormal
        LDA     SpriteImpulse2LK,Y
        JMP     DrawBitmap
DrawNormal:
        LDA     SpriteNormal2LK,Y
DrawBitmap:
        LDX     SpriteColors2LK,Y
        ; Prepare a linha antes de WSYNC. Apos a fronteira, bitmap e cor
        ; chegam nos ciclos 3 e 6, ainda no apagamento horizontal.
        STA     WSYNC
        STA     GRP0
        STX     COLUP0
        INY
        CPY     #$18
        BNE     Sprite2LK
        LDA     #$00
        STA     WSYNC
        STA     GRP0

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

        ; Fronteira unica de observacao: os dois contadores ja foram escritos.
FrameObservation:
        INC     _fCount
        BNE     CountReady
        INC     _fCountHi
CountReady:
        LDA     #$06             ; 262 = $0106, little-endian em _scanEnd/_scanEndHi
        STA     _scanEnd
        LDA     #$01
        STA     _scanEndHi
        JMP     Frame

; A = coordenada 0..159; divisao por 15 para RESP0/HMP0.
SetHorizPos:
        STA     WSYNC
        BIT     $00             ; alinhamento de 3 ciclos, como no complexscene.a
        SEC
HorizDivideLoop:
        SBC     #$0F
        BCS     HorizDivideLoop
        EOR     #$07
        ASL
        ASL
        ASL
        ASL
        STA     RESP0,X
        STA     HMP0,X
        RTS

; SWCHA: D7 direita, D6 esquerda, D5 baixo, D4 cima; ativo baixo.
; Eixos sao resolvidos separadamente, permitindo diagonais e cancelamento.
MoveJoystick:
        LDA     #$00
        STA     MoveFlag

        ; Horizontal: somente direita pressionada.
        LDA     JoyState
        AND     #%11000000
        CMP     #%01000000
        BNE     CheckLeft
        LDX     PlayerX
        CPX     #$98
        BCS     CheckVertical
        INX
        STX     PlayerX
        LDA     #$00             ; direita: sem espelhamento
        STA     REFP0
        INC     MoveFlag
        JMP     CheckVertical
CheckLeft:
        ; Somente esquerda pressionada.
        LDA     JoyState
        AND     #%11000000
        CMP     #%10000000
        BNE     CheckVertical
        LDX     PlayerX
        CPX     #$00
        BEQ     CheckVertical
        DEX
        STX     PlayerX
        LDA     #$08             ; esquerda: espelha P0 horizontalmente
        STA     REFP0
        INC     MoveFlag

CheckVertical:
        ; Somente baixo pressionado.
        LDA     JoyState
        AND     #%00110000
        CMP     #%00010000
        BNE     CheckUp
        LDX     PlayerY
        CPX     #$90
        BCS     CheckUp
        INX
        STX     PlayerY
        INC     MoveFlag
        JMP     UpdatePhase
CheckUp:
        ; Somente cima pressionado.
        LDA     JoyState
        AND     #%00110000
        CMP     #%00100000
        BNE     UpdatePhase
        LDX     PlayerY
        CPX     #$48
        BCC     UpdatePhase
        BEQ     UpdatePhase
        DEX
        STX     PlayerY
        INC     MoveFlag

UpdatePhase:
        LDA     MoveFlag
        BNE     AdvancePhase
        LDA     #$00             ; neutro ou bloqueio total: Normal no quadro atual
        STA     PosePhase
        RTS
AdvancePhase:
        RTS

; Variavel de selecao de pose. Ela ocupa uma posicao de RAM, nao e um ponteiro.
CurrentPose = $89

; 24 bytes por pose: 8x12 linhas logicas, cada linha fisica duplicada.
; As duas ultimas linhas preservam shape e rodas do estudo da Etapa 03.
SpriteNormal2LK:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011010,%11011010, %00011000,%00011000
        .byte %00111100,%00111100, %11000011,%11000011
        .byte %11111111,%11111111, %01000010,%01000010

; Impulso: mesma cabeca, tronco, bracos, shape e rodas; a silhueta muda
; somente na calca/perna, evitando animar o corpo.
SpriteImpulse2LK:
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011100,%11011100, %00011000,%00011000
        .byte %00111100,%00111100, %11001100,%11001100
        .byte %11111111,%11111111, %01000010,%01000010

; 24 bytes compartilhados: 72 bytes de dados graficos ao todo.
SpriteColors2LK:
        .byte $46,$46, $46,$46, $2E,$2E, $2E,$2E
        .byte $46,$46, $46,$46, $46,$46, $46,$46
        .byte $86,$86, $86,$86, $1E,$1E, $0E,$0E

        ORG     $FFFA
        .word   Reset
        .word   Reset
        .word   Reset
