; =============================================================================
; SKATE ACTION 2600 — versão final (v1.0.0), alvo "step09"
; =============================================================================
;
; O que é este arquivo
; --------------------
; Código-fonte completo do jogo para o Atari 2600 (processador 6507, que é um
; 6502 com 13 linhas de endereço; vídeo/áudio no chip TIA; RAM e temporizador
; no chip RIOT). A ROM tem 4096 bytes ($F000-$FFFF), sem troca de bancos, e a
; RAM tem apenas 128 bytes ($80-$FF), que também abrigam a pilha. Não existe
; "framebuffer": o Atari não tem memória de vídeo. A cada linha de TV (scanline)
; o programa precisa escrever nos registradores do TIA no instante exato, e é
; isso que toda a parte "kernel" abaixo faz ("racing the beam").
;
; Este arquivo foi comentado depois do jogo pronto, para quem quiser entender
; como ele funciona. Os comentários explicam as regras do jogo e também os
; truques de hardware. Só comentários foram acrescentados: o código montado é
; byte a byte o mesmo da ROM v1.0.0 (SHA-256 a049db8f...a82d1).
;
; Noções de hardware necessárias para ler o código
; ------------------------------------------------
;  * Uma linha de TV tem 228 "color clocks" = 76 ciclos da CPU (1 ciclo = 3
;    color clocks). Os primeiros 68 color clocks (≈ 22,7 ciclos) são o apagamento
;    horizontal; os 160 seguintes são pixels visíveis. Logo, o pixel X da tela é
;    desenhado no ciclo (X + 68) / 3 da linha.
;  * "sta WSYNC" pára a CPU até o início da próxima linha. É a forma de
;    sincronizar o código com o feixe de vídeo. Os comentários "; 23" ao lado
;    das instruções indicam o ciclo da linha em que a instrução termina.
;  * Um quadro NTSC tem 262 linhas, das quais 192 são visíveis neste projeto.
;    Ele é montado assim: 3 linhas de VSYNC, um bloco de apagamento superior
;    (VBLANK, onde o jogo prepara o desenho), a imagem, e o "overscan" final
;    (onde roda a lógica do jogo). Tempos longos são medidos com o temporizador
;    do RIOT: TIM64T conta em passos de 64 ciclos e INTIM lê o que falta.
;  * Objetos do TIA usados: Player 0 (P0) e Player 1 (P1), sprites de 8 pixels
;    de largura, cuja linha de bitmap (GRP0/GRP1) e cor (COLUP0/COLUP1) podem
;    ser trocadas a cada linha; o Playfield (PF0/PF1/PF2), um fundo de 20 blocos
;    de 4 pixels que se repete na metade direita da tela; e a Ball (bola), um
;    objeto de largura variável. Posições horizontais são ajustadas em duas
;    etapas: um "strobe" (RESP0, RESP1, RESBL) numa linha escolhida dá a posição
;    grossa, e o registrador HMxx + HMOVE dá o ajuste fino de -8 a +7 pixels.
;
; Como o jogo funciona (visão geral)
; ----------------------------------
;  * O skatista (P0) anda na rua, vista de lado/de cima: joystick para os lados
;    move em X, para cima/baixo escolhe a "pista" (Y). FIRE pula. A rua rola
;    para a esquerda, mas o skatista fica sempre na tela.
;  * A velocidade do cenário depende só da posição X do skatista (3 zonas: lenta,
;    média, rápida). Quanto mais à direita, mais rápido o mundo passa, a
;    distância diminui mais depressa e o dia termina mais cedo.
;  * Cada "dia" é uma corrida: a distância até a casa é de 1000 unidades e há um
;    relógio (60 s no dia 1, 55, 50, 45 e 40 s do dia 5 em diante). O sol cruza
;    o céu e o céu muda de cor conforme o tempo acaba. Chegar à casa antes do
;    relógio zerar vale pontos e leva ao dia seguinte (mais difícil). Se o tempo
;    acabar, é GAME OVER.
;  * Obstáculos: buraco (elipse preta numa das 4 pistas, que se evita pulando ou
;    mudando de pista) e barricada (uma vala preta que cruza a rua inteira, que
;    só se evita pulando). Bater custa uma vida (começa com 3). Pular um
;    obstáculo com sucesso dá +10 pontos.
;  * Moedas "$": comum (40 pontos, dourada) e especial (100 pontos, ciano, 20 %
;    das moedas). A cada 2000 pontos ganha-se uma vida extra (máximo 5).
;  * Estados do jogo (GameState): 0 jogando, 1 GAME OVER, 2 chegou em casa,
;    3 tela de título.
;
; Organização do arquivo (ordem de montagem)
; ------------------------------------------
;   1. Constantes e mapa da RAM.
;   2. Kernel de vídeo (executado linha a linha, com contagem de ciclos):
;      DigitLoop (placar de 6 dígitos), PrepareLine/StreetLine (rua e
;      skatista), LowerWalk (calçada inferior, onde a lógica do jogo roda).
;   3. Reset e laço de quadro (Frame): VSYNC, VBLANK, HUD, céu, grama, som.
;   4. Sub-rotinas de preparação (Prepare*, no VBLANK) e de lógica (Update,
;      Sweep, UpdateCoin, Clocks, CheckEnd, AddScore, MoveJoystick).
;   5. Tabelas de dados, textos, fonte, sprites do skatista e vetores de reset.
;
; Convenções
; ----------
;  * "Dnn-mm" nos comentários é o número da decisão de projeto correspondente:
;    D01-xx em docs/original/etapa_01/DECISIONS.md; D06-xx a D10-xx nos
;    arquivos docs/ETAPA_NN_PLANO.md. "TCnn", "RNFnn" e "R01-nn" são casos de
;    teste, requisitos não funcionais e riscos da Etapa 01. "06.x", "07", "08",
;    "09" indicam a etapa de desenvolvimento em que o trecho foi criado/mudou.
;  * BCD: números decimais com um dígito por nibble (ex.: $45 = 45). Somas e
;    subtrações em BCD só funcionam com a flag D ligada (sed ... cld).
;  * "Linha" tem dois sentidos neste arquivo; os comentários dizem qual:
;      - linha da cena: contada a partir da primeira linha da imagem (0 a 27 =
;        HUD, 28 em diante = céu, grama, rua);
;      - linha de jogo Y: a coordenada vertical usada pelos sprites, pelas
;        pistas e pelas tabelas de pose. Depois da grama, a linha
;        de jogo é aproximadamente (linha da cena) - 41; por isso o laço da
;        rua começa em Y = 61 (ver SkyKernelStart).
; =============================================================================

        PROCESSOR 6502

; ---- Registradores do TIA (endereços de escrita) e do RIOT --------------------
AUDC0   = $15                   ; tipo de ruído/tom do canal de áudio 0
AUDC1   = $16                   ; idem, canal 1
AUDF0   = $17                   ; frequência (altura) do canal 0; maior = mais grave
AUDF1   = $18                   ; frequência do canal 1
AUDV0   = $19                   ; volume do canal 0 (0 a 15)
AUDV1   = $1a                   ; volume do canal 1
VSYNC   = $00                   ; bit 1 liga o pulso de sincronismo vertical
VBLANK  = $01                   ; bit 1 apaga a imagem (feixe desligado)
WSYNC   = $02                   ; escrever aqui pára a CPU até o início da próxima linha
NUSIZ0  = $04                   ; número/espaçamento das cópias e largura do P0
NUSIZ1  = $05                   ; idem para o P1
COLUP0  = $06                   ; cor do P0 (e do míssil 0)
COLUP1  = $07                   ; cor do P1
COLUPF  = $08                   ; cor do Playfield e da Ball
COLUBK  = $09                   ; cor do fundo
REFP0   = $0b                   ; bit 3 espelha o P0 (skatista olhando para a esquerda)
CTRLPF  = $0a                   ; controle do Playfield; bits 4-5 = largura da Ball
REFP1   = $0c
PF0     = $0d                   ; Playfield: 4 bits (bits 4-7), os 4 primeiros blocos
PF1     = $0e                   ; Playfield: 8 bits, ordem invertida (bit 7 primeiro)
PF2     = $0f                   ; Playfield: 8 bits, bit 0 primeiro
RESP0   = $10                   ; strobe: posiciona o P0 no pixel atual do feixe
RESP1   = $11
RESBL   = $14                   ; strobe da Ball
GRP0    = $1b                   ; bitmap de uma linha do P0 (1 bit = 1 pixel)
GRP1    = $1c
ENABL   = $1f                   ; bit 1 liga a Ball
VDELP0  = $25                   ; "atraso vertical": o P0 só mostra o GRP0 novo
VDELP1  = $26                   ; quando o GRP1 é escrito (usado no placar de 48 px)
HMP0    = $20                   ; ajuste fino de posição do P0
HMP1    = $21
HMCLR   = $2b                   ; zera todos os ajustes finos
HMBL    = $24                   ; ajuste fino da Ball
HMOVE   = $2a                   ; aplica os ajustes finos (deve vir logo após WSYNC)
INPT4   = $03C                  ; botão FIRE do joystick 0 (bit 7 = 0 quando apertado)
SWCHA   = $0280                 ; joysticks (RIOT): bits 4-7 = joystick 0, 0 = apertado
SWCHB   = $0282                 ; chaves do console; bit 0 = RESET (0 = apertado)
INTIM   = $0284                 ; leitura do temporizador do RIOT
TIM64T  = $0296                 ; inicia o temporizador, 1 passo = 64 ciclos

; ---- Constantes de jogo --------------------------------------------------------
JumpDuration = 34               ; duração do pulo em quadros; JumpAge = 34 significa "no chão"
; 09 som (D09-05/07): a variável Sound = efeito*32 + quadros restantes; um
; efeito de número maior vence o de número menor (ver PlaySound).
JumpSound = 1*32+12             ; efeito 1, 12 quadros
CoinSound = 2*32+14             ; efeito 2, 14 quadros (moeda de 40 pontos)
SpecialSound = 3*32+20          ; efeito 3 (moeda de 100 pontos)
LifeSound = 4*32+31             ; efeito 4 (vida extra)
CrashSound = 5*32+20            ; este e os seguintes também silenciam o alerta de tempo
OverSound = 6*32+31             ; efeito 6 (GAME OVER)
SoundVolume = 8                 ; volume usado em todos os sons (0 a 15)
AlertSeconds = $10              ; BCD: o alerta começa com 10 s restantes (dono, 20/12/2026)
AlertFrames = 8                 ; um bipe por segundo (8 quadros), nos últimos 10 s (D10-04)
StartLives = 3               ; D01-35: vidas no início de um jogo
MaxLives = 5                 ; D01-37: máximo de vidas
JumpPoints = $10             ; D01-33: +10 por pulo válido (BCD)
LifeStep = $20               ; D01-37: uma vida a cada 2000 pontos (centenas em BCD: 20)
HudX = 48                    ; 06.5: placar, P0 em 48 e P1 em 56, três cópias próximas cada
ScoreColor = $0e             ; cor do placar: branco
BarColor = $28               ; cor da barra de distância (D07-21)
BarLines = 4                 ; altura da barra de distância, em linhas
BarHalf = $50                 ; BCD: 20 blocos de 50 unidades = 1000
SkyColor = $ac               ; 07: céu de dia, turquesa, como no original
CoinSeedStart = $5b          ; 06.6: semente fixa do gerador de moedas (D06-06/14)
CoinTriggerStart = 119       ; primeira moeda: aparece quando o obstáculo passa de X=119
; Colisão: as coordenadas X recebem um viés de +8 (para ficarem positivas); os
; dois lados usam a caixa [O+1,O+7), ou seja, 6 pixels úteis de 8.
BoxLeft = 2
BoxRight = 14
BoxHeight = 14               ; altura (em Y, profundidade da rua) da caixa do obstáculo
HoleZ = 3                    ; altura mínima do pulo para passar sobre um buraco
CoinStartX = 151             ; a moeda entra inteira pela borda direita (D06-07)
; Ajustes da Etapa 07, todos reunidos aqui (RNF18, D07-03/04/05)
        IFCONST FORCE_SLOW       ; compilação de teste: posição inicial e limite direito herdados
StartX = 112
MaxX = 120
        ELSE
StartX = 16                  ; D07-17: começa a 10% da tela, à esquerda
MaxX = 112                   ; borda direita do skatista de 8 px = 75% da tela
        ENDIF
