# Matriz de aceite — Etapa 02

| Critério | Estado | Evidência |
|---|---|---|
| C02-01 | parcial | `docs/ENVIRONMENT.md`; DASM e Stella baixados de releases oficiais; WMI e PATH registram lacunas. |
| C02-02 | atendido localmente | `scripts/build.ps1` montou por comando único e falha com código não zero em erro. |
| C02-03 | atendido localmente | BIN de 4096 bytes, LST, SYM, relatório e vetores conferidos; evidência em `docs/TEST_REPORT.md`. |
| C02-04 | atendido localmente (alvo reduzido) | Stella 7.0c exibiu a imagem diagnóstica; o debugger mostrou `Frame=1800`, `Scn Ln=262` e depois `Scn Ln=232/262`. A condição negativa com `#261` interrompeu no primeiro frame, demonstrando o controle negativo. O alvo foi reduzido para 1.800 frames por decisão do usuário. |
| C02-05 | atendido localmente | No debugger, o primeiro frame mostrou `SP=FF` e RAM `$80=00`; a matriz de RAM permaneceu zerada. O código inicializa `$80-$FF` e reserva `$F0-$FF`. |
| C02-06 | atendido localmente | Dois builds limpos locais têm SHA-256 idêntico; CI configurada, ainda não executada neste checkout. |
| C02-07 | pendente | Workflow pronto; repositório e permissões GitHub não foram alterados. |
| C02-08 | parcial | `docs/TEST_REPORT.md`; limitações e riscos registrados. |
| C02-09 | bloqueado | Requer aprovação explícita de integração e CI pós-merge. |
