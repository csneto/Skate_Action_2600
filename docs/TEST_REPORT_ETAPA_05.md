# Relatório de teste — Etapa 05

## Status: integrada; validações pendentes

O usuário declarou a implementação concluída em 05/12/2026 e confirmou o aceite visual. A ROM final foi validada nesta rodada; o mesmo SHA identifica o BIN informado para o aceite visual. O PR #5 foi integrado após autorização em `5e6eae65857d30380e0fc9b66e421110eb595909`; a [CI pós-merge](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557) passou. A auditoria do pior caminho de VBLANK e a regressão prática exaustiva dos alvos históricos permanecem pendentes.

Rastreabilidade: D01-09–17, D01-19–24, D01-28–31, D01-61–67 e D01-70. Esta etapa inclui obstáculos e recuperação, numerados como Etapa 06 no roadmap arquivado da Etapa 01.

## Build

Windows nativo, DASM 2.20.16 e `scripts/verify-builds.ps1`: dois builds limpos de cada alvo geraram BIN/LST/SYM, BINs de 4096 bytes, três vetores iguais a `Reset` no SYM e hashes iguais entre as duas passagens. Os três hashes históricos coincidem com o relatório da Etapa 04:

| alvo | tamanho | SHA-256 |
|---|---:|---|
| diagnostic | 4096 | `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` |
| step03 | 4096 | `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa` |
| step04 | 4096 | `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a` |
| step05 (final) | 4096 | `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d` |
| step05 (anterior) | 4096 | `db27f64682dd87c5dc435f0f97b2f20ff713943bdcbda668c504b5e59e1783dd` |

### ROM final — observações no Stella 7.0c

`python scripts/test-step05-stella.py` passou. Os roteiros, estados e `results.json` locais estão em `build/step05/stella-5ie8dgaa/`. Eles registram os seguintes cenários dirigidos, com estado inicial injetado no debugger:

- FIRE por borda, mantido e pressionado no pouso: F1 inicia salto; F35 pousa; segurar não reinicia; soltar e pressionar novamente inicia outro. Direita+baixo no ar levou (112,96) a (116,100). Z=10 em F13–F22 e Z=1 em F34.
- Buraco e cavalete foram atravessados uma única vez. No cavalete, idades 0, 3 e 12 não causaram impacto durante o salto; idade 33 causou impacto no pouso. FIRE mantido no chão não evita impacto sem um salto em andamento. No buraco, Z=0 causou queda em F1 (`build/step05/stella-z_s4qg_2/low-hole-impact/`).
- Contato no chão, desvio em Y, bordas, varredura entre amostras e tangência foram verificados; buraco Y=104 impactou e Y=109 não, com Yo=96. Pousar sobre o obstáculo causou queda.
- Ambos os obstáculos permaneceram ativos após impacto em F15, saíram em F128 (X=-8), sem travessia, e um novo surgiu em F160. Queda e proteção foram verificadas, inclusive novo impacto após expiração da proteção.
- PNGs da mesma configuração de travessia foram inspecionados em `build/step05/stella-8y_rp9et/visual-overlap/`; P0 e P1 aparecem na região sobreposta. Para ambos os tipos, as duas paridades de P1 junto ao P0 em X=0 foram inspecionadas em `build/step05/stella-z_s4qg_2/edge-overlap-0/` e `edge-overlap-1/`.

#### Fronteira e temporização observadas

O SYM final define `FrameMeasured=$F033`. Em Stella, após `frame #5`, o passo da instrução `STA VSYNC` em `$F031` mudou `_fCount` de 5 para 6, mantendo `_scanEnd=262`, e chegou a `$F033`; o passo seguinte chegou a `$F035` ainda em F6/262. Evidência: `build/step05/stella-pmh6hmfp/`. As pseudovariáveis são do Stella, não contadores da ROM.

| janela e estado inicial | PC | F0 | parada positiva | motivo | controle negativo |
|---|---|---:|---|---|---|
| salto/travessia, direita pressionada, P0/P1 sobrepostos | `$F033` | 6 | F306, 262 linhas | alvo F0+300 | F7, 262 linhas, divergência da expectativa 261 |
| impacto, queda e recuperação | `$F033` | 6 | F306, 262 linhas | alvo F0+300 | F7, 262 linhas, divergência da expectativa 261 |

Cada `stepWhile` avalia F7–F306 inclusive e para na primeira divergência, inclusive em F306. O negativo restaura o estado inicial salvo, com a mesma ROM e fronteira, e muda somente a expectativa. Os estados e scripts usados estão em `timing-cross/` e `timing-fall/` da pasta da suíte.

#### Regressão histórica nesta rodada

