# Arquitetura conceitual
## Hardware e ferramentas
6507 (~1,19 MHz NTSC), RIOT 6532 com 128 bytes RAM e temporizador, TIA vídeo/áudio/colisões. ROM 4 KiB sem bank switching; endereço lógico $F000–$FFFF, espelhado no barramento de 13 bits. Vetores finais $FFFA–$FFFF (RESET obrigatório). RAM $80–$FF, pilha espelhada, reservar $F0–$FF inicialmente. Windows nativo, DASM, Stella, VS Code, PowerShell, Git/GitHub, Codex; Copilot auxiliar. Sem dependências adicionais obrigatórias.
## Frame e responsabilidades
262 linhas: 3 VSYNC, 37 VBLANK, 192 visíveis, 30 overscan. 76 ciclos por linha. Lógica e controles a cada frame, preparação gráfica nas janelas não visíveis. Kernel por regiões: placar, céu, horizonte, rua 2LK, indicadores; telas estáticas especializadas. Alocação preliminar 16/48/12/88/28 linhas, total 192; incluir transições e reposicionamento dentro dessas regiões ou redistribuir justificadamente. 2LK é duas linhas físicas com 76 ciclos cada, não janela arbitrária de 152 ciclos. Atualizar cores por linha desde protótipo gráfico; diagnóstico Etapa 02 não é protótipo de gameplay.
## TIA
P0 skatista (8×12 bits, 24 scanlines em 2LK; largura 8 ou 16 pixels); P1 obstáculo; Ball moeda (larguras propostas 2/4, podendo 4/8); PF cenário e duas faixas decorativas. M0/M1 reserva. COLUPF compartilhado com Ball; COLUP0/1 com respectivos missiles. Playfield 20 bits por meia tela; padrões repetidos ou refletidos. Reutilizar P0/P1/Ball nas regiões de céu e HUD, temporizar reposicionamento. Casa e sol simultâneos devem ser testados. Sem alternância intencional de objetos entre frames; sobreposição física pode exigir definir prioridade de desenho sem mudar colisões lógicas. Fonte dedicada numérica, placar de seis dígitos, dia 2, vidas 1, distância 4, tempo 2; distribuir em sublinhas se necessário. Não prometer cores independentes na mesma scanline.
## Organização lógica
Main loop -> estado geral -> input -> player -> objetos -> colisões -> resolução de eventos -> indicadores -> apresentação -> kernel. Separação funcional, não duplicar todo estado na RAM. Estados TITLE, INIT_DAY, PLAYING, DAY_CLEAR/NEXT_DAY, GAME_OVER; estados do personagem normal/salto/queda/invulnerável; solar independente da distância. Prioridade final e de dano em GAME_DESIGN. Áudio por tabelas, dois canais, atualização por frame; canal 0 ações, canal 1 eventos gerais como alocação preliminar.
## Estrutura-alvo (criação incremental)
```
src/main.asm
src/constants.asm
src/ram.asm
src/init.asm
src/frame.asm
src/input.asm
src/player.asm
src/objects.asm
src/collision.asm
src/game.asm
src/score.asm
src/kernel.asm
src/hud.asm
src/audio.asm
src/data/{sprites,digits,tables}.asm
src/include/{vcs.h,macro.h}
scripts/
tests/
docs/
build/
.github/workflows/
README.md
CHANGELOG.md
```
Montagem única DASM; macros ou inline quando necessário para ciclos; instruções documentadas. Não criar módulos vazios antecipadamente. Artefatos BIN/LST/SYM, relatório, testes; build descartável conforme política Git. Documentar versão e origem/licença de includes. Referência técnica indicada nas discussões: Stella Programmer's Guide (https://www.atariage.com/2600/programming/2600_101/docs/stella.html), DASM (https://dasm-assembler.github.io/), Stella (https://stella-emu.github.io/). Nenhuma validação prática nesta etapa.