SlowEnd = 38                 ; PlayerX 0..37 = zona lenta, 38..75 = média, 76..112 = rápida
MediumEnd = 76
        IFCONST SHORT_DAY        ; compilação de teste visual: 200 unidades por dia
StartDistanceHi = $02
        ELSE
StartDistanceHi = $10        ; byte alto da distância inicial: 1000 unidades (BCD, D01-38)
        ENDIF
SecondFrames = 60            ; quadros por segundo (NTSC)
UnitSize = 12                ; unidades do acumulador por unidade de distância (R01-10)
SkyKernelStart = 60          ; o skatista não pode aparecer acima da linha 62
; Preenchimento de zeros em volta das poses: a tabela de cada pose tem 24 linhas
; e, em volta dela, só zeros; assim um índice fora da faixa desenha "nada".
PoseGap = 86                 ; zeros nas linhas 24..109 depois de uma pose
PoseLead = 83                ; zeros nas linhas -83..-1 antes de uma pose
BlankGap = 97                ; com as 14 linhas vazias de Fall: 111 zeros (Blank)
; Cenário (D07-10..13, desenho revisado por D07-18 para seguir a tela original)
SunX = 127                   ; centro do sol a 80% da tela (D08-11)
SunHeight = 10               ; altura do sol, em linhas
SunSteps = 27                ; D10-03: 2 linhas por passo; o sol só se põe com o tempo em 0
SkyFirstLine = 29            ; primeira linha do kernel do céu
CloudTop = 35                ; primeira linha das nuvens; o sol começa aqui
HorizonTop = 94              ; começa a grama (D07-24)
MountTop = 76                ; 08: montanhas e casa, linhas 76..93 (D08-12/13)
MountBands = 6               ; 6 faixas de 3 linhas
SunClip = 88                 ; crista da montanha na coluna do sol: ele se põe atrás dela
MountColor = $c4             ; mais escuro que a grama
HouseLeft = 4                ; X da casa = 4 + 1,25 * unidades restantes, no máximo 127
HouseRight = 127
HouseDoor = 12               ; os centros do skatista e da casa se encontram (D08-14)
HouseSize = 7                ; NUSIZ0: quatro cópias juntas, 32 pixels de largura
CloudColor = $0e             ; nuvens brancas
GrassColor = $c8
LineColor = $0e              ; bordas e juntas da calçada
WalkColor = $06              ; cinza da calçada
StreetColor = $0a            ; asfalto cinza-claro (D07-25)
LaneColor = $1e              ; tracejado amarelo no meio da rua
WalkEnd = 88                 ; juntas nas linhas 66..88, bordas nas linhas 64 e 89
BandLines = 6                ; altura de cada degrau da junta inclinada da calçada
RoadPeriod = 40              ; RoadPos dá a volta aqui (dois períodos de 20 px)
DashTop = 128                ; meio da rua: tracejado nas linhas de jogo 128..130
DashEnd = 131
RoadLowLine = 170            ; calçada inferior a partir da linha de jogo 170 (≈ linha 211 da cena)
CloudFrames = 31             ; as nuvens andam 4 px a cada 32 quadros (máscara)
; D07-22: a imagem termina na linha 199 da tela; a lógica (Update) roda nas 21
; linhas estáticas da calçada que sobram (201..221 de 192 + 30).
OverscanTime = 25            ; passos de 64 ciclos do temporizador durante a lógica
OverscanLines = 21           ; lido por scripts/audit-vblank.py
OverscanWrite = 35           ; último ciclo da escrita em TIM64T, mesmo uso
MessageColor = $1e           ; cor dos textos (amarelo)
; D07-24: a imagem começa 12 linhas mais cedo. O VBLANK ficou mais curto, então a
; preparação de obstáculo e pose foi para um bloco de 31 linhas lisas de céu (28..58).
VBlankTime = 29              ; passos de 64 ciclos do VBLANK (era 43)

; ---- Mapa da RAM ($80-$FF) ------------------------------------------------------
; "ds 1" reserva 1 byte. Tudo entre PlayerX e RamEnd é zerado por InitDay
; (início de cada dia); Day, Lives, Score, NextLife, Seed e CoinSeed ficam depois
; de RamEnd e só são zerados por um jogo novo (InitGame).
        SEG.U Vars
        ORG $80
PlayerX ds 1                 ; posição X do skatista, 0..MaxX
PlayerY ds 1                 ; posição Y (a pista), 72..144; é o topo do sprite de 24 linhas
JoyState ds 1                ; cópia de SWCHA lida neste quadro
PosePhase ds 1               ; 0..15, alterna os quadros de pedalada (Normal/Impulso)
CurrentPose ds 1             ; Normal=0, Impulso=1, Salto=2, Queda=3
MoveFlag ds 1                ; diferente de zero se o skatista se mexeu neste quadro
FireHeld ds 1                ; bit 7 = FIRE está apertado
FireEdge ds 1                ; bit 7 = FIRE foi apertado agora (transição)
JumpAge ds 1                 ; 0..33 = no ar; JumpDuration (34) = no chão
PlayerZ ds 1                 ; altura do pulo em pixels (0 a 10)
OldX ds 1                    ; posição e altura do quadro anterior (para o teste de colisão)
OldY ds 1
OldZ ds 1
FallLeft ds 1                ; atualizações restantes de queda congelada DEPOIS desta
Protection ds 1              ; quadros de invulnerabilidade restantes, contando este
WorldGap ds 1                ; pixels de mundo andados sem obstáculo ativo
Active ds 1                  ; 1 = há um obstáculo na tela
ObstacleX ds 1               ; 159..0, depois $ff..$f8 (saindo pela esquerda)
ObstacleY ds 1               ; pista do buraco
ObstacleType ds 1            ; 0 = buraco, 1 = barricada
PassState ds 1               ; 0 esperando, 1 cruzamento frontal em andamento, 2 inválido/encerrado
Crossings ds 1               ; conta os pulos válidos (que valeram pontos)
XStart ds 1                  ; temporários da colisão e da casa (livres fora do Update)
XFinish ds 1
YStart ds 1
YFinish ds 1
FirstHalf ds 1
SecondHalf ds 1
PosePtr ds 2                 ; ponteiro (zero page) para a tabela de bitmaps da pose atual
ColorPtr ds 2                ; ponteiro para a tabela de cores do skatista
ScreenX ds 1                 ; X, na tela, do que o P1 mostra (obstáculo ou moeda)
P1Top ds 1                   ; linha de jogo em que começam as linhas do P1
Rows ds 12                   ; 0..9: bitmap do P1; 10: coluna X da barricada; 11: ENABL (D10-05)
Line ds 1                    ; linha de jogo Y que o kernel está desenhando
NextP1 ds 1                  ; bitmap do P1 da próxima linha
P0Top ds 1                   ; linha de jogo do topo do sprite do skatista (PlayerY - PlayerZ)
GameState ds 1               ; 0 jogando, 1 GAME OVER, 2 chegou, 3 título (09)
ResetHeld ds 1               ; 06.3: nível da chave RESET na atualização anterior
Facing ds 1                  ; 06.5: valor de REFP0 do skatista (o P0 é compartilhado com o placar)
CoinActive ds 1              ; 06.6: uma moeda por vez (D06-05)
CoinX ds 1                   ; borda esquerda, de 151 até 1; some em 0 (D06-07)
CoinY ds 1                   ; linha do chão, nas unidades de PlayerY
CoinType ds 1                ; 0 comum (40, dourada), 1 especial (100, ciano); ambas 8x8
CoinTrigger ds 1             ; coluna do obstáculo que faz nascer a próxima moeda
WorldStep ds 1               ; 07: pixels que o mundo andou neste quadro (1 ou 2)
PixAcc ds 1                  ; 07: resto em quartos de pixel
UnitAcc ds 1                 ; 07: resto da distância (mantido entre mudanças de velocidade)
SecFrames ds 1               ; 07: quadros do segundo atual
Distance ds 2                ; 07: unidades restantes, 4 dígitos BCD (alto, baixo)
TimeLeft ds 1                ; 07: segundos restantes, BCD
Tier ds 1                    ; 08: classe de duração do dia, 0..4 = min(Level, 4)
SunPos ds 1                  ; 08: SunSteps (alto) .. 0, proporcional ao tempo restante
SunRem ds 1                  ; resto da divisão que faz o sol descer em passos regulares
RamEnd ds 0
; Mantidos de um dia para o outro (zerados só por um jogo novo).
Day ds 1                     ; 08: dia atual, BCD 1..99
Lives ds 1                   ; 06.3: vidas restantes (D06-12)
Score ds 3                   ; 06.4: seis dígitos BCD (D01-34); Score é o byte mais significativo
NextLife ds 2                ; 06.4: próximo limiar de vida extra /100, BCD; $FFFF = nenhum
Seed ds 1                    ; gerador pseudoaleatório (LFSR) dos obstáculos
CoinSeed ds 1                ; gerador próprio das moedas: a sequência dos obstáculos não muda (D06-06)
; Rascunho do HUD por quadro (refeito em todo VBLANK; não é zerado por InitGame)
Digit ds 12                  ; seis ponteiros para a fonte, dígito mais significativo primeiro
Temp ds 1                    ; temporário geral
LoopCount ds 1               ; contador de laço e temporário do kernel
HmP1 ds 1                    ; HMP1 do obstáculo, escrito na linha 8 do HUD
P1Kind ds 1                  ; 07: o que o P1 mostra: ObstacleType, ou 2+CoinType
SunTop ds 1                  ; 07: primeira linha do sol neste quadro
RoadPos ds 1                 ; 07: pixels de rolagem do mundo, módulo RoadPeriod
CloudPF ds 15                ; 08: PF0..PF2 das cinco fileiras de nuvem, de cima para baixo
CloudTick ds 1               ; 07: contador de quadros da deriva das nuvens (também alterna moeda/buraco)
DoorX ds 1                   ; 08: X do skatista que encerra o dia ($ff: sem casa)
Sound ds 1                   ; 09: efeito sonoro do canal 0 (efeito*32 + quadros restantes)


; =============================================================================
; CÓDIGO
; =============================================================================
        SEG Code
        ORG $f000
; 09: os dois laços alinhados abrem a ROM (sem preenchimento antes deles).
;
; ---- DigitLoop / HudLoop: kernel de 6 dígitos (48 pixels) -----------------------
; Um sprite do TIA tem só 8 pixels, mas o placar tem 6 dígitos = 48 pixels. O
; truque clássico: P0 e P1 são posicionados lado a lado e cada um é desenhado
; em TRÊS cópias próximas (NUSIZ = 3, cópias a cada 16 px), formando a sequência
; P0 P1 P0 P1 P0 P1. Em cada linha, os bitmaps GRP0/GRP1 são trocados
; enquanto o feixe passa entre as cópias, para que cada cópia mostre um dígito
; diferente. O VDELP0/VDELP1 (ligados pelo chamador) atrasam a troca do GRP0
; até a escrita seguinte no GRP1, o que permite preparar 6 bytes em tempo.
; Este kernel é compartilhado pelo placar (linhas 1-7) e pelos textos da tela
; (título, "UFA CHEGUEI!", "VOCE PERDEU!", "DIA nn"), cujos "dígitos" são pares
; de letras 3x7.
; Entrada: LoopCount = 6; (Digit..Digit+11) são 6 ponteiros de 2 bytes para
; bitmaps de 8 bytes na fonte (o byte alto é o da página da fonte e só o baixo
; muda). A linha 0 de cada bitmap é a de baixo; LoopCount vai de 6 a 0, então o
; desenho sai de cima para baixo. Desenha 7 linhas e retorna depois do próximo
; WSYNC.
; Sequência de uma linha (VDELP0 e VDELP1 ligados: escrever em GRP1 mostra o
; GRP0 guardado, e escrever em GRP0 mostra o GRP1 guardado). Os dígitos d0..d5
; aparecem na ordem P0 c1, P1 c1, P0 c2, P1 c2, P0 c3, P1 c3.
DigitLoop:
HudLoop:
        ldy LoopCount           ; 62 (ciclos ao fim de cada instrução, no corpo do laço)
        lda (Digit),y           ; 67 — bitmap d0 desta linha
        sta GRP0                ; 70 — guardado ainda no fim da linha anterior
        sta WSYNC
        lda (Digit+2),y         ; 5 — d1
        sta GRP1                ; 8 (já mostra d0 no P0)
        lda (Digit+4),y         ; 13 — d2
        sta GRP0                ; 16 (já mostra d1 no P1); as primeiras cópias saem a partir do ciclo 38
        lda (Digit+10),y        ; 21 — d5, guardado em Temp para depois
        sta Temp                ; 24
        lda (Digit+8),y         ; 29 — d4, guardado em X
        tax                     ; 31
        lda (Digit+6),y         ; 36 — d3, deixado em A
        ldy Temp                ; 39 — d5 em Y
        sta GRP1                ; 42 guarda d3; passa a mostrar d2 (P0 cópia 2)
        stx GRP0                ; 45 guarda d4; passa a mostrar d3 (P1 cópia 2)
        sty GRP1                ; 48 guarda d5; passa a mostrar d4 (P0 cópia 3)
        sta GRP0                ; 51 passa a mostrar d5 (P1 cópia 3); o valor escrito é irrelevante
        dec LoopCount           ; 56
        bpl HudLoop             ; 59 — repete até LoopCount passar de 0 a $ff
        IF >HudLoop != >*
          ERR                   ; o desvio do laço do HUD não pode cruzar uma página (custaria 1 ciclo a mais)
        ENDIF
        lda #0                  ; depois da última cópia: apaga os sprites
        sta GRP0
        sta GRP1
        sta GRP0
        sta WSYNC
        rts

