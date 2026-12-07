# Matriz de aceite — Etapa 06

ROM final: SHA-256 `6dec2e46c3ec0d36ee3b862502dfdd58ec78b31005ebb9f1425f247111f89151`, 4096 bytes, `RomEnd=$FCBC`. Subetapas 06.0 a 06.6 integradas pelos PRs #6, #8, #9, #10, #11 e #12, cada uma com teste visual e autorização do proprietário. Evidências e comandos em [relatório](TEST_REPORT_ETAPA_06.md); decisões em [plano](ETAPA_06_PLANO.md). "Stella" significa Stella 6.7.1 auxiliar sob Xvfb (`scripts/test-step06-stella.py`, 194 verificações); o aceite visual foi feito pelo proprietário no Stella 7.0c.

| Critério | Estado | Evidência |
|---|---|---|
| C06-01 builds e hashes | validado | Dois builds por alvo na CI, hashes dos cinco alvos fixados em `verify-builds.ps1`; step06 `6dec2e46c3ec…`. |
| C06-02 pendência de VBLANK do step05 | fechado na 06.0/06.2 | [Auditoria](AUDIT_VBLANK_STEP05.md); `Update` movido para o overscan. |
| C06-03 regressão herdada | validado no Stella | As 93 verificações do step05 passam inalteradas no step06. |
| C06-04 geração e proporção da moeda | validado no Stella | Semente própria, nascimento no gatilho, uma moeda ativa; modelo do LFSR: período 255 e 51 especiais (20%). Cores: dourada 40, ciano 100 (D06-04 revisada). |
| C06-05 coleta única no chão | validado no Stella | Coleta +40/+100 uma vez; não coleta no ar nem na queda; coleta com proteção. |
| C06-06 bordas e sobreposição | validado por inspeção e argumento | Bordas de X e Y testadas nos dois lados; moeda entra inteira em X=151 e some em X=0 (Ball sem recorte, D06-07); a moeda anda no passo do mundo a ≥ 32 px do obstáculo, então não se sobrepõem. Sem teste automático de pixel; capturas inspecionadas. |
| C06-07 +10 por salto válido | validado no Stella | Buraco e cavalete; salto protegido não pontua. |
| C06-08 BCD e saturação | validado no Stella | Vai-um em 100 e 100.000; saturação em 999.999. |
| C06-09 vidas e vida extra | validado no Stella | 3 vidas, −1 por impacto, +1 em 2.000 (máximo 5). |
| C06-10 marco no máximo e impacto simultâneo | validado | Marco consumido com 5 vidas e último marco em 998.000 testados. No quadro de impacto nada é premiado: o caminho do impacto não chega ao `AddScore` do salto, e a coleta exige `FallLeft = 0`; o caso `coin-damage-first` confirma. |
| C06-11 GAME OVER | validado no Stella | Queda, mundo parado, placar visível, FIRE reinicia só após soltar. |
| C06-12 RESET | validado visualmente | Chave RESET sem comando no debugger; testada pelo proprietário na 06.3. Prioridade máxima por construção (`Update` testa antes do FIRE). |
| C06-13 dano antes da coleta | validado no Stella | `coin-damage-first` e controle `coin-damage-control`. |
| C06-14 HUD legível | validado visualmente | Placar de 6 dígitos com zeros à esquerda e vidas em blocos; capturas e teste do proprietário. |
| C06-15 laço ≤ 76 ciclos | validado | Rua 72, placar 73 (contagem por instrução com penalidades de página); 262 linhas em todos os quadros medidos. |
| C06-16 VBLANK e overscan ≥ 10% | validado | VBLANK 14,4% e overscan 22,9% (limite conservador), pela auditoria estática na CI. |
| C06-17 RAM, pilha e ROM | validado | RAM 90 de 128 bytes, pilha de 6 bytes (reserva de 16), 830 bytes de ROM livres. |
| C06-18 janelas de 300 quadros | validado no Stella | Janelas herdadas com controle negativo, `timing-gameover`, `coin-timing`. |
| C06-19 RAM aleatória | validado no Stella | 3 partidas com RAM, CPU e TIA aleatórios: estado inicial correto e 262 linhas. |

**Pendências carregadas.**
- **P06-01:** moedas redondas, previstas para a Etapa 07.
- **Hardware:** sem validação em Atari 2600 real (Etapa 13).
- **Stella 7.0c:** a suíte automática roda aqui no 6.7.1; o proprietário confirma visualmente no 7.0c.