- `diagnostic`: cópia com hash idêntico em diretório isolado para evitar a execução automática do antigo `diagnostic.script`; PC `$F016`, SP `$FF`, 262 linhas e RAM zerada, exceto `$D0–$D9` reservados pelo próprio roteiro de observação. Evidência em `build/step05/stella-bqni2nm7/reg-diagnostic/`.
- `step03`: imagem de céu, rua e P0 inspecionada; posição inicial (128,96), direita até (131,96), 262 linhas.
- `step04`: imagem inspecionada; (128,96) para (132,96) em quatro quadros à direita; limite esquerdo X=0; controle de 300 quadros F6→F306 com 262 linhas e negativo em F7. Evidências de ambos em `build/step05/stella-b_gy3ann/`.
- Esta rodada não repetiu todos os limites, poses e combinações de entrada do relatório da Etapa 04; essa regressão exaustiva permanece pendente. Os hashes históricos são idênticos aos então aceitos.

### Histórico — medições de ROMs anteriores

As seções abaixo são históricas e não constituem evidência da ROM final.

### Caixa vertical do buraco — Stella 7.0c

- Medição anterior à mudança de persistência: ROM `b0bc0a10a5ef5aa1f5a2232194467dac98c11c2e189acf4a2d01d78518e592f8`.
- Jogador Y=104, buraco Yo=96: impacto em F15 (`FallLeft=15`), dentro do novo intervalo.
- Jogador Y=109, buraco Yo=96: sem impacto em F15; há apenas toque na borda inferior.
- Ambos observados no quadro 21 com `_scanEnd=262`. O teste de Y=109 confirma que a igualdade na borda não conta como sobreposição.

### Persistência após impacto — Stella 7.0c

- Na ROM anterior, o buraco impactou em F15 (X=105) e o cavalete em F16 (X=104); ambos permaneceram ativos durante queda e recuperação.
- Ambos saíram em F128 (X=-8), sem registrar travessia; o próximo obstáculo surgiu em F160, após 32 avanços.
- Teste dirigido do cavalete confirmou proteção em F31–F120 e novo impacto em F121.

### Cavalete anterior e salto — Stella 7.0c

- Sprite de 8×10 com cor laranja `$38`, linhas invertidas conforme a referência e recorte nas duas bordas. Os dez bytes da máscara foram verificados em RAM no centro e nas bordas; PNG inspecionado em `build/step05/stella-ctao48g6/visual-ramp/`.
- Caixa horizontal central de 4 pixels: [O+2,O+6), contra 8 pixels do sprite. Limiares: Z=9 causa impacto; Z=10 permite passagem. Com O=122, FIRE em F1 e direita de F12, o cavalete foi atravessado uma vez em F19.
- O salto dura 34 quadros, com Z=10 nas idades 12–21. Em F35 o skatista pousa; movimento X/Y no ar foi verificado.
- `stepWhile` em `$F033`: duas sessões de 300 quadros, com travessia e impacto, pararam em F306 com 262 linhas. Controles negativos pararam em F7 com 262 linhas. Evidências: `build/step05/stella-vq3dzt3p/`.

## Auditoria estática

### RAM

- Jogo: `$80–$B8` (57 bytes)
- Reservado: `$F0–$FF` (pilha)
- Profundidade máxima estática: duas chamadas aninhadas (`Update` → `Sweep`), quatro bytes em `$FC–$FF`; Stella observou `SP=$FB` em `Sweep` (`build/step05/stella-z_s4qg_2/stack-depth/`).
- `RomEnd=$F8C4`: 2244 bytes entre `$F000` e `$F8C3`, incluindo alinhamento e dados; 1846 bytes até os vetores em `$FFFA–$FFFF`.

### Inicialização

- PlayerX = 112, PlayerY = 96
- JumpAge = 34 (grounded), PlayerZ = 0
- Seed para LFSR: $A7

### Mecanismo de salto

- FIRE lido via INPT4, D7 ativo baixo
- Edge detection: compara FireHeld com estado anterior
- Inicializa em JumpAge=0 quando grounded e borda detectada
- Avança JumpAge a cada quadro enquanto em ar (< 34)
- A tabela mantém cada altura por três quadros, exceto Z=10, prolongado para dez quadros; salto total de 34 quadros.
- Alturas: 0, 3, 8, 9, 10, 10, 9, 8, 3, 1

### Movimento X/Y

- Presença vertical: JoyState D5 (baixo) e D4 (cima), ativos baixo
- Presença horizontal: JoyState D7 (direita) e D6 (esquerda), ativos baixo
- Movimento X/Y disponível também durante o salto.
- Restrição: bloqueio total durante FallLeft (pós-impacto)
- Limites: X ∈ [0, 120], Y ∈ [72, 144]

### Obstáculo

