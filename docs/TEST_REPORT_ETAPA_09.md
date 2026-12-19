# Relatório de testes — Etapa 09

## PR 1 — recuperação de ROM

**ROM.** `step09`, 4096 bytes, SHA-256 `2eb94313cecdfe0228c91e89d332412bd249e0270a3817a84735a4c9e09caaf1`. Livres: 291 bytes (282 no fim e 9 antes da fonte), contra 154 no `step08`. RAM igual (111 de 128 bytes).

**O que mudou.** Laços alinhados movidos para o início da ROM; um só laço limpa TIA e RAM; casa e sol posicionados com `SetHorizPos`; um só laço copia cerca, buraco e moeda; joystick e cálculo do nível do dia compactados.

**Equivalência.** `scripts/compare-roms.py` roda `step08` e `step09` com os mesmos comandos num interpretador 6507 e compara, quadro a quadro, linhas, escritas visíveis no TIA, posição dos jogadores quando desenhados e RAM do jogo: 9.000 quadros idênticos, todos com 262 linhas. Não é um emulador do TIA.

**Stella 7.0c (testes rápidos).** Casos de fim de partida, casa e temporização de `test-step09-stella.py`: 60 verificações aprovadas. Auditoria: VBLANK 13,8% e overscan 12,3% de margem. Builds duplos com os hashes anteriores iguais.

**Não verificado.** Bateria completa (fica para o fechamento), tecla RESET e hardware real.