; ---- PrepareLine: laço por linha, até a calçada (linhas de jogo 61..64) ----------
; A partir daqui o desenho é feito "uma linha por laço", com os sprites trocados
; a cada linha: P0 = skatista (bitmap E cor mudam a cada linha: é por isso que ele
; tem várias cores), P1 = obstáculo ou moeda.
; Em cada passagem, Y é a linha de jogo. O índice da linha dentro do sprite do P1
; é Y - P1Top; só 0..9 têm bitmap (Rows), o resto é zero.
PrepareLine:
        tya
        sec
        sbc P1Top
        cmp #10                 ; D10-05: as posições 10 e 11 de Rows guardam a coluna da barricada
        bcc HasP1
        lda #0
        beq P1Ready
HasP1:
        tax
        lda Rows,x
P1Ready:
        sta NextP1
        lda (ColorPtr),y        ; cor do skatista nesta linha (ColorPtr já é "enviesado" por P0Top)
        tax
        lda (PosePtr),y         ; bitmap do skatista nesta linha
        ldy NextP1
        sta WSYNC
        sta GRP0                ; tudo escrito logo após o WSYNC, dentro do apagamento horizontal
        stx COLUP0
        sty GRP1
        ldy Line
        cpy #64
        bne NextLine
        lda #LineColor          ; linha 64: borda superior da calçada
        sta COLUBK
        jmp Sidewalk            ; 07: depois o laço com obstáculo e moeda
NextLine:
        iny
        sty Line
        bne PrepareLine         ; sempre (Y nunca chega a 0): continua até a linha de jogo 64
; 09: pequenas tabelas preenchem o espaço até o laço alinhado da rua.
; Pistas (valores de Y) em que um buraco pode nascer; o buraco ocupa [Yo+22,Yo+34)
; e a barricada cobre a rua inteira (D10-05).
Lanes:
        .byte 88,104,120,136
CoinLanes:                      ; pistas (valores de Y do chão) em que uma moeda pode nascer
        .byte 76,96,116,136
CoinPointsLow:
        .byte $40,$00            ; BCD: 40 e 100 pontos (D01-25), parte baixa (dezenas/unidades)
CoinPointsHigh:
        .byte $00,$01            ; parte alta (milhares/centenas)

; ---- StreetLine: o laço da rua ---------------------------------------------------
; Igual ao PrepareLine, mais a moeda/obstáculo no P1. É alinhado em 64 bytes
; (ALIGN) para que nenhum desvio dentro dele cruze uma página de memória, o que
; custaria um ciclo extra e estragaria a temporização: cada passagem precisa
; caber em 76 ciclos.
        ALIGN 64
StreetLine:
        tya                     ; mesmo cálculo do PrepareLine
        sec
        sbc P1Top
        cmp #10                 ; D10-05: as posições 10 e 11 de Rows guardam a coluna da barricada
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
        cpy Temp                ; DashTop, DashEnd ou RoadLowLine: o fim do trecho atual
        bne StreetLine          ; no máximo 73 de 76 ciclos por linha
        IF >StreetLine != >*
          ERR
        ENDIF
        cpy #DashTop
        beq DashOn
        cpy #DashEnd
        beq DashOff
        jmp LowerWalk
; Tracejado do meio da rua (D07-19). Não há tempo para escrever o Playfield dentro
; do laço da rua, então a linha que o liga (e a que o desliga), mais a seguinte,
; atualizam só o skatista: obstáculo e moeda repetem a linha de cima.
DashOn:
        lda (PosePtr),y
        ldx LoopCount           ; fase do tracejado (0..4), que anda com o mundo
        sta WSYNC
        sta GRP0                ; 3
        lda #LaneColor
        sta COLUPF              ; 8 (tracejado amarelo do meio)
        lda DashPF0,x
        sta PF0                 ; 15
        lda DashPF1,x
        sta PF1                 ; 22
        lda DashPF2,x
        sta PF2                 ; 29
        lda #DashEnd
        sta Temp                ; próximo ponto de parada do laço da rua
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
        lda #0                  ; preto de novo: a coluna da barricada é desenhada com COLUPF
        sta COLUPF
        lda #RoadLowLine
        sta Temp
        iny
        jsr SkaterLine
        jmp StreetNext
; ---- Calçada inferior (D07-22): a partir da linha de jogo 170, são 14 linhas
; na janela do Stella. Como a imagem é estática, a lógica (Update) roda enquanto
; ela é exibida (a imagem fica ligada até o VSYNC); é também por isso que as
; juntas dela são verticais (sem rolagem fina que exigiria o kernel).
LowerWalk:
        sta WSYNC               ; fim da linha de jogo 169
        lda #LineColor          ; borda
        sta COLUBK
        sta COLUPF
        lda #0
        sta GRP0                ; some com os sprites
        sta GRP1
        sta ENABL               ; a coluna da barricada termina junto com a rua
        ldx LoopCount           ; mesma fase das juntas da calçada superior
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
        sta TIM64T              ; 25 passos x 64 ciclos = 1600 ciclos ≈ 21 linhas
        jsr Update              ; 06.2 (D06-02): a lógica do jogo roda aqui, no fim do quadro
WaitOverscan:
        lda INTIM
        bne WaitOverscan        ; espera o temporizador zerar
        sta WSYNC               ; termina a linha 29 do overscan (30 linhas no total)
        jmp Frame



; =============================================================================
; RESET E LAÇO DE QUADRO
; =============================================================================
; Reset: ponto de entrada na ligação do console (vetor em $FFFC, no fim da ROM).
Reset:
        sei                     ; sem interrupções (o jogo não usa IRQ)
        cld                     ; modo binário (BCD só é ligado nos trechos que o usam)
        ldx #0
        txa
ClearAll:                       ; zera o TIA ($00-$7F) e a RAM ($80-$FF); termina com SP=$ff
        dex                     ; truque padrão: X percorre 255..0 e vira também o ponteiro
        txs                     ; de pilha; "pha" grava A=0 no endereço da pilha, que é
        pha                     ; espelhado na zero page. Ao fim, SP = $ff.
        bne ClearAll
        lda #4                  ; 09: o tom da melodia e do alerta de tempo (canal 1)
        sta AUDC1
        lda #$30                ; D10-05: a bola (Ball) tem 8 pixels de largura
        sta CTRLPF
        lda #>Font              ; os 6 ponteiros do placar apontam sempre para a página da fonte:
        ldx #10                 ; escreve o byte alto de cada um (Digit+1, +3, ... +11)
FontHigh:
        sta Digit+1,x
        dex
        dex
        bpl FontHigh
        ldx #14                 ; copia o desenho inicial das nuvens (15 bytes) para a RAM,
InitClouds:                     ; onde elas serão giradas a cada 32 quadros
        lda CloudInit,x
        sta CloudPF,x
        dex
        bpl InitClouds
        jsr ToTitle             ; 09: tela de título sobre a primeira cena (D09-01)
        jsr Update              ; 06.2: lógica do primeiro quadro, antes de desenhá-lo

; ---- Frame: um quadro completo de TV ---------------------------------------------
Frame:
        lda #2
        sta VBLANK              ; a calçada inferior foi mostrada até aqui (D07-21)
        sta VSYNC               ; liga o sincronismo vertical
        lda #0
        sta PF0                 ; limpa o Playfield para o próximo quadro
        sta PF1
        sta PF2
        lda #2
        sta WSYNC               ; 3 linhas de VSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta VSYNC               ; desliga o VSYNC
FrameMeasured:                  ; ponto de entrada usado pelos testes de temporização
        lda #2
        sta VBLANK
        lda #VBlankTime
        sta WSYNC
        sta TIM64T              ; temporizador do VBLANK: 29 x 64 ciclos ≈ 24 linhas
        jsr Prepare             ; calcula tudo o que será desenhado neste quadro
        lda #HudX               ; 06.5: o VBLANK posiciona os sprites do placar;
        ldx #0                  ; os sprites do jogo são posicionados nas linhas 13-14 do HUD
        jsr SetHorizPos
        lda #HudX+8
        ldx #1
        jsr SetHorizPos
        sta WSYNC
VBlankTail:
        sta HMOVE               ; aplica o ajuste fino das posições do placar
        lda #0
        sta COLUBK              ; a faixa do HUD é preta
        sta REFP0
        sta GRP0                ; com VDEL as duas cópias de GRP0/GRP1 precisam estar limpas
        sta GRP1
        sta GRP0
        lda #ScoreColor
        sta COLUP0
        sta COLUP1
        lda #3                  ; três cópias próximas: placar de 48 pixels
        sta NUSIZ0
        sta NUSIZ1
        lda #1
        sta VDELP0
        sta VDELP1
WaitVBlank:
        lda INTIM
        bne WaitVBlank          ; espera o fim do tempo do VBLANK
        sta WSYNC
        sta VBLANK                ; linha 0 do HUD: liga a imagem (A = 0)

; ---- HUD (06.5, D06-15; desenho D07-21): linhas 0-27, faixa preta ---------------
; Linhas 1-7: placar (kernel de 48 pixels, VDEL); 11-14: barra de distância
; (Playfield, 20 blocos a partir do pixel 48, que encolhe conforme a casa se
; aproxima); 17-22: uma cabeça de skatista por vida; 24-26: sprites do jogo
; posicionados com a mesma temporização de SetHorizPos; 27: HMOVE. Os bytes
; baixos de Digit são rascunho depois do placar.
        ldy #6
        sty LoopCount
        jsr DigitLoop           ; desenha o placar; retorna no início da linha 8
        lda GameState           ; linha 8
        beq BarStart
        jsr Arrived             ; linhas 8..22: texto no lugar da barra e das cabeças
        jmp HudSprites
; --- Barra de distância: 20 blocos de 50 unidades. Mostra ceil(Distance/50). ---
BarStart:
        lda Distance            ; blocos = distância / 50, arredondado para cima
        cmp #$10                ; centenas BCD 00..10
        bne BarHundreds
        lda #10                 ; 1000 unidades: 20 blocos (10 centenas x 2)
BarHundreds:
        asl                     ; 2 blocos por centena
        ldx Distance+1
        beq BarCounted
        clc
        adc #1                  ; resto 1..50: mais um bloco
        cpx #BarHalf+1          ; BCD mantém a ordem
        bcc BarCounted
        clc
        adc #1                  ; resto 51..99: mais outro
BarCounted:
        sta Temp                ; Temp = número de blocos acesos (0..20)
        sta WSYNC               ; fim da linha 8
; O Playfield tem 40 blocos: 20 na metade esquerda (PF0 4 bits, PF1 8, PF2 8) e a
; direita repete. A barra começa no pixel 48 e usa PF2 (esquerda) e PF0/PF1
; (direita) para formar 20 blocos contíguos. Aqui separamos Temp em três máscaras.
        lda Temp                ; linha 9: PF2 = blocos 0..7
        cmp #8
        bcc BarPF2
        lda #8
