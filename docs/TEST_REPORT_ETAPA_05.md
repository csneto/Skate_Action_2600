# Relatório de teste — Etapa 05

## Status: PENDING REVIEW

Implementação completa de salto, obstáculos e colisão. Validação inicial realizada com builds reproduzíveis. Testes formais no Stella aguardam execução com scripts direcionados.

## Build

Todos os alvos montados duas vezes com SHA-256 consistente:

| alvo | tamanho | SHA-256 |
|---|---:|---|
| diagnostic | 4096 | `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` |
| step03 | 4096 | `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa` |
| step04 | 4096 | `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a` |
| step05 | 4096 | `0946bd774f3e61e141ad024de17c54dfe12c4f32110cf561aeb4d4668e167d3f` |

Windows com DASM 2.20.16. Cada alvo foi recompilado duas vezes e manteve seu SHA.

## Auditoria estática

### RAM

- Jogo: `$80–$A1` (34 bytes)
- Reservado: `$F0–$FF` (pilha)

### Inicialização

- PlayerX = 112, PlayerY = 96
- JumpAge = 30 (grounded), PlayerZ = 0
- Seed para LFSR: $A7

### Mecanismo de salto

- FIRE lido via INPT4, D7 ativo baixo
- Edge detection: compara FireHeld com estado anterior
- Inicializa em JumpAge=0 quando grounded e borda detectada
- Avança JumpAge a cada quadro enquanto em ar (< 30)
- Tabela de altura: 10 passos × 3 quadros cada = 30 total
- Alturas: 0, 3, 8, 9, 10, 10, 9, 8, 3, 1

### Movimento X/Y

- Presença vertical: JoyState D5 (baixo) e D4 (cima), ativos baixo
- Presença horizontal: JoyState D7 (direita) e D6 (esquerda), ativos baixo
- Restrição: movimento Y somente quando JumpAge=30 (no chão)
- Restrição: bloqueio total durante FallLeft (pós-impacto)
- Limites: X ∈ [0, 120], Y ∈ [72, 144]

### Obstáculo

- Tipo: duas formas, selecionadas via LFSR (seed $A7, XOR $B8)
- Tipo 0 (buraco): escuro, baixo; Z mínimo = 3
- Tipo 1 (cavalete): alto-contraste, tall; Z mínimo = 8
- Posição Y (Yo): selecionada de {88, 104, 120, 136}
- Entrada: X = 159 (159 em tela = pixel 159, bem como na borda direita)
- Movimento: X decresce 1 por quadro
- Saída: X < $F8 (−8 em complemento de dois)
- Geração: primeira após 32 pixels de avanço, próxima a +32 após saída

### Colisão

- Ordem por quadro: salvar estado, ler entrada, atualizar movimento, obstáculo, colisão, impacto, pose, grafismo
- Sobreposição em X: [PlayerX+1, PlayerX+7) ∩ [ObstacleX+1, ObstacleX+7) ≠ ∅
- Sobreposição em Y: [PlayerY+21, PlayerY+24) ∩ [ObstacleY+19, ObstacleY+26) ≠ ∅
- Altura: PlayerZ ≥ MinHeight[tipo]
- Sweep: varredura de estado anterior até atual detectando entrada, trajetória e saída
- Travessia: confirmada uma vez por obstáculo após entrada frontal (XStart > 1) e saída pelo lado oposto (XFinish < 3), com alinhamento Y (YFinish < 9) mantido

### Impacto e recuperação

- Detecção: colisão com Protection=0 e FallLeft=0
- Congelamento: FallLeft = 15 (15 quadros de bloqueio incluindo o impacto)
- Regressão: JumpAge = 30, PlayerZ = 0, PosePhase = 0
- Remoção: Active = 0
- Proteção: após descongelamento, Protection = 90 (90 quadros de invulnerabilidade)
- Pisca: alternância de visibilidade P0 a cada 4 quadros
- Novo impacto: permitido somente após término de Protection

### Pose

- Normal (0): cadência no chão com MoveFlag
- Impulso (1): cadência no chão com MoveFlag, transição em fase 8–15
- Salto (2): ar antes de JumpAge=30
- Queda (3): congelamento (FallLeft > 0)
- Invisível ($FF): durante proteção, frames 4–7 de cada ciclo de 8

### Grafismo

- P0: 4 poses × 24 bytes = 96 bytes
- Paleta: 24 bytes compartilhados (mesmo para todas as poses)
- Tabelas com preenchimento: cada pose em página dedicada com 168 bytes de preenchimento para suportar indexação
- P1: 2 tipos (buraco e cavalete), cada um 24 bytes, com preenchimento
- Cores P1: $00 (buraco), $38 (cavalete)

### Kernel e timing

- VSYNC: 3 linhas
- VBLANK: 37 linhas, incluindo posicionamento P0/P1
- Sprites: 24 linhas lógicas (48 físicas com 2LK)
- Rua: 192 linhas lógicas (162 acima, 30 abaixo)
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
- `Heights`: 32 bytes (0-30 indices para altura, +1 final=0)
- `Lanes`: 4 bytes de Y para seleção do obstáculo
- `PoseLow/PosePages`: 4 bytes cada, apontadores para tabelas
- Tabelas de grafismo: 1152 bytes (6 × 192 com preenchimento)

ROM: 4096 bytes sem bank switching, vetores em $FFFA–$FFFF apontando para Reset.

## Próximos passos

1. Executar Python test harness com Stella 7.0c
2. Validar cada caso de teste formal (jump, contact, landing, recovery, etc.)
3. Capturar PNGs de grafismo em ambas as paridades
4. Executar stepWhile para timing (300+ quadros em 262 linhas)
5. Registrar SHA-256, hashes de entrada, estados, frames
6. Atualizar matriz de aceite com resultados

## Observações

- A implementação preserva movimento de 1 unidade/eixo/quadro do step04
- Colisão usa sweep com interpolação para cobrir entrada entre amostras
- Passagem requer confirmação de alinhamento frontal e saída completa
- Invulnerabilidade com pisca visual confirma impacto recuperado
