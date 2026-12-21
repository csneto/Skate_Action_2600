# Relatório de testes — Etapa 10 (PR 24)

**ROM.** `step09`, SHA-256 `a049db8fc0db71b5873d0528b5ae2e637b97cdbe127abef8bfbb4422154a82d1`, 4096 bytes, 24 bytes livres, RAM 112/128.

**Mudanças testadas.** Intervalo entre obstáculos por dia, sol em 27 passos, alarme de 10 s, barricada como coluna preta (Ball do TIA) na rua inteira com faixa de P1 cobrindo a faixa amarela, buraco e barricada inteiros nas bordas (a cadeia de deslocamento saiu).

**Verificações.** `verify-builds.ps1`: builds duplos, todos os hashes. `audit-vblank.py`: PASS, VBLANK 30,5% de margem (antes 13,8%, pois o deslocamento de linhas saiu) e overscan 8,0% (antes 7,8%). `test-step09-stella.py` no Stella 7.0c: 565 verificações aprovadas (as antigas da barricada por pista foram trocadas por casos da coluna). `test-sound.py`: 34 aprovadas. Capturas do Stella conferidas à vista (barricada em 100, na borda 152 e à esquerda, buraco).

**Teste longo (`scripts/test-longrun.py`, interpretador 6507).** Sete cenários de 10.000 quadros e uma corrida contínua de 108.000 quadros (30 minutos de jogo) com joystick, FIRE e RESET aleatórios e repetíveis. Por quadro: 262 linhas, valores dentro das faixas (BCD, vidas, dia, posições, estado, byte ENABL), sem travamento por mais de 40 s. Resultado: nenhuma falha; na corrida de 30 min houve 326 vidas perdidas e 107 retornos ao título. O controle negativo (vidas=9 injetadas) é acusado no quadro 4.

**Limites.** O interpretador não é um emulador do TIA: a imagem foi conferida no Stella só nas capturas. Sem teste em hardware real, sem teste de ouvido e sem bateria completa das etapas anteriores (as ROMs anteriores não mudaram; seus hashes estão fixados).
