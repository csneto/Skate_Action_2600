# Matriz de aceite — Etapa 04

Estado: em revisão. A rodada contínua com `run` do C04-06 e a aprovação de encerramento estão pendentes.

| Critério | Estado | Evidência |
|---|---|---|
| C04-01 | atendido localmente | `diagnostic`, `step03` e `step04` montaram duas vezes; hashes históricos preservados; BINs com 4096 bytes; LST/SYM/relatório gerados; vetores `00 F0 00 F0 00 F0`. |
| C04-02 | atendido | PNGs de ambas as poses em (128,96). Silhuetas diferem e skate coincide. Alternância natural confirmada separadamente. |
| C04-03 | atendido | Oito deslocamentos de quatro quadros e cancelamento confirmados em estados do Stella. Soltar em Impulso retorna a Normal. |
| C04-04 | atendido | Quadros 1, 8, 9, 16 e 17 confirmados. Inversão preserva fase. Repouso zera e retomada reinicia em Normal. |
| C04-05 | atendido com ajuste de limite para revisão | Extremos e cantos aprovados para X=0–152, Y=72–144. PNGs confirmam sprite inteiro. X=153 fazia o último pixel reaparecer à esquerda. |
| C04-06 | parcial | Fronteira real `FrameMeasured=$F040`. `stepWhile` vigiou todos os quadros 7–306, inclusive em movimento. Controle negativo parou no quadro 7. Falta registrar as paradas produzidas por `run` com os breakpoints ativos. |
| C04-07 | atendido | Listagem auditada e SP=$FD salvo no Stella dentro de `MoveJoystick`. |

ROM `step04` reproduzível com SHA-256 `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a`. Os hashes históricos estão no relatório.
