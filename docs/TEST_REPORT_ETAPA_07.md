# Relatório de teste — Etapa 07

Relatório incremental. Plano e decisões: [ETAPA_07_PLANO.md](ETAPA_07_PLANO.md).

## PR 1 — movimento do mundo

**ROM.** `step07`, 4096 bytes, SHA-256 `015e949aca3154dd327a78cc4333896e9b061cea114d37ba448c1a61e1971ec2`, `RomEnd=$FBF2` (1032 bytes livres; o step06 tinha 830). RAM `$80`–`$E0` (97 de 128 bytes). DASM 2.20.16.

**Mudanças.**
- Blocos de zeros das poses de 168 para 86 bytes e blocos da moeda menores; o céu até a linha 59 só espera `WSYNC`.
- Velocidade por X (`Clocks`), distância e tempo em BCD, `CheckEnd`.
- Passo variável no obstáculo, no intervalo de geração, no gatilho e no movimento da moeda, e em `Sweep` (`XStart`).
- Kernel de dígitos virou sub-rotina compartilhada pelo placar e pelos indicadores.

**Auditoria estática.** VBLANK 2410/2726 (11,6% de margem); overscan 2023/2263 (10,6%, limite conservador). As duas atendem a meta de 10%, com pouca folga: o PR 2 não deve somar trabalho nessas janelas sem recuperar ciclos.

**Testes (Stella 7.0c, Windows).** `python scripts/test-step07-stella.py`: 320 verificações aprovadas.
- 188 herdadas (step05 e step06) em uma variante de teste com 1 px por quadro (`-DFORCE_SLOW=1`). Os 6 casos de ponteiros do placar do step06 foram substituídos pelos casos de indicadores do step07, porque os ponteiros agora são compartilhados.
- Zonas nos limites 39/40 e 79/80, distância, resto e intervalo de geração.
- Passo de 2 pixels: bordas de X e Y, todas as fases nas zonas média e rápida (um impacto; um salto válido de +10), saída, gatilho e coleta da moeda.
- Fim por tempo e por distância, prioridades, FIRE segurado.
- Indicadores em 1000/60, 0999/59 e 0000/00; captura de tela inspecionada.
- 262 linhas em janelas de 300 quadros (zona rápida, anoitecer, chegada), com controle negativo.

A suíte do step06 também passou no Stella 7.0c (194 verificações), depois da mudança no harness.

**Ajuste após o teste visual (D07-17).** Largada em X=16 (10% da tela), limite direito X=112 (75% da tela) e zonas 0–37 / 38–75 / 76–112; velocidades inalteradas. ROM `6f355750adadd100cb6490b31df8b587ecaf991f6aa5beb9d7371081d160e43d`. A pedido do proprietário, **a bateria de testes do Stella não foi repetida** nesta ROM; as 320 verificações acima são da ROM anterior. Feitos só o build e a auditoria estática (margens inalteradas). Os casos de zona e de reinício do `test-step07-stella.py` foram atualizados, mas ainda não executados; a variante `FORCE_SLOW` mantém a largada e o limite antigos para os casos herdados.

**Não verificado.** Chave RESET (só no teste visual), sensação das três velocidades (teste do proprietário) e hardware real (Etapa 13). A variante `FORCE_SLOW` difere da ROM só nas duas tabelas de velocidade.

## PR 2 — cenário (D07-10 a D07-13)

**ROM.** `step07`, 4096 bytes, SHA-256 `d9dca9b7788c8588c06b10c05a32f1f30ed56a3ebe9a0dfb6872a4c7d8c34c29`, `RomEnd=$FD72` (648 bytes livres; a reserva de 10% é 410). RAM `$80`–`$E5` (102 de 128 bytes).

**Mudanças.** Céu, sol e horizonte nas linhas 16–63; faixas nas linhas 86–87 e 170–171; o trecho 65–91 da rua virou um laço próprio (só o skatista). O cálculo do cenário roda em linhas visíveis do céu, sem custo no VBLANK ou no overscan.

**Auditoria.** VBLANK 11,6% e overscan 10,5% de margem.

**Testes (Stella 7.0c, sem janela).** `python scripts/test-step07-stella.py`: 336 verificações aprovadas, já com a D07-17 (isso cobre a ROM do ajuste, que não tinha passado pela bateria). Novas: posição do sol, rolagem e parada das faixas, obstáculo nas bordas. Capturas do dia e do crepúsculo inspecionadas.

**Não verificado.** Aparência em movimento (teste do proprietário), tecla RESET e hardware real.

## Ajuste do cenário (D07-18)

**ROM.** `step07`, 4096 bytes, SHA-256 `11f9d48d6727c95cea839339103462f1b4b4006c0333eda3199ccff11be318f0`, `RomEnd=$FDF2` (520 bytes livres; reserva de 10% = 410). RAM inalterada (102 de 128 bytes).

**Auditoria.** VBLANK 11,6% e overscan 10,6% de margem (o cenário roda em linhas visíveis).

**Verificação.** Build e auditoria; duas capturas no Stella 7.0c inspecionadas; 262 linhas em 1, 150 e 300 quadros na zona rápida, sem quadro acima de 262. A pedido do proprietário, a bateria completa não foi executada nesta ROM: as 336 verificações acima são da ROM anterior.

**Limitações.** A faixa amarela fica abaixo da área dos objetos: dentro da rua o laço não tem tempo para o Playfield e a moeda (Ball) usa a mesma cor dele. As nuvens são sólidas e repetidas (Playfield).

## Ajustes do cenário (D07-19 e D07-20)

**ROM.** `step07`, 4096 bytes, SHA-256 `de623b23e76cabf3612a369043351268cc862bf712983af882913ba6655855a7`, `RomEnd=$FDF2` (520 bytes livres no fim). RAM `$80`–`$EC` (109 de 128 bytes; sobram 19 para a pilha, reserva de 16). O rascunho de depuração do harness passou para `$ED`.

