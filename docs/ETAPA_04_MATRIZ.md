# Matriz de aceite — Etapa 04

Estado: pronta para revisão; a validação visual/interativa no Stella está pendente porque o canal nativo de controle de apps Windows não iniciou.

| Critério | Estado | Evidência |
|---|---|---|
| C04-01 | atendido localmente | `diagnostic`, `step03` e `step04` montaram duas vezes; hashes históricos preservados; BINs com 4096 bytes; LST/SYM/relatório gerados; vetores `00 F0 00 F0 00 F0`. |
| C04-02 | pendente Stella | Duas tabelas de 24 bytes; Impulso altera braço/perna, mantendo cabeça, shape e rodas. Capturas PNG aguardam o emulador. |
| C04-03 | inspeção atendida; execução pendente | Leitura única de SWCHA, eixos independentes, diagonais sem normalização, cancelamento por máscara e limites implementados. Registro por quatro quadros aguarda joystick/debugger. |
| C04-04 | inspeção atendida; execução pendente | Fase 0–15: quadros móveis 1–8 Normal, 9–16 Impulso, 17 reinicia Normal; inversão não zera a fase; neutro/bloqueio zera. |
| C04-05 | inspeção atendida; execução pendente | X 16–153 e Y 72–144; diagonais seguem no eixo livre e bloqueio retorna Normal. Verificação visual aguarda Stella. |
| C04-06 | pendente Stella | `FrameObservation` está no SYM; scripts positivo/negativo usam `_fCount`, `_scanEnd` e `_scanEndHi`. Teste de 300 quadros ainda não executado. |
| C04-07 | parcialmente atendido | Listagem auditada: 24 scanlines físicas, 72 bytes gráficos, RAM `$80–$89`, pilha `$F0–$FF`, vetores no fim da ROM. Ciclos detalhados, SP e pior caminho precisam do debugger. |

Hashes reproduzíveis: `step04` `1ed4086aff9d978da18b78a7ef47d801afb30901f9f2cbc1ef999904b5dd4069`; `step03` `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa`; `diagnostic` `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`.
