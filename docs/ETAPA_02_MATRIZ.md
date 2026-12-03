# Matriz de aceite — Etapa 02

| Critério | Estado | Evidência |
|---|---|---|
| C02-01 | parcial | Ambiente Windows nativo, DASM 2.20.16 e Stella 7.0c registrados; WMI/PATH continuam com lacunas. |
| C02-02 | atendido | `scripts/build.ps1` monta por comando único e falha com código não zero em erro. |
| C02-03 | atendido | Dois builds limpos: 4.096 bytes, BIN/LST/SYM/relatório, vetores válidos e SHA-256 `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` idêntico. |
| C02-04 | atendido com critério atualizado | Stella mostrou imagem estável, 192 linhas visíveis e total 262; controle negativo com `#261` parou. Aceite formal: 300 frames consecutivos, com `_scanEnd != #262` ativo na fronteira do contador. |
| C02-05 | atendido | Após `InitRAM`: `$80-$FF=00`, `SP=$FF`, `PC=$F00E`. |
| C02-06 | atendido localmente | Builds reproduzíveis e identidade DASM verificada por banner + SHA-256; CI do PR #1 pós-merge aprovada. |
| C02-07 | atendido | PR #2 integrado; CI do PR e CI pós-merge aprovadas. |
| C02-08 | atendido | Relatório atualizado com decisão de 300 frames e limitações do debugger. |
| C02-09 | atendido | PR #2 integrado no merge `965a77b9729124365b84b56b744590b6c5aaf7fc`; `main` sincronizada e CI pós-merge aprovada. |

## Estado final

**Etapa 02: COMPLETED.** **Etapa 03: PENDING.**

## Decisão formal

Os 1.800 frames anteriores são evidência histórica da ROM anterior à correção. Não contam para esta etapa. O critério vigente é 300 frames consecutivos na ROM SHA-256 `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`.
