# Relatório de testes — Etapa 08

## PR 1 — dias e dificuldade

**ROM.** `step08`, 4096 bytes, SHA-256 `9a47d68f40b8d3bf3ef766a1f2c91ee4312cda4c42096975f47f733eaa039bf9`, `RomEnd=$FE39` (449 bytes livres no fim, acima da reserva de 410). RAM até `$E8` (105 de 128 bytes).

**Recuperação de ROM.** Vãos de zeros das poses reorganizados, `Blank` sobreposto a um vão, tabela de cores fora das poses, caixas de colisão como constantes e laços únicos para os dígitos e para o recorte dos obstáculos. Comparação pontual no Stella entre `step07` e `step08` em 15 estados (poses, piscar, bordas, moeda, chegada, vidas): capturas idênticas.

**Stella 7.0c sem janela.** `python scripts/test-step08-stella.py`: **517 verificações aprovadas**, 188 delas herdadas na variante `FORCE_SLOW`. Inclui virada de dia (1 a 99), bônus, bloqueio do FIRE, intervalo e cercas por dia, sol e céu proporcionais, tela "DIA nn" e janelas de 300 quadros com 262 linhas e controle negativo.

**Auditoria.** VBLANK 76,6%, céu 29,4% e overscan 13,8% de margem. `audit-vblank.py` passou a interpretar também `InitDay`.

**Não verificado.** Tecla RESET, hardware real e equilíbrio dos dias de 40 s (teste jogando).

## Nuvens mais altas e com mais detalhe (19/12/2026, D08-05)

Pedido do proprietário no teste do PR 19. Nuvens de quatro linhas de blocos logo abaixo do placar (linhas 29 a 44); o bloco de preparação desce, o sol passa a ir da linha 75 à 93. ROM `80e420b850ca4adc1440341b0665d5b2c11029b80ca692db680bb9c1e7a69bb1`, RAM até `$EB` (108 de 128 bytes).

Testes rápidos, a pedido do proprietário: build, auditoria (céu 12,2%, overscan 13,8% de margem), 262 linhas em amostras ao longo de 300 quadros, posição do sol e capturas inspecionadas. A bateria completa e o controle negativo não foram repetidos nesta ROM.

## Trepidação, dificuldade e nuvens (19/12/2026, D08-06 e D08-07)

**Defeito corrigido.** O ajuste anterior das nuvens sobrescrevia a fase da calçada (`Temp`) em 4 de cada 32 quadros, e o cenário trepidava. A rotação agora usa outra variável.

**Dificuldade.** Removidos o intervalo decrescente e a proporção crescente de cercas. A velocidade continua dependendo só da posição horizontal.

ROM `0584ba6e377ac6749bcc492e255d5e8bc95ca31e284ed41b9b1b4c38785924b6`, `RomEnd=$FE39`, RAM até `$ED` (110 de 128 bytes). Testes rápidos: build, auditoria, casos de dia, fase da rua e sol, comparação da rua com o `step07` em 8 quadros (idêntica, feita antes do último retoque no desenho das nuvens) e capturas. A bateria completa não foi repetida.

## Nuvens, buraco e tonalidade (19/12/2026, D08-08 e D08-09)

**Tonalidade que muda.** Causa confirmada: a moeda e o obstáculo dividem o P1 e, quando os dois estão na tela, se alternam a cada quadro (D07-26). Cada um fica visível só metade do tempo e parece mais claro. Dois quadros seguidos no Stella mostram um só de cada vez; a cerca sozinha tem a mesma cor em três posições. Nenhuma correção aplicada: depende de decisão do proprietário.

ROM `e818a2573298c2c673b385784578f3e76b51ba1e65c994e61de981a5108b51d3`. Testes rápidos: build, auditoria (céu 12,4%, overscan 13,8% de margem), 262 linhas, sol, casos de dia e de contato (variante de 1 pixel) e capturas. A bateria completa não foi repetida.

## Sol descendo da altura das nuvens (19/12/2026, D08-10)

As linhas 29 a 93 viraram um kernel contínuo. O preparo da pose, do obstáculo e do cenário passou para o VBLANK, e o recorte nas bordas entra numa cadeia de deslocamentos para caber no tempo.

ROM `a5854e13e49d71139e4a28c5a519544e43d507fcbd52550c5d4067708f9a5d49`, `RomEnd=$FEB9` (321 bytes livres no fim e 121 antes da fonte, 442). Testes rápidos: auditoria (VBLANK 18,0%, overscan 13,7% de margem); linhas do obstáculo conferidas em 334 posições; rua idêntica ao `step07` em 8 quadros; 262 linhas; sol, casos de dia e de contato; capturas. `audit-vblank.py` passou a tratar `jmp (ptr)` e, no step08, a moeda e o obstáculo como alternativos. A bateria completa não foi repetida.

**Sol mais à direita (D08-11).** ROM `1adabdfd458827b8dfa866cbaa45bb8e4db43883090768e4d8f1464d0c08eb49`. Build, auditoria, 262 linhas e captura.

## Casa e montanhas (19/12/2026, D08-12 e D08-13)

ROM `995cdc89a1e524a181981e19f57e2e26c4795349004cc1b97b8b24535e17beba`, `RomEnd=$FF39`: cerca de 200 bytes livres, abaixo da reserva de 410 (10%). Testes rápidos: auditoria (VBLANK e overscan com 13,8% de margem); 262 linhas com e sem casa; casa em 101, 100, 99, 50 e 0 unidades; sem obstáculo nem moeda nova na aproximação; casos de dia, contato e tempo com controle negativo; rua idêntica ao `step07`; capturas. A bateria completa não foi repetida. Matriz C08 e prompt da Etapa 09 ficam para depois do aceite visual.

## Chegada no meio da casa (19/12/2026, D08-14)

ROM `7205e72abbaf74f534d5818d3f903805b07d93b1eb0eecff6c74059364cfb666`, `RomEnd=$FF60` (154 bytes livres). Testes rápidos: auditoria (VBLANK 13,8% e overscan 13,1% de margem); chegada antes e depois da porta e no extremo esquerdo; casos de fim de dia, dia, casa e tempo com controle negativo; contato; rua idêntica; capturas. No caso `fatal-vs-arrival` o skatista passou a ficar à esquerda da porta.

## Tremor das nuvens (19/12/2026)

Causa: as cinco linhas da nuvem eram deslocadas em quadros diferentes (uma por quadro, a cada 32), deformando o desenho por cinco quadros. Agora deslocam todas no mesmo quadro, adiado enquanto o obstáculo está recortado na borda (o VBLANK mais longo). ROM `f125b7e4eececed437c633af10a9a10a1de437c9facfe410fb59c553d071bfde`. Testes rápidos: cinco linhas mudam no mesmo quadro; adiamento conferido; 262 linhas; auditoria com o quadro das nuvens (VBLANK 13,8% de margem); casos de dia, casa, tempo e contato.

## Fechamento (19/12/2026)

O proprietário aceitou a chegada e as nuvens e autorizou o merge do PR #20 e o fechamento. Bateria completa no Stella 7.0c na ROM `f125b7e4eececed437c633af10a9a10a1de437c9facfe410fb59c553d071bfde`: 538 verificações aprovadas. Ver a [matriz C08](ETAPA_08_MATRIZ.md). RESET e hardware real não verificados.