- Tipo: duas formas, selecionadas via LFSR (seed $A7, XOR $B8)
- Tipo 0 (buraco): escuro, baixo; Z mínimo = 3
- Tipo 1 (cavalete): não causa impacto enquanto o salto estiver em andamento; ao pousar, a colisão volta a valer.
- Posição Y (Yo): selecionada de {88, 104, 120, 136}
- Entrada: X = 159 (159 em tela = pixel 159, bem como na borda direita)
- Movimento: X decresce 1 por quadro
- Saída: X < $F8 (−8 em complemento de dois)
- Geração: primeira após 32 pixels de avanço, próxima a +32 após saída

### Colisão

- Ordem por quadro: salvar estado, ler entrada, atualizar movimento, obstáculo, colisão, impacto, pose, grafismo
- Sobreposição em X: jogador [PlayerX+1, PlayerX+7); ambos os obstáculos [ObstacleX+1, ObstacleX+7).
- Sobreposição em Y: jogador [PlayerY+21, PlayerY+24); buraco [ObstacleY+22, ObstacleY+34), cavalete [ObstacleY+10, ObstacleY+22).
- Buraco requer Z ≥ 3; cavalete permite passagem em qualquer altura enquanto JumpAge < 34.
- Sweep: varredura de estado anterior até atual detectando entrada, trajetória e saída
- Travessia: confirmada uma vez após entrada frontal e saída pelo lado oposto, com sobreposição Y específica do tipo mantida.

### Impacto e recuperação

- Detecção: colisão com Protection=0 e FallLeft=0
- Congelamento: FallLeft = 15 (15 quadros de bloqueio incluindo o impacto)
- Regressão: JumpAge = 34, PlayerZ = 0, PosePhase = 0
- O obstáculo permanece ativo após o impacto e avança até sair em X=-8; só então começa a contagem para o próximo.
- Proteção: após descongelamento, Protection = 90 (90 quadros de invulnerabilidade)
- Pisca: alternância de visibilidade P0 a cada 4 quadros
- Novo impacto: permitido somente após término de Protection

### Pose

- Normal (0): cadência no chão com MoveFlag
- Impulso (1): cadência no chão com MoveFlag, transição em fase 8–15
- Salto (2): ar antes de JumpAge=34
- Queda (3): congelamento (FallLeft > 0)
- Invisível ($FF): durante proteção, frames 4–7 de cada ciclo de 8

### Grafismo

- P0: 4 poses × 24 bytes = 96 bytes
- Paleta: 24 bytes compartilhados (mesmo para todas as poses)
- Tabelas com preenchimento: cada pose em página dedicada com 168 bytes de preenchimento para suportar indexação
- P1: buraco escuro elíptico com 12 scanlines (metade das 24 scanlines de P0); cavalete com 12 scanlines.
- Cores P1: $00 (buraco), $44 (cavalete vermelho escuro)

### Kernel e timing

- VSYNC: 3 linhas
- VBLANK: 37 linhas, incluindo posicionamento P0/P1
- Área visível: 192 linhas físicas; P0 ocupa 24 e P1 ocupa 12.
- Na LST, `PrepareLine=$F080` e seus desvios permanecem na mesma página. O caminho conservador mais longo entre o fim de um `WSYNC` e o próximo, incluindo troca da cor de fundo, P1 presente e duas leituras indiretas com cruzamento de página, chega à escrita de `WSYNC` em até 72 dos 76 ciclos. As escritas de GRP0, COLUP0 e GRP1 ocorrem nos ciclos 3, 6 e 9 após a sincronização.
- O limite do pior caminho completo de `Update` + `Prepare` + posicionamento dentro do VBLANK não foi demonstrado estaticamente; permanece pendente, apesar das janelas observadas de 262 linhas.
- Overscan: 30 linhas
- Total: 262 linhas NTSC

## Implementação

Linguagem: 6502 assembly com DASM 2.20.16.

Estrutura:
- `Update()`: lê entrada, avança salto, move obstáculo, detecta colisão
- `Sweep()`: varredura interpolada de colisão com história de travessia
- `Prepare()`: calcula endereços de grafismo, aplicamascaramento de invulnerabilidade
- `SelectPose()`: determina pose em função de estado
- `MoveJoystick()`: entrada direcional com bloqueio durante impacto

Dados:
- `Heights`: 35 bytes (idades 0–34, incluindo a altura 0 no pouso)
- `Lanes`: 4 bytes de Y para seleção do obstáculo
- `PoseLow/PosePages`: 4 bytes cada, apontadores para tabelas
- Tabelas de grafismo: 1152 bytes (6 × 192 com preenchimento)

ROM: 4096 bytes sem bank switching, vetores em $FFFA–$FFFF apontando para Reset.

## Pendências de integração

PR #5 integrado e CI pós-merge aprovada. As pendências técnicas acima continuam abertas; Etapa 06 permanece pendente.

## Observações

- A implementação preserva movimento de 1 unidade/eixo/quadro do step04
- Colisão usa sweep com interpolação para cobrir entrada entre amostras
- Passagem requer confirmação de alinhamento frontal e saída completa
- Invulnerabilidade com pisca visual confirma impacto recuperado
