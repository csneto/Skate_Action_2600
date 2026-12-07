# Relatório de teste — Etapa 06

Relatório incremental, preenchido a cada subetapa. Plano e decisões: [ETAPA_06_PLANO.md](ETAPA_06_PLANO.md).

## 06.2 — lógica no overscan (D06-02)

**Mudança.** No step06, `Update` deixou o VBLANK e passou a rodar no overscan:
- após a última linha visível: `VBLANK=2`, `TIM64T=36`, `jsr Update`, espera por `INTIM=0` e um `sta WSYNC`, totalizando 30 linhas;
- no `Reset`, um `Update` inicial roda antes do primeiro quadro.

Assim, cada quadro desenhado continua precedido por exatamente um `Update`, como no step05. A fronteira de medição `FrameMeasured` passou a `$F036`. A divisão do laço visível (D06-03) fica para quando o placar e a Ball forem acrescentados.

**Calibração do temporizador (Stella 6.7.1).** Com `TIM64T=35`, o quadro teve 261 linhas; com `36`, teve 262. Isso confirma que `INTIM` zera em escrita + 1 + (N−1)×64 ciclos. O critério da auditoria foi corrigido com base nessa medição, e a correção também foi aplicada ao [relatório do step05](AUDIT_VBLANK_STEP05.md).

**ROM.** `step06`, 4096 bytes, SHA-256 `eda31cb669bbff2d326b9a7909585db185bfa084c9b996b8271f733e350dc2b2`. Montada com DASM 2.20.14.1 (auxiliar); a CI confere com DASM 2.20.16.

**Auditoria estática** (`python scripts/audit-vblank.py build/step06/step06.bin build/step06/step06.sym`):

| janela | pior caso | limite | margem |
|---|---:|---:|---:|
| VBLANK (`Prepare` + posicionamento) | 2217 | 2726 | 509 (18,7%) |
| Overscan (`Update` com `Sweep` completo) | 669 | 2263 | 1594 (70,4%) |

Para comparação, o step05 tinha 2673/2726 no VBLANK (1,9%).

**Testes dinâmicos (Stella 6.7.1 sob Xvfb, auxiliar):**
- **Suíte completa do step05 sobre o step06** (`SKATE_ROM=build/step06/step06.bin`): 93 verificações, todas aprovadas. Inclui salto, contato, buraco, cavalete, recorte nas bordas, recuperação e as duas janelas de 300 quadros (F6→F306 com 262 linhas, controle negativo parando em F7). O único ajuste de método foi ler as linhas de `Rows` um quadro depois nos casos de recorte, porque o `Prepare` agora roda antes do `Update`.
- **A mesma suíte sobre o step05**, depois das mudanças no harness: 93 verificações aprovadas, sem regressão do harness.
- **Captura de tela:** imagem inicial e cavalete em movimento, inspecionadas.

**Pendente:** confirmação no Stella 7.0c (Windows), pelo roteiro do PR ou por `$env:SKATE_ROM='build\step06\step06.bin'; python scripts/test-step05-stella.py`.

## 06.3 — vidas, GAME OVER e RESET (D06-12/13/14)

**Mudança.**
- **Variáveis novas:** `Lives`, `GameState` e `ResetHeld` (RAM do jogo de `$80` a `$BB`, 60 bytes).
- **`InitGame`:** o estado de ligação é compartilhado por `Reset`, pela chave RESET e pelo reinício por FIRE. Ele zera a RAM do jogo, posiciona o skatista, define a semente `$A7` e 3 vidas, e marca FIRE e RESET como segurados (TC12/TC13).
- **`Update`:**
  - borda do RESET (`SWCHB` bit 0), com prioridade máxima (D01-47);
  - leitura do FIRE;
  - no GAME OVER, só um novo FIRE reinicia;
  - na queda da última vida, ao fim dos 15 quadros, entra em GAME OVER sem proteção, com o mundo e o skatista parados na pose de queda.
- **`Impact`:** desconta exatamente 1 vida.

**ROM.** `step06`, 4096 bytes, SHA-256 `cf2ef049481d95410d2e042016eec7a904b690f68f346cd73dcf5849e96aeedd`, `RomEnd=$F91A`.

**Auditoria.**
- **Overscan:** pior caminho de 1881 de 2263 ciclos (16,9% de margem). O limite estático é conservador: conta duas vezes o `InitGame` (RESET e FIRE no mesmo `Update`), o que não é possível na prática.
- **VBLANK:** inalterado, 18,7% de margem.