BarPF2:
        tax
        lda LowBits,x           ; n bits baixos acesos
        sta Digit
        lda Temp                ; PF0 direito = blocos 8..11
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
        asl                     ; PF0 usa os bits 4-7
        asl
        asl
        asl
        sta Digit+2
        sta WSYNC               ; fim da linha 9
        lda Temp                ; linha 10: PF1 direito = blocos 12..19
        sec
        sbc #12
        bcs BarPF1
        lda #0
BarPF1:
        tax
        lda HighBits,x          ; PF1 é invertido: os blocos acesos entram pelos bits altos
        sta Digit+4
        lda #BarColor
        sta COLUPF
        ldy #BarLines
; Cada linha da barra reescreve PF0/PF1/PF2 em instantes escolhidos, para que
; cada registrador seja trocado DEPOIS de o feixe terminar de desenhá-lo na
; metade esquerda e ANTES de começar na direita (valores diferentes nas duas
; metades, mesmo o Playfield sendo "repetido").
BarLine:
        sta WSYNC               ; termina as linhas 10..13
        lda #0                  ; apaga o que a linha de cima deixou para a metade direita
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
        sta PF0                 ; 32: depois da cópia esquerda, antes do pixel 80
        lda Digit+4
        nop
        sta PF1                 ; 40: depois do pixel 47, antes do pixel 96
        nop
        nop
        nop
        nop
        nop
        lda #0                  ; 52
        sta PF2                 ; 55: antes da cópia direita (pixel 128)
        dey
        bne BarLine             ; 60
        sta WSYNC               ; fim da linha 14
        lda #0                  ; linha 15: prepara as cabeças (P0 em 48, P1 em 56)
        sta PF0
        sta PF1
        sta PF2
        sta VDELP0
        sta VDELP1
        sta Temp                ; máscara das cabeças do P0
        sta LoopCount           ; máscara das cabeças do P1
        ldx Lives
        beq HeadsReady
        dec Temp                ; 1+ vida: P0 mostra cabeças ($ff)
        cpx #2
        bcc HeadsReady
        dec LoopCount           ; 2+ vidas: P1 também
HeadsReady:
        lda HeadCopies0,x       ; as cabeças alternam P0/P1, 8 px entre si
        sta NUSIZ0              ; (o número de cópias e o espaçamento dependem das vidas)
        lda HeadCopies1,x
        sta NUSIZ1
        sta WSYNC               ; fim da linha 15
        ldy #5
HeadLine:                       ; prepara numa linha, mostra nas linhas 17..22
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
        stx COLUP1              ; 15, bem antes do pixel 48
        dey
        bpl HeadLine
        sta WSYNC               ; fim da linha 22
HudSprites:
        lda #0                  ; linha 23
        sta GRP0
        sta GRP1
        lda XStart              ; linha 23: o P0 desenha primeiro a casa (D08-12)
        ldx #0
        jsr SetHorizPos         ; WSYNC = fim da linha 23, strobe na linha 24
        sta WSYNC               ; fim da linha 24 (XStart <= 127: sem estouro)
        lda #SunX-3             ; o P1 desenha primeiro o sol (D07-12); 3 px: mesmo
        ldx #1                  ; lugar que no step08 (o código dele era 1 ciclo mais curto)
        jsr SetHorizPos         ; WSYNC = fim da linha 25, strobe na linha 26
        sta WSYNC               ; fim da linha 26
        sta HMOVE               ; linha 27 (preta, então a barra do HMOVE fica invisível)
        lda #0
        sta VDELP0
        sta VDELP1
        sta NUSIZ1
        lda #HouseSize
        sta NUSIZ0              ; o P0 vira a casa: quatro cópias coladas (32 px)
        lda #0
        sta REFP0
        lda #CloudColor
        sta COLUPF
; Estado do céu pela fração de tempo restante: 0 dia, 1 tarde, 2 entardecer,
; 3 crepúsculo. Os limites (>75 %, >50 %, >25 % do dia) dependem do Tier.
        ldx #0                  ; linha 27: 0 dia, 1 tarde, 2 entardecer, 3 crepúsculo
        ldy Tier                ; 08: os limites seguem a duração do dia (D01-52)
        lda TimeLeft            ; BCD mantém a ordem: >75, >50, >25 % do dia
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
        sta WSYNC               ; fim da linha 27

; ---- Céu (07): linhas 28-105. Hora do dia, nuvens, sol, montanhas, casa, grama. O
; sprite do obstáculo é reposicionado atrás da grama. As contas do cenário por
; quadro rodam aqui, não no VBLANK nem no overscan, que estão cheios.
; Quem desenha o quê: Playfield = nuvens e montanhas; P1 = sol (uma linha nova de
; bitmap a cada linha, o sol "desce" mudando de linha de início); P0 = casa
; (4 cópias coladas = 32 px); COLUBK = cor do céu.
        lda SkyColors,x         ; linha 28, no apagamento horizontal
        sta COLUBK              ; cor do céu conforme a hora do dia
        lda SunColors,x
        sta COLUP1              ; cor do sol conforme a hora do dia
        lda RoadPos             ; uma de 5 fases, 4 pixels de diferença entre si
        lsr
        lsr
        cmp #5
        bcc RoadPhase
        sbc #5
RoadPhase:
        sta Temp                ; fase da junta da calçada na primeira faixa
        ldy #SkyFirstLine
; 08 (D08-10): as linhas 29..93 formam um único kernel contínuo, para que o sol
; (P1) possa descer da altura das nuvens até o horizonte.
AboveClouds:
        jsr SunStep             ; uma linha de céu liso, com o sol se for a vez dele
        cpy #CloudTop
        bne AboveClouds
        lda #0
        sta LoopCount           ; fileira de nuvem * 3
CloudRow:                       ; linhas 35..49, 3 linhas por fileira de nuvem
        jsr SunByte             ; bitmap do sol para esta linha (em A)
        ldx LoopCount
        sta WSYNC
        sta GRP1                ; 3
        lda CloudPF,x           ; as nuvens são Playfield: 3 bytes por fileira (RAM)
        sta PF0                 ; 10, antes do ciclo 22
        lda CloudPF+1,x
        sta PF1                 ; 17, antes de 28
        lda CloudPF+2,x
        sta PF2                 ; 24, antes de 38
        iny
        jsr SunStep             ; as outras duas linhas da fileira repetem o Playfield
        jsr SunStep
        lda LoopCount
        clc
        adc #3
        sta LoopCount
        cmp #15
        bne CloudRow            ; 5 fileiras
        jsr SunByte             ; linha 50: céu liso de novo
        sta WSYNC
        sta GRP1
        lda #0
        sta PF0
        sta PF1
        sta PF2
        lda #MountColor
        sta COLUPF
        lda #1                  ; GRP0 espera a escrita de GRP1 da linha seguinte
        sta VDELP0              ; (permite trocar a casa e o sol com uma escrita cada por linha)
        iny
SunLine:
        jsr SunStep
        cpy #MountTop
        bne SunLine
        lda HouseGfx            ; primeira linha da casa
        and XFinish             ; XFinish = $ff (casa visível) ou 0 (oculta)
        sta GRP0
        lda #0
        sta LoopCount           ; faixa de montanha
MountRow:                       ; linhas 76..93: montanhas (PF), casa (P0), sol (P1)
        jsr SunByte
        ldx LoopCount
        sta WSYNC
        sta GRP1                ; 3, e mostra também a linha da casa
        lda HouseColors,x
        sta COLUP0              ; 10
        lda MountPF0,x
        sta PF0                 ; 17, antes do ciclo 22
        lda MountPF1,x
        sta PF1                 ; 24, antes de 28
        lda MountPF2,x
        sta PF2                 ; 31, antes de 38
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
        lda HouseGfx,x          ; linha seguinte da casa
        and XFinish
        sta GRP0                ; atrasado: aparece a partir da faixa seguinte
        cpx #MountBands
        bne MountRow
        sta WSYNC               ; fim da linha 93
        lda #GrassColor         ; linha 94: grama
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
        sta HMCLR               ; só P0 e P1 podem se mover agora
        lda HmP1
        sta HMP1                ; ajuste fino do obstáculo/moeda, calculado no VBLANK
        lda Facing
        sta REFP0               ; o P0 volta a ser o skatista, virado para o lado certo
        ldx P1Kind
        lda P1Colors,x
        sta COLUP1              ; cor do obstáculo ou da moeda
        sta WSYNC               ; fim da linha 94
; ---- Posicionamento horizontal dos sprites do jogo, atrás da grama ----------------
; A cada strobe (RESPx) o sprite fica onde o feixe estiver. A posição desejada X
; vira (X+8) = 15*q + r: o laço "sbc #15" gasta 5 ciclos por passo (= 15 pixels),
; então o strobe cai no pixel 15*q + constante; o resto r vira o ajuste fino (HMxx,
; -7..+8 pixels), aplicado depois por HMOVE. É o mesmo cálculo de SetHorizPos.
        lda ScreenX             ; linha 95: posição do obstáculo, X+8 (HMOVE tardio)
        sec
        adc #8
ObsDivide:
        sbc #15
        bcs ObsDivide
        cmp ($80,x)             ; 8 ciclos em 3 bytes (só lê): RESP1 o mais tarde
        nop                     ; possível, SetHorizPos menos 2
        sta.w RESP1             ; no máximo no ciclo 73 (ScreenX = 152)
        sta WSYNC               ; fim da linha 95
        lda PlayerX             ; linha 96: o P0 volta para o skatista, mesma temporização
        sec
        adc #5                  ; 09: X+5, e RESP0 um ciclo depois que antes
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
        sta WSYNC               ; fim da linha 96
        IF >ObsDivide != >(ObsDivide+4)
          ERR                   ; os laços de divisão não podem cruzar página (mudaria o ciclo do strobe)
        ENDIF
        IF >SkaterDivide != >(SkaterDivide+4)
          ERR
        ENDIF
        lda Rows+10             ; linha 97 (D10-05): a coluna da barricada, na bola,
        sec                     ; mesma conta do obstáculo acima; +1 porque a bola
        adc #9                  ; fica um pixel à esquerda de um player para o mesmo strobe
BallDivide:
        sbc #15
        bcs BallDivide
        cmp ($80,x)
        nop
        sta.w RESBL
        sta WSYNC               ; fim da linha 97
        eor #7                  ; linha 98: ajuste fino da bola
        asl
        asl
        asl
        asl
        sta HMBL
        nop
        ldx #11                 ; HMOVE no ciclo 74, assim não aparece o "pente" preto
LateHmove:                      ; do HMOVE e as linhas de grama continuam grama
        dex
        bne LateHmove           ; 54 ciclos
        sta HMOVE               ; escrita no ciclo 74 (HMOVE tardio: por isso as posições usam X+8)
        sta WSYNC               ; fim da linha 98
        IF >BallDivide != >(BallDivide+4)
          ERR
        ENDIF
        IF >LateHmove != >*
          ERR
        ENDIF
; ---- Som (09): um canal por linha (99 e 100); cada metade tem menos de 70 ciclos.
; Canal 0 = efeitos (pulo, moedas, vida, batida, game over). A variável Sound
; guarda efeito*32 + quadros restantes; a cada quadro os quadros restantes caem
; 1 e o tom é montado pelas tabelas SoundTone/SoundMask/SoundPitch.
        lda Sound
        and #$1f                ; quadros restantes
        bne SoundOn
        sta Sound               ; acabou: qualquer efeito pode começar de novo
        beq SoundVol            ; sempre, A = 0 (volume zero)
SoundOn:
        dec Sound
        lda Sound
        lsr
        lsr
        lsr
        lsr
        lsr
        tax                     ; efeito 1..7
        lda Sound
        and SoundMask-1,x
        eor SoundPitch-1,x      ; a altura acompanha os quadros restantes
        sta AUDF0
        lda SoundTone-1,x
        sta AUDC0
        lda #SoundVolume
SoundVol:
        sta AUDV0
        sta WSYNC               ; fim da linha 99
