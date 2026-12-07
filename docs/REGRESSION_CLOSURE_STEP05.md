# Fechamento da regressão histórica — equivalência por hash

Data: 07/12/2026. Subetapa 06.0. Fecha a pendência "Regressão histórica completa" da [matriz da Etapa 05](ETAPA_05_MATRIZ.md), pelo método aprovado pelo proprietário em 07/12/2026 ("aprovado e feche a regressao"), após apresentação do plano da Etapa 06.

## Método aprovado

1. Os alvos históricos `diagnostic`, `step03` e `step04` são bit a bit idênticos às ROMs aceitas nas Etapas 02–04. O Stella 7.0c é determinístico para a mesma ROM, entrada e estado. Assim, a evidência de aceite daquelas etapas continua válida para as ROMs atuais.
2. A equivalência é imposta continuamente: `scripts/verify-builds.ps1` monta cada alvo duas vezes e falha se o SHA-256 divergir do valor fixado. A partir desta subetapa, o `step05` também tem hash fixado.
3. O comportamento herdado (limites, poses, diagonais, cancelamento, salto, obstáculos) é repetido exaustivamente sobre o `step06`, na sua própria suíte (critério C06-03), em vez de ser repetido sobre os alvos antigos.

## Hashes fixados

| alvo | SHA-256 | aceite original |
|---|---|---|
| diagnostic | `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` | Etapa 02 (PR #2) |
| step03 | `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa` | Etapa 03 (PR #3) |
| step04 | `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a` | Etapa 04 (PR #4) |
| step05 | `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d` | Etapa 05 (PR #5) |

## Evidência desta subetapa

- Os quatro hashes foram reproduzidos neste ambiente com DASM 2.20.14.1 (Linux). A CI Windows com DASM 2.20.16 verifica os mesmos valores em cada push.
- Testes de fumaça já registrados para a ROM final da Etapa 05 (imagem, posição inicial, 262 linhas): ver [relatório da Etapa 05](TEST_REPORT_ETAPA_05.md), seção "Regressão histórica nesta rodada".
- Nenhuma ROM histórica foi alterada.