**Testes dinâmicos (Stella 6.7.1 sob Xvfb, auxiliar).** `python scripts/test-step06-stella.py` passou com 117 verificações:
- as 93 herdadas do step05, sem alteração;
- `lives-start`: 3 vidas no início;
- `lives-impact`: impacto 3→2, proteção ao fim da queda;
- `lives-protected`: contato protegido não desconta, e depois da proteção desconta 2→1;
- `game-over`: queda da última vida, GAME OVER no quadro 30 com o obstáculo parado em X=91 e o joystick ignorado. Um novo FIRE reinicia com o estado de ligação: X=112, Y=96, 3 vidas, semente `$A7`, sem salto. Soltar e apertar de novo inicia o salto;
- `game-over-held-fire`: FIRE segurado desde a queda não reinicia; é preciso soltar e apertar;
- `timing-gameover`: 300 quadros (F6→F306) com 262 linhas atravessando a queda e o GAME OVER; o controle negativo para em F7.

**Pendente.** A chave RESET não tem comando no debugger do Stella e precisa ser testada visualmente (tecla F2 no Stella), durante o jogo e no GAME OVER. Também falta a confirmação no Stella 7.0c.

## 06.4 e 06.5 — pontuação, vida extra e placar (D06-10/11/12/15)

**Mudança (06.4).**
- **Variáveis novas:** `Score` (3 bytes BCD, seis dígitos) e `NextLife` (próximo marco de vida, em centenas BCD; `$FFFF` = nenhum).
- **`AddScore`:** soma BCD; satura em 999.999 (D01-34). Ao alcançar o marco, ganha 1 vida até o máximo de 5; o marco é consumido mesmo no máximo, e não há marcos depois de 998.000 (D01-37, R01-12).
- **Salto válido:** +10 no ponto em que a travessia é contada (`Passed`), para buraco e cavalete (D01-33). Salto protegido não pontua.
- **`Update`:** a leitura do FIRE virou a sub-rotina `ReadFire`, e o RESET agora salta direto para o jogo. Em todo caminho há um único `InitGame` por quadro, o que remove a dupla contagem da auditoria da 06.3. O comportamento é o mesmo.

**Mudança (06.5, HUD nas linhas 0–15).**
- **Faixa preta de 16 linhas no topo;** o céu fica nas linhas 16–63 (48 linhas) e a rua continua a partir da linha 64 (D06-15).
- **Linhas 1–7: placar de 6 dígitos** com kernel de 48 pixels (P0/P1, três cópias próximas, VDEL), em branco a partir do pixel 48. A fonte dedicada tem 7 linhas por dígito, dentro de uma página, verificada por `IF/ERR`.
- **Linhas 9–11: vidas** como blocos de playfield vermelhos sob o placar (1 a 5 blocos, pixels 48, 56, 64, 72 e 80). As escritas no meio da linha impedem a repetição na metade direita.
- **Linhas 13–14: posicionamento do skatista e do obstáculo,** com a mesma contagem de ciclos de `SetHorizPos`; HMOVE na linha 15 (preta, sem barra visível).
- **O VBLANK agora posiciona os dígitos e monta os ponteiros.** O `HMP1` do obstáculo é calculado no `Prepare`.
- **O espelhamento do skatista** passou para a variável `Facing`, porque o P0 é compartilhado com o placar. Ele é restaurado na linha 15. `InitGame` volta o skatista para a direita, como na ligação.
- **Os zeros à esquerda aparecem** (`000000`).

**ROM.** `step06`, 4096 bytes, SHA-256 `ee40da9f5aa454ef910ba223b13f6ed8c1ce6e3ca7295a6a6c32edd6e5f83312`, `RomEnd=$FB50` (1194 bytes livres antes dos vetores). RAM do jogo `$80`–`$C2` e rascunho do HUD `$C3`–`$D0`.

**Auditoria (`scripts/audit-vblank.py`, adaptada ao HUD).**
- **VBLANK:** pior caso de 2253 de 2726 ciclos, 17,4% de margem.
- **Overscan:** pior caminho de 1475 de 2263 ciclos, 34,8% de margem.
- **Kernel do placar:** 73 de 76 ciclos por linha (contagem por instrução no fonte).
- **Linha 14:** `RESP1` termina no máximo no ciclo 73 (ScreenX=152), e o `WSYNC` seguinte escreve no ciclo 75.