; Canal 1 = música e alerta. Em jogo: música de abertura no 1º segundo do dia 1,
; depois silêncio, exceto o bipe de alerta nos últimos 10 s. Ao chegar em casa:
; melodia da chegada. No GAME OVER e no título: silêncio.
        ldx #0                  ; canal 1: as duas melodias e o alerta de tempo
        lda GameState
        beq InPlay
        lsr
        bcs AlertVol            ; 1: GAME OVER e 3: título são silenciosos
        lda SecFrames           ; chegou: melodia rápida durante o bloqueio de 1 s do FIRE
        lsr
        lsr                     ; 0..15, a última entrada é silêncio
        bpl Note                ; sempre
InPlay:
        lda TimeLeft
        cmp #$60                ; só o primeiro segundo do dia 1 tem 60 s
        bne AlertTime
        lda SecFrames
        lsr
        lsr
        lsr                     ; 8 notas, 8 quadros cada
        ora #16                 ; StartTune vem depois de Tune
Note:
        tay                     ; X continua 0: a entrada de silêncio muda o canal
        lda Tune,y
        beq AlertVol
        bne PlayTone            ; sempre
AlertTime:
        cmp #AlertSeconds+1     ; BCD 1..10: um bipe quando cada um desses segundos começa
        bcs AlertVol
        lda SecFrames
        cmp #AlertFrames
        bcs AlertVol
        lda Sound
        cmp #CrashSound-20      ; batida e GAME OVER silenciam o alerta
        bcs AlertVol
        lda #4
PlayTone:
        sta AUDF1
        ldx #SoundVolume
AlertVol:
        stx AUDV1               ; X = volume (0 = canal 1 mudo)
        sta WSYNC               ; fim da linha 101 (a linha ociosa extra foi para a bola)
        ldy #SkyKernelStart     ; a rua começa: Y = linha de jogo (61 na primeira passada)
        jmp NextLine
; 08: por classe de dia (Tier 0..4): relógio, segundos e limites do céu.
DayTime:
        .byte $60,$55,$50,$45,$40       ; tempo inicial em BCD
DaySeconds:
        .byte 60,55,50,45,40            ; o mesmo, em binário (usado pelo sol)
SkyAfternoon:                           ; "tarde" começa quando restam menos de 75 % do tempo
        .byte $46,$42,$38,$34,$31
SkyDusk:                                ; "entardecer": menos de 50 %
        .byte $31,$28,$26,$23,$21
SkyTwilight:                            ; "crepúsculo": menos de 25 %
        .byte $16,$14,$13,$12,$11
; Cores do skatista, uma por linha de TV (24 linhas; o bitmap repete cada linha de
; pixel duas vezes): linhas 0-3 vermelho ($46), 4-7 laranja ($2E), 8-15 vermelho
; ($46), 16-19 azul ($86), 20-21 amarelo ($1E), 22-23 branco ($0E). Como o P0
; troca COLUP0 a cada linha, o skatista é multicolorido.
Colors:                         ; só cores: não precisa de linhas zeradas em volta
        .byte $46,$46, $46,$46, $2E,$2E, $2E,$2E
        .byte $46,$46, $46,$46, $46,$46, $46,$46
        .byte $86,$86, $86,$86, $1E,$1E, $0E,$0E
; ---- Calçada (linhas de jogo 64-89) -----------------------------------------------
; Linhas 65..91 têm só o skatista (obstáculo >= 98, moeda >= 92), o que deixa
; tempo para a calçada: cinza com juntas inclinadas que rolam junto com o mundo.
; As juntas são Playfield: JointPF0/1/2 têm 8 entradas (fase 0..4 + faixa 0..3);
; a cada BandLines linhas a junta anda 4 px para a esquerda, formando a "/".
Sidewalk:                       ; durante a linha 64, Y = 64
        lda #LineColor
        sta COLUPF
        lda #BandLines
        sta LoopCount
        iny
        jsr SkaterLine          ; linha 65
        lda #WalkColor
        sta COLUBK              ; antes do ciclo 22
WalkLine:                       ; linhas 66..WalkEnd
        iny
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        sta WSYNC
        sta GRP0                ; 3
        stx COLUP0              ; 6
        ldx Temp                ; 9
        lda JointPF0,x
        sta PF0                 ; 16 (17 no máximo), antes de 22
        lda JointPF1,x
        sta PF1                 ; 23 (24), antes de 28
        lda JointPF2,x
        sta PF2                 ; 30 (31), antes de 38
        dec LoopCount
        bne WalkSame
        lda #BandLines          ; próxima faixa: 4 pixels à esquerda ("/")
        sta LoopCount
        inc Temp
WalkSame:
        cpy #WalkEnd
        bne WalkLine
        iny                     ; linha 89: borda inferior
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
        lda Temp                ; três faixas depois: de volta à fase do tracejado
        sec
        sbc #3
        sta LoopCount
        lda Rows+11             ; D10-05: a coluna da barricada ligada (2) ou desligada (0)
        sta ENABL
        lda #0                  ; D10-06: a coluna é preta, uma vala atravessando a rua
        sta COLUPF              ; (o PF fica desligado na rua, só a bola o usa)
        iny
        jsr SkaterLine          ; linha 90: rua
        lda #StreetColor
        sta COLUBK              ; antes do ciclo 22
        lda #DashTop
        sta Temp                ; fim do primeiro trecho da rua
        iny
        jsr SkaterLine          ; linha 91: sem tempo para mais nada
        jmp StreetNext

; SkaterLine: prepara a linha Y do skatista, mostra-a e retorna cedo nela.
; Usada nos trechos em que só o skatista muda (o resto da linha é feito pelo chamador).
SkaterLine:
        lda (ColorPtr),y
        tax
        lda (PosePtr),y
        sta WSYNC
        sta GRP0
        stx COLUP0
        rts


; =============================================================================
; PREPARAÇÃO DO QUADRO (roda no VBLANK)
; =============================================================================
; VBLANK: ponteiros dos dígitos do placar. BuildDigits: X = endereço na zero
; page de 3 bytes BCD, gera seis ponteiros para a fonte (cada dígito ocupa 8
; bytes: por isso o valor do dígito é multiplicado por 8).
Prepare:
        jsr PrepareScene
        ldx #Score
BuildDigits:
        ldy #0
DigitByte:
        lda $00,x
        and #$f0                ; dígito alto: (nibble << 4) >> 1 = dígito * 8
        lsr
        ora #<Font
        sta Digit,y
        lda $00,x
        and #$0f                ; dígito baixo * 8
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

; PrepareScene (VBLANK): pose, linhas do P1, HMP1 e estado do cenário.
PrepareScene:
        jsr PrepareGame
        ; HMP1 do obstáculo: mesma conta de SetHorizPos
        lda ScreenX
        sec
        adc #8                  ; 09: A = X+9, carry limpo: divide X+8 (HMOVE tardio)
HmDivide:
        sbc #15
        bcs HmDivide
        eor #7
        asl
        asl
        asl
        asl
        sta HmP1
        ; 08: a casa (D01-55/56): quad do P0, da borda direita até HouseLeft.
        ; XStart/XFinish são rascunho de colisão, livres até o Update.
        ; A casa só aparece quando restam 100 unidades ou menos (NearHouse); sua
        ; posição X = HouseLeft + 1,25 * unidades restantes, limitada a HouseRight.
        ldx #$ff
        stx DoorX               ; sem casa, sem porta
        inx                     ; X = 0: oculta
        lda #HouseLeft
        sta XStart
        jsr NearHouse
        bcc HouseReady
        dex                     ; X = $ff: visível
        lda #100
        ldy Distance
        bne HouseUnits          ; Distance alto = 1: exatamente 100 unidades
        lda Distance+1          ; BCD 00..99 para binário: subtrai 6 por dezena
        lsr
        lsr
        lsr
        lsr
        sta XStart
        asl
        adc XStart              ; carry limpo: dezenas*3
        asl
        sta XStart              ; dezenas*6
        lda Distance+1
        sec
        sbc XStart              ; BCD - 6*dezenas = binário
HouseUnits:
        sta XStart
        lsr
        lsr
        clc
        adc XStart              ; unidades * 1,25
        adc #HouseLeft          ; no máximo 129, carry limpo
        cmp #HouseRight
        bcc HouseInside
        lda #HouseRight
HouseInside:
        sta XStart              ; X do P0 (a casa)
        clc
        adc #HouseDoor
        sta DoorX               ; chegar a este X do skatista encerra o dia
HouseReady:
        stx XFinish             ; máscara da casa: $ff = desenhar, 0 = ocultar
        lda SunPos              ; 27 (topo das nuvens) .. 0 (posto)
        asl
        eor #$ff
        clc
        adc #90                 ; 89 - 2*posição: 35 .. 89 (oculto a partir de 88)
        sta SunTop
        lda GameState           ; a estrada pára junto com o mundo
        bne RoadStill
        lda RoadPos
        clc
        adc WorldStep
        cmp #RoadPeriod
        bcc RoadKeep
        sbc #RoadPeriod
RoadKeep:
        sta RoadPos             ; rolagem da rua (juntas da calçada e tracejado)
