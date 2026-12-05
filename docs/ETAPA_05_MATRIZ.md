# Matriz de aceite — Etapa 05

Estado: PENDING — aguardando implementação e validação.

| Critério | Estado | Evidência |
|---|---|---|
| C05-01 | pendente | Build de `diagnostic`, `step03`, `step04` e `step05` com SHA-256 consistente. BINs com 4096 bytes. |
| C05-02 | pendente | Salto em (112,96): FIRE em F1 causa JumpAge=0. Direita+baixo em F2–F5 leva a (116,100). F13 Z=10, F30 Z=1, F31 pousado em Normal. |
| C05-03 | pendente | FIRE mantido: segundo FIRE no ar inicia novo salto apenas após soltura e novo pressionamento. |
| C05-04 | pendente | Extremo direito X=120, O=159, Yo=96. F33 ativo, F34 primeiro contato possível. Sem impacto: saída em F167, próxima entrada F199. |
| C05-05 | pendente | Colisão básica: (100,96), O=120, Yo=96. F14 toque de borda sem impacto, F15 impacto. Y=92 impacto, Y=91 sem impacto. |
| C05-06 | pendente | Salto baixo: buraco em F15 (Z=3), travessia única F26, registro único. Cavalete em F15 impacto. |
| C05-07 | pendente | Salto completo: cavalete em F7, sobreposição F15–F25, travessia única F26. |
| C05-08 | pendente | Pouso e varredura: múltiplas variantes (zerar Z, avanço, tangência, canto). Estados e resultados registrados. |
| C05-09 | pendente | Recuperação: F15 impacto, F29 bloqueio, F30 controle, proteção F30–F119, novo impacto F120. FIRE mantido durante transição. |
| C05-10 | pendente | PNGs P0 em X=0 com P1 em ambas as paridades, ambos os tipos. |
| C05-11 | pendente | Timing Stella: `stepWhile` F0+1 a F0+300. Positivo para 262 linhas. Negativo com 261 parar em F0+1. ROM SHA-256 preservado. |
| C05-12 | pendente | Duas janelas de 300 quadros: salto com travessia + sobreposição gráfica; impacto com queda, pisca e recuperação. |
