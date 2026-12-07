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