RoadStill:
        inc CloudTick           ; as nuvens andam para a esquerda, 4 px de cada vez, todas as
        lda CloudTick           ; fileiras no mesmo quadro (uma fileira por quadro as fazia
        and #CloudFrames        ; tremer durante cinco quadros)
        bne CloudStill
        lda Active              ; não enquanto o obstáculo está cortado numa borda, que é
        beq CloudNow            ; o VBLANK mais longo: tenta de novo no quadro seguinte
        lda ObstacleX
        cmp #153
        bcc CloudNow
        dec CloudTick
        bcs CloudStill          ; sempre
CloudNow:
        ldx #12                 ; cinco fileiras de três bytes
CloudMove:                      ; gira o anel de 20 blocos um bloco para a esquerda
        lda CloudPF,x
        and #$10                ; bloco 0 (bit 4 de PF0) vai para o bloco 19
        cmp #$10                ; (carry = bit que sai)
        ror CloudPF+2,x
        rol CloudPF+1,x
        ror CloudPF,x
        dex
        dex
        dex
        bpl CloudMove
CloudStill:
        rts
; NearHouse: carry ligado quando restam 100 unidades ou menos (a casa aparece e
; deixam de nascer obstáculos e moedas, D01-57).
NearHouse:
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
; Montanhas: PF0/PF1/PF2 das 6 faixas de 3 linhas, de cima para baixo. É a
; metade esquerda; a direita repete o mesmo desenho (CTRLPF não espelha).
MountPF0:                       ; faixa de cima primeiro; duas cópias da mesma faixa
        .byte $00,$00,$80,$c0,$e0,$f0
MountPF1:
        .byte $40,$e0,$f0,$f8,$ff,$ff
MountPF2:
        .byte $00,$10,$3c,$7e,$ff,$ff
HouseGfx:                       ; telhado, beirais, paredes, janelas, porta (+ uma linha vazia)
        .byte %00011000,%01111110,%11111111,%01111110,%01011010,%01100110,0
HouseColors:
        .byte $44,$46,$42,$1c,$1c,$1c
; SunStep: mostra a linha Y do sol e retorna cedo nela (usada nas linhas de céu
; em que só o sol muda).
SunStep:
        jsr SunByte
        sta WSYNC
        sta GRP1                ; 3
        iny
        rts
; SunByte: devolve em A o bitmap do sol para a linha Y (0 fora do sol); usa X.
; O sol some atrás da montanha a partir de SunClip.
SunByte:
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

; ---- PrepareGame: pose do skatista e conteúdo do P1 ------------------------------
; O desenho do skatista é uma tabela de 24 linhas, com zeros em volta. Um
; ponteiro é "enviesado" (deslocado para trás por P0Top) para que, no kernel, o
; número da linha de TV Y sirva diretamente de índice: (PosePtr),Y = linha Y-P0Top
; do desenho. Fora das 24 linhas lê-se zero (nada é desenhado).
PrepareGame:
        ; Cada tabela de 24 linhas tem vizinhas em branco em toda a faixa visível.
        ; Desloca os dois ponteiros para que uma linha física indexe a pose direto.
        lda PlayerY
        sec
        sbc PlayerZ             ; subir no pulo = desenhar mais para cima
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
        lda Protection          ; invulnerável após uma batida: o skatista pisca
        beq ShowPlayer
        eor #$ff
        clc
        adc #91                  ; decorrido = 90 - Protection
        and #4                  ; pisca em intervalos de 4 quadros
        beq ShowPlayer
        lda #<Blank             ; "quadro apagado": usa a pose vazia
        sta PosePtr
        lda #>Blank
        sta PosePtr+1
ShowPlayer:
        lda #0
        sta ScreenX
        sta P1Top               ; linhas inativas, zeradas abaixo
        ldx #11
ClearRows:
        sta Rows,x
        dex
        bpl ClearRows
        ldx ObstacleType
        stx P1Kind
        ; D07-26: a moeda é um "$" no P1. Com um buraco na tela os dois se
        ; alternam, um quadro cada (cintilação de 30 Hz). D10-05: a barricada é
        ; uma coluna na bola (a rua inteira), então a moeda fica com o P1 só para ela.
        lda Active
        beq CoinOnly
        lda ObstacleX            ; D10-05: sem corte parcial nas bordas: o buraco e a
        cmp #$f8                 ; coluna ficam inteiros em X 0 ou 152
        bcs EdgeLeft
        cmp #153
        bcc EdgeSet
        lda #152
        bne EdgeSet              ; sempre
EdgeLeft:
        lda #0
EdgeSet:
        sta ScreenX
        txa
        beq HoleOnP1
        lda ScreenX              ; barricada: X da coluna e ENABL
        sta Rows+10
        lda #2
        sta Rows+11             ; ENABL = 2: bola ligada
        lda #127                 ; D10-07: o P1, preto, cobre as linhas amarelas do tracejado da
        sta P1Top                ; vala (127..132), salvo se a moeda estiver com o P1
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
        lda CloudTick           ; conta todos os quadros
        lsr
        bcc PrepareObstacle     ; quadros pares: o buraco; ímpares: a moeda
ShowCoin:
        lda CoinType
        clc
        adc #2
        sta P1Kind              ; 2 = moeda comum, 3 = especial (índice de P1Colors)
        lda CoinY
        clc
        adc #16                  ; 8 linhas, base em CoinY+23 como as rodas
        sta P1Top
        lda CoinX                ; 1..151: nunca cortada
        sta ScreenX
        ldy #19                  ; CoinShape termina 19 bytes depois de HoleBitmap
        ldx #7
        jsr CopyBitmap
        rts
PrepareObstacle:                ; só o buraco
        lda ObstacleY
        clc
        adc #22
        sta P1Top
        ldy #9                  ; linhas 0..9 de HoleBitmap (as duas últimas são vazias)
        ldx #9
CopyBitmap:                     ; X = última linha, Y = seu deslocamento em HoleBitmap
        lda HoleBitmap,y
        sta Rows,x
        dey
        dex
        bpl CopyBitmap
        rts
P1Colors:                       ; índice = P1Kind
        .byte $00,$00            ; buraco preto, listra preta da vala
        .byte $1e,$ae            ; moeda dourada (40), ciano (100)
HoleBitmap:                     ; elipse cheia e achatada, 8 linhas dentro da caixa de 12 (D08-09)
        .byte %00000000,%00000000,%00111100,%01111110,%11111111,%11111111
        .byte %11111111,%11111111,%01111110,%00111100,%00000000,%00000000
CoinShape:                      ; "$", linha de cima primeiro (D07-26)
        .byte %00011000,%01111110,%11011000,%01111100
        .byte %00011110,%00011011,%01111110,%00011000
; Endereços das quatro poses (índice = CurrentPose).
PoseLow:
        .byte <Normal,<Impulse,<Jump,<Fall
PosePages:
        .byte >Normal,>Impulse,>Jump,>Fall


; =============================================================================
; LÓGICA DO JOGO (roda no overscan, durante a calçada inferior)
; =============================================================================
; ---- InitGame / InitDay -----------------------------------------------------------
; Jogo novo: compartilhado por Reset, pela chave RESET e pelo reinício por FIRE
; depois do GAME OVER (D06-14). Cai em InitDay.
; Copia NewGameValues (dia 1, 3 vidas, pontos zero, semente dos obstáculos e das
; moedas) para as variáveis que vão de Day em diante.
InitGame:
        ldx #8
NewGameLoop:
        lda NewGameValues,x
        sta Day,x
        dex
        bpl NewGameLoop
; Início de um dia. Pontos, vidas, dia e os dois geradores continuam. FIRE e
; RESET são tratados como "segurados", para que o aperto que inicia o dia não
; pule nem reinicie de novo (TC12, TC13).
InitDay:
        lda #0
        ldx #RamEnd-PlayerX-1
ClearGame:                      ; zera todo o estado do dia (PlayerX..RamEnd)
        sta PlayerX,x
        dex
        bpl ClearGame
        sta Sound
        lda #StartX     ; D07-17
        sta PlayerX
        lda #96         ; PlayerY = 96
        sta PlayerY
        lda #JumpDuration       ; começa no chão
        sta JumpAge
        lda #CoinTriggerStart
        sta CoinTrigger
        lda #StartDistanceHi    ; distância inicial: 1000 unidades
        sta Distance
        lda #$80
        sta FireHeld
        lda #1
        sta ResetHeld
        ldx Day                  ; BCD 1..99: do dia 5 em diante o Tier é 4
        dex
        cpx #4
        bcc TierReady
        ldx #4
TierReady:
        stx Tier
        lda #$ff
        sta DoorX
        lda DayTime,x            ; max(40, 60 - 5*(dia-1)) s (D01-41)
        sta TimeLeft
        lda #SunSteps
        sta SunPos
        rts

; ---- Update: a lógica de um quadro -------------------------------------------------
; Chamada uma vez por quadro, na calçada inferior (e no Reset). Ordem: RESET,
; FIRE, estado do jogo; se jogando: queda/proteção, movimento e pulo, relógio e
; velocidade do mundo, obstáculos, moedas, fim do dia, escolha da pose.
Update:
        ; RESET tem a prioridade mais alta (D01-47): reinicia na borda de subida do aperto.
        lda SWCHB
        and #1                   ; 0 = apertado
        bne ResetUp
        lda ResetHeld
        bne CheckState          ; ainda segurado: não reinicia de novo
        jsr InitGame
        jsr ReadFire             ; um único InitGame por quadro, em todos os caminhos
        jmp FreshStep
ResetUp:
        lda #0                   ; 09: era 1 aqui, então o RESET nunca reiniciava
        sta ResetHeld
CheckState:
        jsr ReadFire
        lda GameState
        beq Playing
        cmp #2                   ; chegou: o FIRE só vale depois de 1 s (D08-04)
        bne Ended
        lda SecFrames
        cmp #SecondFrames
        bcs Ended
        inc SecFrames
        rts
Ended:
        lda FireEdge             ; mundo congelado até FIRE ou RESET
        bne Restart
        rts
Restart:
        lda GameState
        cmp #2
        beq NextDay             ; chegou -> próximo dia
        cmp #1
        bne NewGame             ; (estado 3) título -> jogo novo
ToTitle:                         ; depois do GAME OVER e na ligação
        jsr InitGame             ; FIRE continua "segurado": só um novo aperto inicia
        lda #3
        sta GameState
        rts
NewGame:                         ; a partir do título
        jsr InitGame             ; zera FireEdge; FIRE continua segurado
        jmp FreshStep
NextDay:
        jsr InitDay
; Primeira atualização de um jogo/dia novo: só o que Playing pode fazer a partir
; daquele estado (sem pulo, obstáculo ou moeda ainda), para que o quadro de
; reinício seja barato (D07-22).
FreshStep:
        lda SWCHA
        sta JoyState
        jsr MoveJoystick
        jsr Clocks
        lda WorldStep
        sta WorldGap
        jmp PoseStart
; --- Jogando ---------------------------------------------------------------------
Playing:
        lda PlayerX              ; guarda a posição do quadro anterior (a colisão usa)
        sta OldX
        lda PlayerY
        sta OldY
        lda PlayerZ
        sta OldZ
        lda SWCHA
        sta JoyState
        lda FallLeft
        beq CheckProtection
        dec FallLeft            ; em queda: o skatista fica parado, o mundo continua
        bne World
        lda Lives               ; a queda acabou: ainda há vidas?
        bne Recover
        lda #1                   ; última vida perdida: GAME OVER depois da queda
        jmp EndRun
Recover:
        lda #90                 ; 90 quadros (1,5 s) de invulnerabilidade, piscando
        sta Protection
        bne Control
CheckProtection:
        lda Protection
        beq Control
        dec Protection
Control:
        jsr MoveJoystick
; Pulo: JumpAge conta 0..33 durante o pulo e vale 34 (JumpDuration) no chão.
; FIRE (só na borda de subida) começa um pulo se estiver no chão. A altura
; vem da tabela Heights.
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
        jsr Clocks               ; define WorldStep a partir do X atual
; Geração de obstáculos: sem obstáculo ativo, soma WorldStep ao espaço andado.
; O espaço mínimo entre obstáculos é 32 px nos dias 1 e 2 e cai 8 px por classe
; de dia depois (24, 16, 8 a partir do dia 5), D10-01.
        lda Active
        bne AdvanceObstacle
        lda WorldGap             ; 07: o espaço é medido em pixels de mundo
        clc
        adc WorldStep
        sta WorldGap
        lda Tier                ; D10-01: dias 1 e 2 mantêm 32 px, depois 8 px a menos
        sec                     ; por classe de dia: 32, 32, 24, 16, 8 (dia 5 em diante)
        sbc #1
        bcs GapTier
        lda #0
GapTier:
        asl
        asl
        asl                     ; 8 * max(Tier-1, 0)
        clc
        adc WorldGap
        cmp #32
        bcc SelectPose
        jsr NearHouse
        bcs SelectPose          ; 08: nenhum obstáculo novo perto da casa (D01-57)
        lda #0                  ; nasce um obstáculo na borda direita
        sta WorldGap
        sta PassState
        lda #1
        sta Active
        lda #159
        sta ObstacleX
; Gerador pseudoaleatório (LFSR de 8 bits, polinômio $B8): desloca à direita e,
; se saiu um 1, faz XOR com $B8. Bit 0 do resultado = tipo (0 buraco, 1
; barricada); bits 1-2 = pista do buraco.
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
        lda ObstacleX           ; o obstáculo anda para a esquerda junto com o mundo
        sec
        sbc WorldStep
        sta ObstacleX
        jsr Sweep               ; teste de colisão e de pulo válido
        lda ObstacleX            ; sumiu quando está em 160..248 (à esquerda de -7)
        cmp #$f9
        bcs SelectPose
        cmp #160
        bcc SelectPose
        lda #0
        sta Active
        sta WorldGap            ; o espaço até o próximo começa a contar daqui
SelectPose:
        jsr UpdateCoin
        jsr CheckEnd
; Pose: 3 = queda; 2 = pulo; no chão alterna 0/1 (pedalar) enquanto anda.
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

; ---- Sweep: colisão entre o skatista e o obstáculo -------------------------------
; Como o mundo anda 1 ou 2 px por quadro e o skatista também se move, um teste
; só da posição final poderia "atravessar" o obstáculo. Por isso o movimento
; relativo no quadro é dividido em duas metades (t=0..1/2 e 1/2..1) e cada
; metade é testada contra a caixa. Coordenadas "enviesadas": d = O - X + 8.
; O obstáculo bate quando BoxLeft < d < BoxRight (desigualdade estrita).
; A posição relativa em X nunca aumenta. As desigualdades estritas, no meio-quadro
; aberto, rejeitam toques isolados de borda ou de canto. A altura varia
; linearmente: o mínimo em cada metade ocupada é a menor das alturas das pontas.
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
        bcc InRange             ; só testa quando está a menos de 17 px de distância
FarAway:
        rts
InRange:
        sta XFinish              ; O-X+8 no fim do quadro
        lda ObstacleX
        sec
        sbc OldX
        clc
        adc #8
        clc
        adc WorldStep            ; O anterior = O atual + passo (1 ou 2)
        sta XStart               ; O-X+8 no início do quadro
        clc
        adc XFinish              ; ponto médio, em dobro e enviesado
        tax
        lda #0
        sta FirstHalf
        sta SecondHalf
        lda XStart              ; metade 1: início dentro da caixa e ponto médio < BoxRight?
        cmp #BoxLeft
        bcc CheckSecond
        beq CheckSecond
        cpx #BoxRight*2
        bcs CheckSecond
        inc FirstHalf
CheckSecond:
        cpx #BoxLeft*2          ; metade 2: ponto médio > BoxLeft e fim < BoxRight?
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
        rts                     ; não se tocam em X: nada a fazer
; Eixo Y (profundidade da rua): o buraco só atinge quem está em sua pista; a
; barricada (D10-05) cobre a rua toda e ignora a pista.
CheckVertical:
        lda ObstacleType
        bne VerticalOverlap     ; D10-05: a coluna da barricada ignora a pista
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
        bcs Invalidate          ; em outra pista: sem batida e o pulo não vale pontos
VerticalOverlap:
        lda Protection          ; invulnerável ou caindo: não bate de novo
        bne Invalidate
        lda FallLeft
        bne Invalidate
        ldx ObstacleType
        beq CheckHoleHeight
        lda JumpAge             ; barricada: bate se estiver no chão (JumpAge = 34)
        cmp #JumpDuration
        bcs Impact
        bcc CheckPass           ; no ar: passa
CheckHoleHeight:                ; buraco: precisa estar a pelo menos HoleZ de altura
        lda PlayerZ             ; (nas duas pontas de cada metade que ocupa a caixa)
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
; PassState acompanha um "cruzamento válido": 0 esperando, 1 cruzando de frente,
; 2 inválido ou já encerrado. Pulo válido = entrar na caixa pela frente e sair
; pelo outro lado sem bater: vale JumpPoints (+10), uma vez por obstáculo.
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
        ; Quando X sai estritamente antes de t=1, a tangência tardia em Y é irrelevante.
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
        lda #JumpPoints          ; pulo válido: +10 uma vez por obstáculo (D06-10)
        ldy #0
        jsr AddScore
Invalidate:
        lda #2
        sta PassState
SweepDone:
        rts
; Impact: uma batida. Tira exatamente uma vida (D06-12), começa a queda (15
; atualizações com o skatista congelado), zera a altura e toca o som de batida.
Impact:
        dec Lives                ; exatamente uma vida por batida (D06-12)
        lda #15
        sta FallLeft
        lda #JumpDuration
        sta JumpAge
        lda #0
        sta PlayerZ
        sta PosePhase
        lda #2
        sta PassState
        lda #CrashSound          ; só o GAME OVER o supera, e o mundo fica congelado então
        sta Sound
        rts


; ---- UpdateCoin: moedas ------------------------------------------------------------
; 06.6: uma moeda por vez (D06-05). Ela nasce quando o obstáculo alcança
; CoinTrigger (56..119), então entra pela borda direita pelo menos 36 px longe de
; qualquer obstáculo e anda com o mundo. É coletada só no chão, não durante a
; queda (nem no quadro da batida: o dano vem primeiro, D06-08/09).
UpdateCoin:
        lda CoinActive
        bne MoveCoin
        lda Active
        beq CoinDone
        jsr NearHouse
        bcs CoinDone            ; e nenhuma moeda nova perto da casa
        lda CoinTrigger          ; cruzado nesta atualização: O <= gatilho < O+passo
        sec
        sbc ObstacleX
        cmp WorldStep
        bcs CoinDone
; Nasce uma moeda. Gerador próprio (LFSR igual ao dos obstáculos, outra
; semente): semente < 52 = especial (51 de 255 valores = exatamente 20 %).
; Os bits baixos escolhem a pista, e os altos, o gatilho da moeda seguinte.
        lda CoinSeed
        lsr
        bcc CoinSeedReady
        eor #$b8
CoinSeedReady:
        sta CoinSeed
        ldx #0
        cmp #52                  ; sementes 1..51 de 255: exatamente 20% especiais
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
        sta CoinTrigger          ; próximo gatilho: 56..119
        inc CoinActive
        rts
MoveCoin:
        lda CoinX
        sec
        sbc WorldStep
        sta CoinX
        beq CoinGone            ; chegou a 0: saiu pela esquerda
        bcc CoinLeft
        lda FallLeft            ; em queda: não coleta
        bne CoinDone
        lda JumpAge              ; pular sobre a moeda não a coleta
        cmp #JumpDuration
        bne CoinDone
        lda PlayerY              ; PlayerY em [CoinY-8, CoinY+8)
        sec
        sbc CoinY
        clc
        adc #8
        cmp #16
        bcs CoinDone
        ldx CoinType             ; sobreposição em X: [CoinX, CoinX+l) e [PlayerX, PlayerX+8)
        lda CoinX
        sec
        sbc PlayerX
        clc
        adc #7
        cmp #15                  ; 7 + largura da moeda
        bcs CoinDone
        lda CoinSounds,x
        jsr PlaySound            ; preserva X
        lda CoinPointsLow,x      ; coletada: soma 40 ou 100 pontos
        ldy CoinPointsHigh,x
        jsr AddScore
CoinGone:
        lda #0
        sta CoinActive
CoinDone:
        rts
CoinLeft:
        lda #0                   ; um passo de 2 pixels pode passar de zero
        sta CoinX
        beq CoinGone

; ---- Clocks: velocidade do mundo, distância e tempo ---------------------------------
; 07: velocidade do mundo a partir do X do skatista (D07-03/05), distância (D07-04)
; e tempo (D07-07). Os dois param em zero. Roda em toda atualização de jogo,
; inclusive durante quedas e proteção (D07-08).
; O mundo anda em quartos de pixel: PixelRate = 4, 5 ou 6 por quadro (1,0, 1,25 ou
; 1,5 px). PixAcc guarda o resto; WorldStep = parte inteira (1 ou 2).
; A distância cai UnitRate/12 unidades por quadro (3, 4 ou 6), o que dá 15, 20
; ou 30 unidades por segundo nas zonas lenta, média e rápida.
Clocks:
        ldx #0
        lda PlayerX
        cmp #SlowEnd
        bcc ZoneReady
        inx
        cmp #MediumEnd
        bcc ZoneReady
        inx                     ; X = zona 0 (lenta), 1 (média) ou 2 (rápida)
ZoneReady:
        lda PixAcc
        clc
        adc PixelRate,x
        tay
        and #3
        sta PixAcc              ; resto em quartos de pixel
        tya
        lsr
        lsr
        sta WorldStep            ; 1 ou 2, nunca 0
        lda UnitAcc
        clc
        adc UnitRate,x
        cmp #UnitSize
        bcc KeepUnit
        sbc #UnitSize           ; fechou uma unidade de distância
        sta UnitAcc
        lda Distance
        ora Distance+1
        beq ClockSecond         ; já está em zero
        sed                     ; subtração em BCD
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
ClockSecond:                    ; conta quadros; a cada 60, desconta um segundo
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
        sta TimeLeft            ; um segundo a menos (BCD)
        cld
        lda SunRem               ; SunPos = segundos restantes * SunSteps / duração do dia
        sec                      ; (divisão de Bresenham: SunPos cai SunSteps vezes
        sbc #SunSteps            ; durante o dia, em intervalos regulares)
        bcs SunKeep
        ldx Tier
        adc DaySeconds,x         ; carry limpo
        dec SunPos
SunKeep:
        sta SunRem
ClockDone:
        rts

; ---- CheckEnd: o dia terminou? -----------------------------------------------------
; Prioridade (D01-47): uma queda fatal se completa; depois a chegada; depois o
; tempo (D07-15).
; Chegada: o skatista alcança a porta da casa (DoorX) ou a distância chega a 0.
; Bônus: 200 + 10 por segundo restante, e o dia avança (máximo 99).
CheckEnd:
        lda Lives
        beq EndDone             ; sem vidas: a queda decide o GAME OVER
        lda PlayerX              ; 08: no meio da casa (D08-14)...
        cmp DoorX                ; coluna calculada com a imagem, neste quadro
        bcs AtHome
        lda Distance             ; ...ou com a distância em zero (D01-58)
        ora Distance+1
        bne CheckTime
AtHome:
        lda #0
        sta SecFrames            ; bloqueia o FIRE por 1 s
        sed
        lda Day
        clc
        adc #1
        cld
        bcs DayKept              ; fica em 99
        sta Day
DayKept:
        lda TimeLeft             ; 200 + 10 por segundo restante (BCD)
        lsr                      ; dezenas de segundos = centenas do bônus (+2)
        lsr
        lsr
        lsr
        clc
        adc #2
        tay
        lda TimeLeft
        asl                      ; unidades de segundo = dezenas do bônus
        asl
        asl
        asl
        jsr AddScore
        lda #2
        bne EndRun
CheckTime:
        lda TimeLeft
        bne EndDone
        lda #1                   ; anoiteceu: GAME OVER (D01-43)
EndRun:
        sta GameState
        lsr                      ; 1: GAME OVER (carry); 2: chegou, só melodia
        bcc Arrival
        lda #OverSound
        sta Sound
Arrival:
        lda #0
        sta Protection           ; nunca congela num quadro "apagado" do pisca
EndDone:
        rts

; Lenta, média, rápida. Quartos de pixel por quadro: 1,0, 1,25, 1,5 (D07-05).
; Unidades de distância/12 por quadro: 15, 20 e 30 unidades por segundo (D01-39).
        IFCONST FORCE_SLOW       ; só na compilação de teste: 1 px por quadro herdado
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

; ---- ReadFire: o botão FIRE ---------------------------------------------------------
; INPT4 bit 7 = 0 quando apertado. FireHeld (bit 7) = está apertado;
; FireEdge (bit 7) = foi apertado neste quadro (não estava no anterior).
ReadFire:
        lda INPT4
        and #$80
        eor #$80                ; agora 1 = apertado
        tax
        eor FireHeld
        and #$80                ; mudou?
        stx FireHeld
        and FireHeld            ; e agora está apertado: é a borda de subida
        sta FireEdge
        rts

; ---- AddScore: soma pontos ------------------------------------------------------------
; Soma A (BCD dezenas/unidades) e Y (BCD milhares/centenas) a Score, saturando
; em 999999 (D06-11). Cada limiar de 2000 pontos dá uma vida, até MaxLives; um
; limiar atingido no máximo é consumido (TC10). Os prêmios têm no máximo 100
; pontos, então uma chamada cruza no máximo um limiar. Depois de 998000 não
; sobra limiar (R01-12).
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
        lda #$99                ; estourou 999999: satura
        sta Score
        sta Score+1
        sta Score+2
CheckLife:
        lda Score+1              ; Score/100 >= NextLife ? (comparação binária de BCD)
        cmp NextLife+1
        lda Score
        sbc NextLife
        bcc ScoreDone
        lda Lives
        cmp #MaxLives
        bcs ConsumeLife
        inc Lives
        lda #LifeSound           ; só o jogo que pontua chega aqui; um som de chegada ou
        sta Sound                ; de batida do mesmo quadro é definido depois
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
        lda #$ff                 ; depois de 998000: sem mais limiares
        sta NextLife
        sta NextLife+1
ScoreDone:
        rts

; PlaySound: A = efeito*32 + quadros. Só substitui o som atual se for maior ou
; igual (efeito de número maior tem prioridade). Preserva X e Y.
PlaySound:
        cmp Sound
        bcc KeepSound
        sta Sound
KeepSound:
        rts
CoinSounds:
        .byte CoinSound,SpecialSound
; Altura do pulo (PlayerZ, em pixels) por quadro, JumpAge 0..34: sobe até 10 px,
; fica no topo e desce; cada valor dura 3 quadros.
Heights:
        .byte 0,0,0,3,3,3,8,8,8,9,9,9,10,10,10
        .byte 10,10,10,10,10,10,10,9,9,9,8,8,8,3,3,3,1,1,1,0

; ---- MoveJoystick: lê o joystick e move o skatista ----------------------------------
; SWCHA: bit 7 = direita, 6 = esquerda, 5 = baixo, 4 = cima (0 = apertado).
; Trava durante a queda. Limites: X de 0 a MaxX, Y de 72 a 144.
MoveJoystick:
        lda #0
        sta MoveFlag
        lda FallLeft            ; travado durante a queda
        bne MoveExit
        lda JoyState
        asl                     ; C = bit da direita, N = bit da esquerda (0 = apertado)
        bcs NotRight
        bpl Vertical            ; os dois apertados: ignora
        ldx PlayerX
        cpx #MaxX               ; limite direito (D07-17)
        bcs Vertical
        inc PlayerX
        lda #0                  ; REFP0 = 0: olhando para a direita
        beq Turned
NotRight:
        bmi Vertical            ; nenhum
        ldx PlayerX
        beq Vertical
        dec PlayerX
        lda #8                  ; REFP0 = 8: espelhado, olhando para a esquerda
Turned:
        sta Facing
        inc MoveFlag
Vertical:
        lda JoyState
        and #$30
        cmp #$10                ; só baixo
        bne NotDown
        lda PlayerY
        cmp #$90                ; limite de Y: 144
        bcs MovePhase
        inc PlayerY
        bne Moved               ; sempre
NotDown:
        cmp #$20                ; só cima
        bne MovePhase
        lda PlayerY
        cmp #$49                ; limite de Y: 72
        bcc MovePhase
        dec PlayerY
Moved:
        inc MoveFlag
MovePhase:
        lda MoveFlag
        bne MoveExit
        sta PosePhase           ; parado: A = 0 reinicia o ciclo da pedalada
MoveExit:
        rts

; =============================================================================
; TABELAS DE DADOS
; =============================================================================
; Cores do céu e do sol para dia, tarde, entardecer e crepúsculo (D07-11).
SkyColors:
        .byte SkyColor,$98,$36,$64
SunColors:
        .byte $1e,$1c,$2a,$34
SunShape:                       ; o sol: disco de 10 linhas
        .byte $18,$3c,$7e,$ff,$ff,$ff,$ff,$7e,$3c,$18
; Nuvens: duas (Playfield repetido), fofas e com base reta, cinco fileiras de 3
; linhas, em deriva.
; Tracejado da rua: 8 px acesos, 12 apagados. A fase p+1 fica 4 px à esquerda
; da fase p (5 fases = 20 px de período).
DashPF0:
        .byte $30,$10,$80,$c0,$60
DashPF1:
        .byte $63,$c6,$8c,$18,$31
DashPF2:
        .byte $18,$8c,$c6,$63,$31
; Juntas da calçada: 4 px a cada 20. Índice = fase (0..4) + faixa (0..3).
JointPF0:
        .byte $10,$00,$80,$40,$20,$10,$00,$80
JointPF1:
        .byte $42,$84,$08,$10,$21,$42,$84,$08
JointPF2:
        .byte $08,$84,$42,$21,$10,$08,$84,$42
; Barra de distância: n bits baixos e n bits altos (n = 0..8).
LowBits:
        .byte $00,$01,$03,$07,$0f,$1f,$3f,$7f,$ff
HighBits:
        .byte $00,$80,$c0,$e0,$f0,$f8,$fc,$fe,$ff
; ---- Textos e fonte ----------------------------------------------------------------
; Fonte do placar: 10 dígitos x 8 bytes, linha 0 = embaixo, linha 7 não usada (06.5).
; 09: os três textos preenchem o espaço antes da fonte, na página dela. Os textos
; e a fonte precisam estar na MESMA página de 256 bytes porque os ponteiros de
; Digit só têm o byte baixo alterado (o byte alto é sempre >Font).
        IF . > $fc02
          ERR                   ; o código cresceu até os textos: mova as tabelas para depois das poses
        ENDIF
        ORG $fc02,0
; Cada texto tem 6 sprites de 7 linhas; cada sprite mostra DUAS letras 3x7
; (3 pixels de largura cada). As linhas estão de baixo para cima. Os textos
; ficam a 7 bytes de distância um do outro (ver ShowMessage).
Message:                        ; linha de baixo primeiro, 7 bytes por sprite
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
Lost:                           ; D09-10, mesmas letras 3x7
        .byte %01000100,%10101010,%10101010,%10101010,%10101010,%10101010,%10100100   ; VO
        .byte %01101110,%10001000,%10001000,%10001100,%10001000,%10001000,%01101110   ; CE
        .byte %00001000,%00001000,%00001000,%00001100,%00001010,%00001010,%00001100   ;  P
        .byte %11101010,%10001010,%10001100,%11001100,%10001010,%10001010,%11101100   ; ER
        .byte %11001110,%10101000,%10101000,%10101100,%10101000,%10101000,%11001110   ; DE
        .byte %11100100,%10100000,%10100100,%10100100,%10100100,%10100100,%10100100   ; U!
        ALIGN 128
Font:                           ; dígitos 0 a 9, 8 bytes cada (linha de baixo primeiro)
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
          ERR                   ; ShowMessage mantém o byte alto da fonte
        ENDIF

; Letras D, I, A (para "DIA nn") e um espaço, na mesma página da fonte.
GlyphD:                         ; mesma página da Font, linha de baixo primeiro
        .byte %01111000,%01000100,%01000100,%01000100,%01000100,%01000100,%01111000,%00000000
GlyphI:
        .byte %00111000,%00010000,%00010000,%00010000,%00010000,%00010000,%00111000,%00000000
GlyphA:
        .byte %01000100,%01000100,%01111100,%01000100,%01000100,%00101000,%00010000,%00000000
GlyphSpace:                     ; as linhas zeradas antes da primeira pose
        ds PoseLead,0
        IF >Font != >(GlyphSpace+7)
          ERR
        ENDIF
; ---- Sprites do skatista ---------------------------------------------------------
; Cada pose tem 12 linhas de pixels de 8 bits, cada uma repetida duas vezes (24
; linhas de TV), de cima (cabeça) para baixo (rodas do skate). O 1 = pixel aceso;
; a cor de cada linha vem de Colors. Antes e depois de cada pose há zeros, para
; que as linhas fora do desenho sejam em branco (ver PrepareGame).
Normal:                         ; pose 0: no chão
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011010,%11011010, %00011000,%00011000
        .byte %00111100,%00111100, %11000011,%11000011
        .byte %11111111,%11111111, %01000010,%01000010

; Impulso: mesma cabeça, tronco, braços, shape e rodas; a silhueta muda
; somente na calça/perna, evitando animar o corpo. Alternar Normal/Impulso dá a impressão de pedalar.
        ds PoseGap,0
Impulse:                        ; pose 1
        .byte %00111100,%00111100, %01111110,%01111110
        .byte %00111100,%00111100, %00111110,%00111110
        .byte %00011000,%00011000, %01111100,%01111100
        .byte %11011100,%11011100, %00011000,%00011000
        .byte %00111100,%00111100, %11001100,%11001100
        .byte %11111111,%11111111, %01000010,%01000010

        ds PoseGap,0
Jump:                           ; pose 2: no ar (mesmo desenho compacto, em decimal)
        .byte 60,60,126,126,60,60,62,62,24,24,126,126,219,219,60,60,102,102,60,60,255,255,66,66
JumpEnd:
        ds BlankGap,0
Fall:                           ; pose 3: caído; as 14 primeiras linhas ficam vazias
        .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,60,60,126,126,120,120,239,239,66,66
        ds PoseGap,0
Blank = JumpEnd-61              ; pisca: as linhas 61..171 leem 111 zeros
; ---- Arrived: textos do HUD ----------------------------------------------------------
; "UFA CHEGUEI!" (D07-23) e, desde a Etapa 09, o título e "VOCE PERDEU!", com o
; kernel de 48 pixels: duas letras 3x7 por sprite, 7 bytes cada. Os três textos
; ficam na página da fonte, então só os bytes baixos dos ponteiros dos dígitos
; mudam. Chamada na linha 8 do HUD; retorna depois do fim da linha 22.
; Estado 3 = título ("SKATE ACTION"); 1 = GAME OVER ("VOCE PERDEU!"); 2 = chegou:
; "UFA CHEGUEI!" no 1º segundo e depois alterna, a cada 64 quadros, com
; "DIA nn" (o número do próximo dia).
Arrived:
        ldx #<Title
        lda GameState
        cmp #2
        beq ArrivedScreen
        bcs ShowMessage          ; 3: título (D09-01)
        ldx #<Lost               ; 1: GAME OVER, por vidas ou pelo anoitecer (D09-10)
        bcc ShowMessage          ; sempre
ArrivedScreen:
        ldx #<Message
        lda SecFrames            ; linha 8: só a mensagem durante o bloqueio do FIRE
        cmp #SecondFrames
        bcc ShowMessage
        lda CloudTick            ; depois, 64 quadros cada
        and #64
        beq ShowMessage
        sta WSYNC                ; fim da linha 8
        lda #<GlyphD            ; monta "D", "I", "A", espaço e os dois dígitos do dia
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
ShowMessage:                     ; X = byte baixo do primeiro dos seis pares de letras
        sta WSYNC                ; fim da linha 8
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
        sta WSYNC               ; fim da linha 9
        lda #MessageColor       ; linha 10
        sta COLUP0
        sta COLUP1
        ldy #6
        sty LoopCount
        jsr DigitLoop           ; texto nas linhas 11..17, retorna na linha 18
        ldy #5
MessageWait:
        sta WSYNC               ; termina as linhas 18..22
        dey
        bne MessageWait
        rts
; ---- SetHorizPos: posiciona um sprite horizontalmente ------------------------------
; Entrada: A = posição X desejada (pixel), X = 0 para P0 ou 1 para P1.
; Espera o início de uma linha (WSYNC) e divide X por 15 com um laço de 5 ciclos
; por passo (= 15 pixels): o strobe RESPx cai no pixel 15*q mais uma constante;
; o resto vira o ajuste fino HMPx (-8..+7), que será aplicado por um HMOVE depois.
; Retorna no fim da linha em que o strobe aconteceu.
SetHorizPos:
        sta WSYNC
        bit $00                 ; gasta 3 ciclos para acertar a fase
        sec
Divide:
        sbc #15
        bcs Divide
        eor #7                  ; converte o resto no valor do HMxx (nibble alto)
        asl
        asl
        asl
        asl
        sta RESP0,x             ; strobe: fixa a posição grossa
        sta HMP0,x              ; ajuste fino
        rts                     ; fim de SetHorizPos
        IF >Divide != >(Divide+4)
          ERR                   ; um cruzamento de página moveria o placar em 9 pixels
        ENDIF
; ---- Tabelas de som ------------------------------------------------------------------
; Por efeito: pulo, moeda, moeda especial, vida extra, batida, GAME OVER.
; SoundTone = AUDC (tipo de tom ou ruído) de cada efeito.
; AUDF = (quadros restantes & máscara) ^ altura (um AUDF maior é uma nota mais grave).
; Como os quadros restantes diminuem, o tom sobe ou desce durante o efeito.
SoundTone:
        .byte 12,4,4,4,8,6
SoundMask:
        .byte $0f,$08,$04,$06,$00,$18
SoundPitch:
        .byte $10,$04,$02,$06,$08,$1f
Tune:                           ; chegada: arpejos originais (AUDF, menor = mais agudo); 0 = silêncio
        .byte 29,23,19,23, 22,17,14,17, 19,15,12,15, 14,14,14, 0
StartTune:                      ; 09: mais lenta, alegre, original (abertura do dia 1)
        .byte 19,23,19,14, 17,22,19,19
; Valores iniciais de um jogo novo, na mesma ordem das variáveis a partir de Day.
NewGameValues:                  ; na ordem da RAM, a partir de Day
        .byte 1                  ; Day
        .byte StartLives
        .byte 0,0,0              ; Score
        .byte 0,LifeStep         ; NextLife: primeira vida extra com 2000 pontos
        .byte $a7                ; Seed
        .byte CoinSeedStart
; 08: pequenas tabelas guardadas aqui para que Font fique no limite anterior.
; Cabeça de skatista (uma por vida), linha de baixo primeiro: pescoço, rosto,
; nariz, rosto, aba, boné.
HeadShape:
        .byte $18,$3c,$3e,$3c,$7e,$3c
HeadColors:
        .byte $2e,$2e,$2e,$2e,$46,$46
HeadCopies0:                    ; NUSIZ por vidas 0..5: o P0 desenha as cabeças 1, 3, 5
        .byte 0,0,0,1,1,3
HeadCopies1:                    ; o P1 desenha as cabeças 2, 4
        .byte 0,0,0,0,1,1
CloudInit:                      ; PF0..PF2 por fileira, de cima para baixo
        .byte $00,$06,$00
        .byte $00,$0f,$0c
        .byte $00,$0f,$0f
        .byte $00,$1f,$1f
        .byte $00,$0e,$0f
RomEnd:
; ---- Vetores do 6502 ---------------------------------------------------------------
; NMI, RESET e IRQ/BRK: o Atari não usa NMI nem IRQ; todos levam ao Reset.
        ORG $fffa
        .word Reset,Reset,Reset
