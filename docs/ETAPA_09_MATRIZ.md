# Matriz de aceite — Etapa 09

ROM final: `step09`, 4096 bytes, SHA-256 `e6c5065b0c45703f719c9c7fa44c130328f252646ddd901aff1ae7458335aec7`, 29 bytes livres (24 no fim e 5 antes dos textos). PRs #21 e #22 integrados com autorização do proprietário; o PR 3 (título e fechamento) aguarda o teste visual. Decisões no [plano](ETAPA_09_PLANO.md), evidências no [relatório](TEST_REPORT_ETAPA_09.md). "Stella" é o Stella 7.0c com `scripts/test-step09-stella.py`; "interpretador" é `scripts/test-sound.py` e `scripts/compare-roms.py`.

| Critério | Estado | Evidência |
|---|---|---|
| C09-01 builds e hashes | validado | `verify-builds.ps1`: dois builds por alvo, hashes anteriores iguais. |
| C09-02 PR 1 sem mudar imagem nem jogo | validado no interpretador | 9.000 quadros iguais ao `step08`. |
| C09-03 título ao ligar, FIRE começa | validado no Stella | Mundo e relógio parados no título. |
| C09-04 o aperto que começa não pula | validado no Stella | FIRE segurado ao ligar não começa. |
| C09-05 fim de jogo leva ao título | validado no Stella | FIRE segurado não passa do título. |
| C09-06 cada evento toca seu som | validado no interpretador | Tom, duração e altura de cada efeito. |
| C09-07 alerta nos segundos 5 a 1 | validado no interpretador | Cinco bipes, um por segundo. |
| C09-08 colisão vence o alerta; RESET silencia | validado no interpretador | RESET não é acionável no Stella sem janela. |
| C09-09 262 linhas | validado no Stella | Janelas de 300 quadros, com controle negativo; título, fim de jogo e telas de chegada. |
| C09-10 ROM, pilha e saldo | validado | 4096 bytes, 16 de pilha, RAM 112 de 128, 29 bytes livres, abaixo do mínimo de 32 da D09-09. |
| C09-11 VOCE PERDEU! no GAME OVER | validado no Stella | Captura e 262 linhas. |
| C09-12 melodia de início | validado no interpretador | 8 notas em um segundo; não toca nos dias seguintes. |
| C09-13 melodia de chegada | validado no interpretador | A antiga melodia de início (15 notas) toca uma vez ao chegar em casa. |

**Pendências carregadas para a Etapa 10.**
- Reserva de ROM abaixo de 10% (exceção D09-09); 29 bytes livres, 3 abaixo do mínimo de 32, aguarda aceite.
- Overscan com 7,8% de margem no pior caminho estático, abaixo da meta de 10%.
- Som, RESET e telas só foram julgados no emulador; sem hardware real.
- Teste longo de 10.000 quadros e 30 minutos.
