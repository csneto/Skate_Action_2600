# ETAPA 05 — Implementation Complete

> Registro histórico anterior à validação técnica da ROM final. Para o estado atual, incluindo os testes realizados e pendências, consulte [o relatório](docs/TEST_REPORT_ETAPA_05.md) e [a matriz](docs/ETAPA_05_MATRIZ.md).

## Status Summary

✅ **IMPLEMENTATION COMPLETE** — Salto, obstáculos e colisão implementados
✅ **BUILD** — ROM final montada uma vez com 4096 bytes
✅ **CONFIGURAÇÃO** — Build, launcher, CI e tarefas VS Code preparados
⏳ **PENDENTE** — Testes da ROM final, PR, integração e execução de CI

## What Was Delivered

### 1. Source Code
- `src/step05_jump_obstacles.asm` — Implementação completa em 6502
- Baseada na estrutura aprovada do step04
- Incorpora jump, obstáculos, colisão e recuperação

### 2. Build Outputs
```
✓ step05.bin       4096 bytes, SHA-256: de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d
✓ step05.lst       Listing com contagens de ciclos
✓ step05.sym       Tabela de símbolos e mapa de memória
✓ build-report.json Verificação de identidade DASM e SHA-256
```

Versões anteriores foram montadas duas vezes por alvo; a ROM final foi montada uma vez.

### 3. Features Implementadas

#### Jump (Salto)
- Detecção de borda FIRE (INPT4, D7 ativo baixo)
- Sequência de altura: 10 passos [0,3,8,9,10,10,9,8,3,1]
- 34 quadros no total, com dez quadros em Z=10
- Controle X/Y completo no ar
- FIRE mantido requer soltura + novo pressionamento

#### Obstáculos
- Dois tipos: buraco (Z≥3) e cavalete (sprite 8×12; passagem permitida durante o salto)
- Primeira geração em 32 pixels, próxima a +32 após saída
- Posição Y aleatória de {88, 104, 120, 136}
- Movimento: 1 pixel à esquerda por quadro
- Saída em X < -8, sem wrap visual

#### Colisão
- Software-based em X/Y/Z
- Algoritmo sweep detecta entrada entre amostras
- Rastreamento de travessia confirma passagem com alinhamento
- Proteção impede colisão durante invulnerabilidade

#### Impacto e Recuperação
- Congelamento: 15 quadros sem movimento
- Invulnerabilidade: 90 quadros com visual alternado
- Pisca: ciclo de 4 quadros (visível/invisível)
- Regressão: JumpAge→34, PlayerZ→0; obstáculo permanece até sair da tela

#### Gráficos
- P0: 4 poses (Normal, Impulso, Salto, Queda)
- P1: 2 tipos (buraco, cavalete)
- Paleta compartilhada: 24 bytes
- Tabelas com alinhamento 192 bytes para endereçamento indexado

#### Movimento
- Limites X: 0–120, Y: 72–144 (preservados do step04)
- Movimento X/Y disponível no ar
- Cancelamento de direções opostas e saturação mantidos

### 4. Integração

**Build System**
- `scripts/build.ps1` — Novo alvo step05 com validação
- `scripts/run.ps1` — Switch -Step05 e autobuilding
- `scripts/verify-builds.ps1` — Verificação de reproduzibilidade

**CI/CD**
- `.github/workflows/build.yml` — Simplificado para usar verify-builds.ps1
- Mantém diagnostic, step03, step04 como regressão

**VS Code**
- `.vscode/tasks.json` — 3 novos tasks:
  - "Skate Action: build Etapa 05"
  - "Skate Action: run Etapa 05"
  - "Skate Action: debug Etapa 05"

**Testing**
- `scripts/stella-step05-control.script` — 262 scanlines × 300 frames
- `scripts/stella-step05-negative.script` — Expect 261 (negativo)
- `scripts/test-step05-stella.py` — Harness com 15+ casos

### 5. Documentação

**Técnica**
- `docs/ETAPA_05_MATRIZ.md` — Matriz de aceite com 12 critérios
- `docs/TEST_REPORT_ETAPA_05.md` — Auditoria estática completa
- `IMPLEMENTATION_SUMMARY.md` — Visão geral da entrega

**Estado do Projeto**
- `PROJECT_STATE.md` — Atualizado para "Etapa 05 — COMPLETED" a pedido do usuário
- `CURRENT_TASK.md` — Limitações e pendências de integração registradas

### 6. Timing nominal
- VSYNC: 3 linhas
- VBLANK: 37 linhas (posicionamento + update)
- Kernel: 24 linhas lógicas (48 físicas com 2LK)
- Visible: 192 linhas (rua + sprites)
- Overscan: 30 linhas
- **Total nominal: 262 linhas NTSC**; as medições no Stella são de ROM anterior.

## Commits

```
eb5cc0c docs: add implementation summary for etapa 05
fa15417 docs: add etapa 05 test report and update project state
aab32e5 feat: implement etapa 05 jump, obstacles and collision
```

Commits anteriores à conclusão; as alterações finais estão em commit separado.

## Próximas Etapas

### Para Aceite Formal
1. Executar Python test harness com Stella 7.0c
2. Validar cada caso de teste (jump, contact, impact, recovery, etc.)
3. Capturar PNGs de grafismo em ambas as paridades
4. Executar `stepWhile` para timing (300+ quadros em 262 linhas)
5. Registrar SHA-256, hashes, estados, frames

### Para Merge
1. Atualizar matriz e relatório com resultados
2. Criar PR para revisão de código
3. Aguardar aprovação do revisor
4. Merge para main
5. Validar CI pós-merge

## Verificações de Qualidade

✅ ROM 4096 bytes exatos
⏳ Reprodutibilidade em dois builds não medida para a ROM final
✅ DASM 2.20.16 verificado
✅ Vectors corretos (00 F0 00 F0 00 F0)
⏳ 262 scanlines não medidas na ROM final
✅ Preserva movimento step04
✅ Sem bank switching
✅ Build system integrado
✅ CI/CD atualizado
✅ Documentação completa

## Observações Técnicas

- Implementação rastreada aos requisitos da etapa, com ajustes de gameplay solicitados pelo usuário
- Colisão usa interpolação para cobrir entrada mid-frame
- Travessia rastreia para evitar falsos positivos em cantos
- Timing usa pseudo-variáveis do Stella (_fCount, _scanEnd)
- Protegido contra wrap visual de obstáculos
- Invulnerabilidade blinka com sincronização exata (4 quadros)

## Status de Aceitação

| Critério | Status | Evidência |
|---|---|---|
| C05-01 | ⏳ | Build da ROM final com 4096 bytes; repetição pendente |
| C05-02 até C05-12 | ⏳ | Evidências de versões anteriores; ROM final não testada |

**Etapa concluída a pedido do usuário; integração e CI pendentes.**
