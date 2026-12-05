# Matriz de aceite — Etapa 05

Estado: COMPLETED por solicitação do usuário em 05/12/2026.

As evidências abaixo são da ROM anterior; não foi executada nova rodada na ROM final, conforme solicitado. A conclusão não indica aprovação da CI nem integração à `main`.

| Critério | Estado | Evidência |
|---|---|---|
| C05-01 | pendente | Build de `diagnostic`, `step03`, `step04` e `step05` com SHA-256 consistente. BINs com 4096 bytes. |
| C05-02 | validado no Stella | Salto em (112,96): FIRE em F1, direita+baixo em F2–F5 leva a (116,100). F13 Z=10, F34 Z=1, F35 pousado em Normal; duração aumentada para 34 quadros com aprovação do usuário. |
| C05-03 | pendente | FIRE mantido: segundo FIRE no ar inicia novo salto apenas após soltura e novo pressionamento. |
| C05-04 | validado no Stella | Cavalete em X=120 e O=159: F34 toca a borda e F35 é o primeiro contato. Sem impacto: saída em F167, próxima entrada em F199. |
| C05-05 | validado no Stella | Cavalete: (100,96), O=120, Yo=96. F15 toca a borda e F16 impacta; Y=85 e 96 impactam, Y=84 e 97 não. |
| C05-06 | validado no Stella | FIRE em F11: buraco atravessado com registro único em F26; cavalete causa impacto em F16. |
| C05-07 | validado no Stella | Cavalete O=122, FIRE em F1, direita a partir de F12: Z=10 durante a passagem e travessia única em F19. |
| C05-08 | pendente | Pouso e varredura: múltiplas variantes (zerar Z, avanço, tangência, canto). Estados e resultados registrados. |
| C05-09 | validado no Stella | Cavalete: F16 impacto, F30 bloqueio, F31 controle, proteção F31–F120, novo impacto F121. Obstáculo permanece até sair da tela. |
| C05-10 | pendente | PNGs P0 em X=0 com P1 em ambas as paridades, ambos os tipos. |
| C05-11 | pendente | Timing Stella: `stepWhile` F0+1 a F0+300. Positivo para 262 linhas. Negativo com 261 parar em F0+1. ROM SHA-256 preservado. |
| C05-12 | pendente | Duas janelas de 300 quadros: salto com travessia + sobreposição gráfica; impacto com queda, pisca e recuperação. |
