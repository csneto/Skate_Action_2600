# Matriz de aceite — Etapa 02

| Critério | Estado | Evidência |
|---|---|---|
| C02-01 | parcial | `docs/ENVIRONMENT.md`; DASM e Stella baixados de releases oficiais; WMI e PATH registram lacunas. |
| C02-02 | atendido localmente | `scripts/build.ps1` montou por comando único e falha com código não zero em erro. |
| C02-03 | atendido localmente | BIN de 4096 bytes, LST, SYM, relatório e vetores conferidos; evidência em `docs/TEST_REPORT.md`. |
| C02-04 | parcial | Stella 7.0c abriu em modo debugger; o teste padrão foi reduzido para 1.800 frames por decisão do usuário e aguarda evidência final. |
| C02-05 | parcial | Código inicializa `$80-$FF` e reserva `$F0-$FF`; conferência dinâmica no debugger pendente. |
| C02-06 | atendido localmente | Dois builds limpos locais têm SHA-256 idêntico; CI configurada, ainda não executada neste checkout. |
| C02-07 | pendente | Workflow pronto; repositório e permissões GitHub não foram alterados. |
| C02-08 | parcial | `docs/TEST_REPORT.md`; limitações e riscos registrados. |
| C02-09 | bloqueado | Requer aprovação explícita de integração e CI pós-merge. |
