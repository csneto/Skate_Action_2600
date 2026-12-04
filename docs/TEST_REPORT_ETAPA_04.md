# Relatório de teste — Etapa 04

## Build

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target diagnostic
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
powershell -NoProfile -File .\scripts\build.ps1 -Target step04
```

| alvo | tamanho | SHA-256 |
|---|---:|---|
| diagnostic | 4096 | `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` |
| step03 | 4096 | `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa` |
| step04 | 4096 | `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a` |

Windows e DASM 2.20.16. Cada alvo foi recompilado duas vezes e manteve seu SHA. O script remove somente BIN/LST/SYM/relatório do alvo. Os três vetores little-endian de cada BIN são `00 F0`, iguais ao símbolo `Reset=$F000` dos respectivos SYM. Commit da ROM testada: `7c20a5051c495f648bfbf067245b6938baedf754`. A main remota consultada estava em `6888f0c32383e24ee40a251a89baf43a809c0659`.

A CI Windows do commit da ROM passou nos três alvos. [Execução 47259737860](https://github.com/csneto/Skate_Action_2600/actions/runs/47259737860)

O PR #4 foi integrado em `63364c846c5cf758ed39c5b089684982d8eb1cec`. A recompilação local após o merge manteve o SHA-256 de `step04` e a CI Windows voltou a passar nos três alvos. [CI pós-merge 47260328358](https://github.com/csneto/Skate_Action_2600/actions/runs/47260328358)

## Auditoria estática

- RAM de jogo: `$80–$89`; `$F0–$FF` reservado à pilha.
- Inicialização: `PlayerX=128`, `PlayerY=96`, fase e contadores zerados.
- SWCHA é lido uma vez em VBLANK e salvo em `JoyState`; D7/D6/D5/D4 são direita/esquerda/baixo/cima, ativos em nível baixo.
- Limites inclusivos: X `$00..$98` (0..152) e Y `$48..$90` (72..144).
- Fase 0..15; a pose usa a fase anterior ao incremento. Neutro ou bloqueio total grava Normal e zera a fase.
- Dados gráficos: duas tabelas de 24 bytes e cores compartilhadas de 24 bytes, total real 72 bytes. Endereços: Normal `$F172`, Impulso `$F18A`, cores `$F1A2`.
- Kernel: 12 linhas lógicas × 2 = 24 scanlines físicas; frame nominal 3 + 37 + 192 + 30 = 262.
- Borda esquerda: antes, nas linhas internas do sprite, a listagem dava escritas de cor nos ciclos 27 (Normal) e 29 (Impulso), após o início da área visível. Agora bitmap e cor são preparados antes de `WSYNC` e escritos nos ciclos 3 e 6 da linha seguinte. A primeira sincronização do sprite fecha a última linha de rua. O total visível continua `64 + (Y - 65) + 1 + 24 + (168 - Y) = 192`.
- Posicionamento: `RESP0,X` e `HMP0,X` com X do 6502 igual a zero reproduzem o timing indexado do exemplo. A escrita em `RESP0` ocorre no ciclo `23 + 5 × floor(PlayerX / 15)`, de 23 a 73. A listagem confirma que o loop de divisão e as três leituras indexadas do kernel não cruzam página. Referência: [complexscene.a](https://github.com/8bitworkshop/8bitworkshop/blob/master/presets/vcs/examples/complexscene.a).
- Orçamento de ROM: 370 bytes de lógica em `$F000–$F171`, 72 de gráficos, zero de alinhamento explícito, 3648 de preenchimento e 6 de vetores. Sem bank switching.
- A cada linha de 76 ciclos, o caminho interno mais longo do sprite chega a `WSYNC` em 32 ciclos. O P0 começa em Y e termina em Y+23, com `GRP0` limpo no ciclo 3 da linha Y+24. A rua começa no ciclo 9 da linha 64. Os desvios do kernel e do divisor e as três tabelas indexadas ficam em suas respectivas páginas.
- VBLANK: limite conservador de 200 ciclos de CPU até a primeira `WSYNC` de posicionamento a partir de `TIM64T`, incluindo a amostra, os dois eixos, pose e chamadas. O divisor máximo usa 73 ciclos até `RESP0`, mais 4 até `HMP0` e 6 até `RTS`. Com as esperas de linha, `HMOVE` ocorre nas primeiras 6 linhas de VBLANK. O RIOT mantém o orçamento de 37 linhas com folga.
- As chamadas de movimento e posicionamento são sequenciais. A pilha usa dois bytes em `$FE–$FF` e o debugger confirmou `SP=$FD` em `PC=$F108`. O estado de jogo ocupa 10 bytes, sem contar a RAM de observação escrita exclusivamente pelo roteiro de teste.

## Resultados no Stella 7.0c

Evidências locais em `build/step04/accepted-rom/`, com os roteiros `autoexec.script`, estados `state/step04.stN`, PNGs e `resultados.txt`. O debugger foi iniciado com diretório separado por teste, usando `-basedir`, `-snapsavedir`, `-ss1x 1` e `-debug`. Os comandos `joy0Right`, `joy0Left`, `joy0Down` e `joy0Up` usaram `#0` para pressionar e `#1` para soltar. Os valores foram extraídos dos estados salvos com `saveState`.

- C04-02: PNGs Normal e Impulso abertos em 320×228, ambos em (128,96). Cabeça e skate coincidem. Os pixels diferentes aparecem nas linhas de braço e perna. A sequência natural foi medida sem forçar a fase no teste de movimento.
- C04-03: de (128,96), entre quadros 6 e 10, deltas esperados e observados coincidiram. Direita (+4,0), esquerda (−4,0), baixo (0,+4), cima (0,−4), direita/baixo (+4,+4), direita/cima (+4,−4), esquerda/baixo (−4,+4) e esquerda/cima (−4,−4). Quatro entradas ativas deram (0,0). Soltar durante Impulso manteve (119,96) e selecionou Normal no quadro seguinte.
- C04-04: quadro móvel 1 em (129,96) Normal, 8 em (136,96) Normal, 9 em (135,96) Impulso, 16 em (128,96) Impulso e 17 em (127,96) Normal. A inversão ocorreu entre 8 e 9. Após o repouso, a primeira retomada chegou a (120,96) em Normal.
- C04-05: extremos e quatro cantos saturaram, o eixo livre continuou nas quatro bordas e a inversão saiu no primeiro quadro. Bloqueio total voltou a Normal. Foi corrigida a passagem Y=72→71 encontrada no teste. O PNG em X=153 mostrou o último pixel do shape voltando à esquerda. Após o ajuste para X=152, o shape ocupa 16 colunas do PNG em cada extremo, 0–15 e 304–319, sem retorno pela borda oposta. X=0 é o limite solicitado no teste de borda.
- C04-06: o passo em `STA VSYNC` em `$F03E` mudou o contador do Stella de 5 para 6. `FrameMeasured=$F040` é a fronteira observada. O teste lê as pseudovariáveis do Stella, independentes dos bytes homônimos da ROM. Com condição de falha em `pc == $f040 && _fCount > #6 && _scanEnd != #262` e parada em `pc == $f040 && _fCount == #306 && _scanEnd == #262`, o `stepWhile` avaliou as condições a cada instrução e terminou no alvo 306 em repouso e em diagonal, após trocar de pose e atingir (0,72). Controle com expectativa 261 parou em 7 com 262 linhas. Diferenças observadas: 300, 300 e 1. Em 04/12/2026, o usuário aprovou o uso de `stepWhile` em substituição à rodada com `run`, bem como o limite X=0–152. Os próximos testes de temporização passam a usar `stepWhile`.
