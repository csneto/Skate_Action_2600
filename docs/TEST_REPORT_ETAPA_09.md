# Relatório de testes — Etapa 09

## PR 1 — recuperação de ROM

**ROM.** `step09`, 4096 bytes, SHA-256 `2eb94313cecdfe0228c91e89d332412bd249e0270a3817a84735a4c9e09caaf1`. Livres: 291 bytes (282 no fim e 9 antes da fonte), contra 154 no `step08`. RAM igual (111 de 128 bytes).

**O que mudou.** Laços alinhados movidos para o início da ROM; um só laço limpa TIA e RAM; casa e sol posicionados com `SetHorizPos`; um só laço copia cerca, buraco e moeda; joystick e cálculo do nível do dia compactados.

**Equivalência.** `scripts/compare-roms.py` roda `step08` e `step09` com os mesmos comandos num interpretador 6507 e compara, quadro a quadro, linhas, escritas visíveis no TIA, posição dos jogadores quando desenhados e RAM do jogo: 9.000 quadros idênticos, todos com 262 linhas. Não é um emulador do TIA.

**Stella 7.0c (testes rápidos).** Casos de fim de partida, casa e temporização de `test-step09-stella.py`: 60 verificações aprovadas. Auditoria: VBLANK 13,8% e overscan 12,3% de margem. Builds duplos com os hashes anteriores iguais.

**Não verificado.** Bateria completa (fica para o fechamento), tecla RESET e hardware real.

## PR 2 — som

**ROM.** `step09` `e975241d0d7ed939b8eb257cf3a86f95d1837065b679d5795e0e032a970c1b37`. Livres: 152 bytes (26 no fim e 126 antes da fonte). RAM 112 de 128 bytes (`Sound` em `$EF`; o alerta sai do relógio, sem RAM), 16 de pilha preservados.

**Som.** Motor nas linhas 99 e 100 do céu (um canal por linha), em vez da linha do placar prevista em D09-08, que o PR 1 passou a usar. Canal 0: salto, moeda 40, moeda 100, vida extra, chegada, colisão e GAME OVER, nessa ordem de prioridade. Canal 1: um bipe ao começar cada um dos últimos 5 segundos, mudo durante colisão e GAME OVER.

**Defeito corrigido: chave RESET.** Desde a Etapa 06 a chave era ignorada: o estado "solta" era gravado como 1, igual a "segurada". Corrigido no `step09`; as ROMs anteriores ficam como estão.

**Testes rápidos.** `scripts/test-sound.py` (interpretador): 30 verificações. `compare-roms.py --no-reset`: 9.000 quadros iguais ao `step08` fora do som, 262 linhas. Stella 7.0c: 84 verificações (fim de partida, casa, temporização e placar). Builds duplos conferidos.

**Margens.** VBLANK 13,8%. Overscan 6,6% (103 ciclos) no pior caminho estático, abaixo da meta de 10% e dentro do limite.

**Não verificado.** Como os efeitos soam (teste de ouvido), RESET no Stella, bateria completa e hardware real.

## PR 3 — título, crédito e fechamento

**ROM.** `step09` `9b6dcdf1983f1a76023664e9c5896d0dcc54b36bad983f03d5a47a752d8a5a36`. Livres: 52 bytes no fim. RAM 112 de 128.

**Título.** `GameState` 3: ao ligar e depois do GAME OVER, a primeira cena fica parada e a faixa abaixo do placar alterna SKATE ACTION e CARLOS 2011 a cada 128 quadros. Os três textos ficam na página da fonte (7 bytes por par de letras), o que dispensou a troca de página e liberou espaço. Nada do jogo foi cortado.

**Defeito achado nos testes e corrigido.** A primeira versão das telas de mensagem gerava quadros de 261 linhas; a mensagem voltou a ocupar o mesmo número de linhas.

**Bateria completa no Stella 7.0c.** 558 verificações aprovadas (190 herdadas na variante de 1 pixel por quadro). Os casos herdados de GAME OVER, ligar com RAM aleatória e reinício foram adaptados ao título. `test-sound.py`: 30 verificações. Auditoria: VBLANK 13,8%, overscan 6,6%. Capturas do título, do crédito e da chegada conferidas.

**Não verificado.** RESET no Stella, hardware real, teste longo.

## Ajustes do proprietário no PR 3 (D09-10 a D09-12)

VOCE PERDEU! no GAME OVER, melodia de início no primeiro segundo e retirada do crédito. ROM `76620eaaf970493f4f12ab68ce106a0cc0147dc39deb32057bd9f8c045381291`, 39 bytes livres. Stella: 556 verificações (saiu o caso da barra com distância zero, que hoje é a tela de chegada). `test-sound.py`: 33 verificações. Margens iguais (VBLANK 13,8%, overscan 6,6%).

## Duas melodias (D09-13)

A melodia rápida passou para a chegada em casa e o início ganhou outra, mais lenta. ROM `e6c5065b0c45703f719c9c7fa44c130328f252646ddd901aff1ae7458335aec7`, 29 bytes livres (24 no fim e 5 antes dos textos), 3 abaixo do mínimo de 32 da D09-09. Stella: 556 verificações. `test-sound.py`: 34 verificações. Margens: VBLANK 13,8%, overscan 7,8%. O som não foi julgado de ouvido por quem implementou.

## Grama sem a faixa preta (D09-14)

HMOVE no ciclo 74 da linha 97 (sem a barra preta), com compensação de 8 pixels no skatista e no P1. ROM `21b7136c20f1d5f37f97b80b042cc251184973ee3eacb6e7edeedfecd47772b7`, 32 bytes livres. Comparação de capturas no Stella 7.0c com a ROM anterior em 167 posições (obstáculo e skatista): a única diferença é a linha retirada. Stella: 556 verificações; `test-sound.py`: 34. O HMOVE atrasado não foi verificado em hardware real.