**Testes dinâmicos (Stella 6.7.1 sob Xvfb, auxiliar).** `python scripts/test-step06-stella.py` passou com 146 verificações:
- as 117 anteriores;
- 9 casos de pontuação:
  - +10 no salto;
  - vai-um em 100 e em 100.000;
  - vida no marco de 2.000;
  - marco consumido com 5 vidas;
  - último marco em 998.000;
  - saturação;
  - marco inicial;
  - salto protegido sem pontos;
- 3 casos de ponteiros do placar: `123456`, `789008` e `999999`.

As janelas de 300 quadros continuam com 262 linhas em todos os quadros, inclusive com o obstáculo na borda direita (ScreenX=152).

**Capturas.** Placar `000000` com 3 vidas na ROM real. Variantes de teste, não versionadas, com `123456` e 5 vidas e com `789008` e 1 vida. Todas inspecionadas: dígitos legíveis e alinhados, blocos de vida corretos, céu a partir da linha 16.

**Pendente.** Confirmação visual no Stella 7.0c (roteiro do PR).

## 06.6 — moeda (D06-04..09)

**Mudança.**
- **Moeda = Ball**, 8 px × 8 linhas nas duas, com o valor indicado pela cor (decisão do proprietário em 07/12/2026, que revisa por ora a regra de tamanho da D01-68):
  - comum: dourada (`$1E`), 40 pontos;
  - especial: ciano (`$AE`), 100 pontos;
  - cor via `COLUPF` escrita na linha 15 do HUD, depois dos blocos de vida (D01-69);
  - largura via `CTRLPF`.
- **Geração** (D06-05/06):
  - uma moeda ativa por vez;
  - nasce quando o obstáculo passa pela coluna `CoinTrigger` (56..119, sorteada), entrando inteira na borda direita em X=151 (D06-07);
  - nasce com a borda esquerda a pelo menos 32 px da do obstáculo (folga livre de 24 px, já que o obstáculo tem 8 px) e anda no mesmo passo do mundo; a distância só aumenta quando o obstáculo sai, então os dois nunca se sobrepõem (a primeira versão deste relatório dizia 36 px, medidos com a moeda entrando em X=155; com X=151 o valor correto é 32);
  - LFSR próprio (`CoinSeed`, semente fixa `$5B`), então a sequência de obstáculos não muda;
  - especial quando o LFSR vale 1..51: exatamente 51/255 = 20%;
  - faixa (4 faixas de chão: 76, 96, 116, 136) e próximo gatilho saem do mesmo sorteio.
- **Coleta** (D06-08/09):
  - só no chão (`JumpAge = 34`) e fora da queda, inclusive durante a invulnerabilidade;
  - X: `[CoinX, CoinX+w)` contra `[PlayerX, PlayerX+8)`;
  - Y: `PlayerY − CoinY ∈ [−8, 8)`;
  - roda depois do `Sweep`, então no quadro de impacto nada é coletado (dano primeiro);
  - some ao chegar em X=0.
- **Kernel:**
  - o laço visível foi dividido: o céu (linhas 17–64) mantém o laço anterior, e a rua (65–191) tem o seu próprio, com `lda (CoinPtr),y / sta ENABL` em HBLANK;
  - pior caso de 72 de 76 ciclos por linha (D06-03);
  - a Ball é posicionada na linha 12 do HUD, com o mesmo tempo de `SetHorizPos`;
  - `HMP1` e `HMBL` são escritos na linha 8.
- **Harness:** a área de rascunho do Stella passou de `$D0` para `$E0`, porque a RAM do jogo e do HUD agora vai até `$D9`.

**ROM.** `step06`, 4096 bytes, SHA-256 `6dec2e46c3ec0d36ee3b862502dfdd58ec78b31005ebb9f1425f247111f89151`, `RomEnd=$FCBC` (830 bytes livres). RAM: jogo `$80`–`$C7`, rascunho do HUD e da moeda `$C8`–`$D9`; a pilha usa no máximo 6 bytes a partir de `$FF`.

**Auditoria.**
- **VBLANK:** 2334/2726 ciclos (14,4% de margem). Inclui o pior custo da moeda no `Prepare`, +71 ciclos, medido no interpretador para X de 0 a 155 e os dois tipos (inalterado com a moeda única de 8 px).
- **Overscan:** 1744/2263 ciclos (22,9%). O limite estático é conservador, porque conta o `AddScore` do salto e o da moeda no mesmo `Update`.