**Faixa no meio da rua.** O laço da rua não tem tempo para o Playfield. Nas duas linhas que ligam e nas duas que desligam a faixa (135–136 e 138–139), só o skatista é atualizado: obstáculo e moeda repetem a linha anterior. A moeda ciano fica amarela nas três linhas da faixa.

**Verificação.** Auditoria: VBLANK 11,6% e overscan 10,6% de margem. Stella 7.0c sem janela: 45 verificações dirigidas (indicadores, sol, rolagem, bordas, 262 linhas em janelas de 300 quadros com controle negativo, objetos nas quatro alturas sobre a faixa); capturas inspecionadas, inclusive as nuvens após 700 quadros. A pedido do proprietário, a bateria completa não foi executada.

## HUD estilo Smurfs e cenário mais baixo (D07-21)

**ROM.** `step07`, 4096 bytes, SHA-256 `1f98cf833823372cf952235a2f1e4394db9cafe08120479cda6f8c0d02dfb036`. Livres: 264 bytes no fim e 97 antes da fonte (361, 8,8%), **abaixo da reserva de 10% (410)**. RAM inalterada (109 de 128 bytes).

**Quadro.** 262 linhas. A área ativa tradicional (192 linhas) continua no mesmo lugar, mas a imagem não é mais apagada no overscan: a calçada de baixo aparece nas linhas extras que o Stella mostra. Em uma TV de tubo parte disso fica fora da tela. Sem teste em hardware.

**Verificação.** Auditoria: VBLANK 11,8% e overscan 10,6% de margem. Stella 7.0c sem janela: 57 verificações dirigidas (barra em seis distâncias, sol, rolagem, bordas, 262 linhas em janelas de 300 quadros com controle negativo, objetos sobre a faixa) e capturas inspecionadas. A pedido do proprietário, a bateria completa não foi executada.

## Céu maior e aviso de chegada (D07-22 e D07-23)

**ROM.** `step07`, 4096 bytes, SHA-256 `f50c731d0255a66877ecd5d01b0d0585cc4781dd37e5c513a508bfcfb3a16ca5`. Livres: 130 bytes no fim e 107 antes da fonte (237, 5,8%), **abaixo da reserva de 10% (410)**. RAM inalterada (109 de 128 bytes).

**Quadro.** 262 linhas. A rua agora vai até a linha 199, além das 192 tradicionais: em uma TV de tubo a parte de baixo da rua pode ficar cortada. Sem teste em hardware.

**Auditoria.** VBLANK 11,8% e overscan 20,7% de margem. `audit-vblank.py` passou a ler `OverscanWrite` e `OverscanLines` (os alvos antigos continuam com ciclo 11 e 30 linhas).

**Defeito encontrado e corrigido.** O laço de `SetHorizPos` passou a cruzar uma página e deslocou o placar 9 pixels. A rotina agora tem a mesma guarda `ERR` dos outros laços de posicionamento.

**Verificação (Stella 7.0c, sem janela).** 21 casos herdados de vidas e reinício na variante de 1 pixel; 77 verificações dirigidas (barra, sol, rolagem, bordas, fins de partida, 262 linhas em janelas de 300 quadros com controle negativo, objetos sobre a faixa); chegada, aviso e reinício com 262 linhas; capturas inspecionadas. A pedido do proprietário, a bateria completa não foi executada.

## Placar no topo e mais céu (D07-24)

**ROM.** `step07`, 4096 bytes, SHA-256 `64a71bb2c725121650091498c45cb556c1ba222241756481301aef8bfa1cd459`. ROM e RAM livres praticamente iguais ao ajuste anterior (abaixo da reserva de ROM).

**Auditoria.** VBLANK 72,2%, céu (`PrepareSky`) 18,0% e overscan 20,7% de margem. `audit-vblank.py` passou a ler `VBlankTime` e a medir a janela do céu.

**Verificação (Stella 7.0c, sem janela).** 21 casos de vidas e reinício, 77 verificações dirigidas, chegada e reinício, sempre com 262 linhas; capturas inspecionadas. Bateria completa não executada, a pedido do proprietário.

**Risco para TV de tubo.** O quadro continua com 262 linhas, mas a imagem agora começa 12 linhas antes e termina 20 depois das 192 tradicionais: placar e parte de baixo da rua podem ficar cortados. Sem teste em hardware.

## Fechamento do PR 2 (08/12/2026)

`python scripts/test-step07-stella.py` (Stella 7.0c, sem janela) na ROM `64a71bb2c725…`: **348 verificações aprovadas**, 188 delas herdadas na variante `FORCE_SLOW`. A primeira execução parou no caso herdado que compara o desenho do cavalete antigo; o teste passou a receber o desenho da cerca (D07-20). Nenhuma mudança de ROM.

## Rua cinza e moeda "$" (D07-25 e D07-26) e fechamento

**Rua (PR 16).** Só a constante de cor mudou. Build, auditoria e capturas; o proprietário aprovou a cor.

**Moeda (PR 17).** "$" 8×8 no P1, alternando com o obstáculo; a Ball e seus dados saíram. ROM `30fa0e67e1bc34b8d6499aa92e6a5dcbad39a9c5cccff343dcd2f34ea0c5b076`, `RomEnd=$FEA8`. Stella 7.0c sem janela: **348 verificações aprovadas** (188 herdadas). Auditoria: céu 17,6% e overscan 20,7% de margem. Capturas inspecionadas; o proprietário aprovou o visual.

Critérios em [ETAPA_07_MATRIZ.md](ETAPA_07_MATRIZ.md). Sem teste em hardware real.