**Testes dinâmicos (Stella 6.7.1 sob Xvfb, auxiliar).** `python scripts/test-step06-stella.py` passou com 188 verificações: as 146 anteriores e 42 novas da moeda.
- **Nascimento:** semente `$5B` gera comum, X=151, Y=96 e gatilho 93.
- **Tipo pela semente:** 51 gera especial (Y=136); 52 gera comum.
- **Uma moeda por vez.**
- **Coleta:** comum +40 e especial +100.
- **Bordas de X:** encostando entra, afastada não entra.
- **Bordas de Y:** 7 e −8 coletam; 8 e −9 não.
- **Ground only:** saltando ou caindo não coleta; protegido coleta.
- **Saída:** some em X=0 sem pontos.
- **Dano primeiro:** no quadro de impacto a moeda não é coletada; o controle sem impacto coleta.
- **Tempo:** moeda especial na borda direita por 151 quadros, sempre com 262 linhas.
- **Modelo do LFSR:** período de 255, com 51 especiais.

A suíte do step05 continua com 93 de 93 sobre o step05 (harness movido).

**Capturas.** Variantes de teste, não versionadas, com a moeda numa faixa sem coleta: comum (dourada) e especial (ciano), ambas 8×8. Inspecionadas.

**Teste visual do proprietário (07/12/2026).** A primeira versão (comum 4×4, especial 8×8) funcionou.
- O proprietário quer moedas redondas como o buraco. Isso exige um sprite (player) em vez da Ball. A proposta técnica foi compartilhar o P1 com o obstáculo, em faixas verticais separadas.
- Ele decidiu adiar para a Etapa 07 (P06-01) e, por ora, usar a Ball maior (8×8) nas duas moedas, com cores diferentes para os valores. As 188 verificações passaram de novo com essa mudança.

**Pendente.** Confirmação visual desta versão no Stella 7.0c (roteiro do PR).

## 06.7 — fechamento da Etapa 06

**ROM final.** `step06`, 4096 bytes, SHA-256 `6dec2e46c3ec0d36ee3b862502dfdd58ec78b31005ebb9f1425f247111f89151`, `RomEnd=$FCBC` (830 bytes livres). Hashes dos quatro alvos anteriores inalterados e fixados em `scripts/verify-builds.ps1`.

**Orçamentos.**
- **RAM:** jogo `$80`–`$C7` (72 bytes); rascunho do HUD e da moeda `$C8`–`$D9` (18 bytes); 90 de 128 bytes usados.
- **Pilha:** o aninhamento máximo é `Update → Sweep → AddScore` (e `Update → UpdateCoin → AddScore`), 3 níveis de `jsr`, ou 6 bytes. A reserva é de 16 bytes, e a região livre vai de `$DA` a `$EF`.
- **Laço visível** (contagem por instrução no fonte, com a penalidade de cruzamento de página sempre somada):
  - rua: 31 ciclos depois do `WSYNC` mais 41 antes dele, **72 de 76**;
  - placar: 73 de 76;
  - céu: o laço original, inalterado.
- **VBLANK:** pior caso de 2334 de 2726 ciclos, 14,4% de margem.
- **Overscan:** 1744 de 2263 ciclos, 22,9% de margem (limite conservador).

**Inicialização com RAM aleatória (C06-19).** Três execuções do Stella 6.7.1 com `-dev.ramrandom`, `-dev.cpurandom` e `-dev.tiarandom` ligados. Em todas, depois do `Reset`:
- estado inicial correto: 3 vidas, X=112, Y=96, semente `$A7`, semente da moeda `$5B`, sem moeda ativa;
- 262 linhas no quadro 3 e no quadro 200 depois da partida.

Como o início aleatório pode deslocar o contador de quadros, esses casos comparam o estado só depois de N quadros, sem número absoluto de quadro.

**Suíte final.** `python scripts/test-step06-stella.py` passou com 194 verificações no Stella 6.7.1 (auxiliar), e a suíte do step05 passou com 93 de 93 sobre o step05. As 3 sessões de RAM aleatória fecham o C06-19 nesta suíte.

**Não verificado.** A chave RESET e o Stella 7.0c (Windows) não são automatizáveis aqui. O RESET foi testado visualmente pelo proprietário na 06.3, e as subetapas 06.3 a 06.6 foram aceitas visualmente por ele no Stella 7.0c, pelo `test-pr.ps1`. A ROM foi testada em emulador; **não há validação em hardware** (Etapa 13).

**Desvios do plano aprovado** (todos aprovados pelo proprietário):
- o laço visível ficou em três trechos (placar, céu, rua), e a Ball só roda no da rua (D06-03, alternativa A);
- moeda única de 8×8 com o valor por cor, no lugar do tamanho (D06-04, revisando por ora a D01-68);
- moedas redondas adiadas para a Etapa 07 (P06-01).

