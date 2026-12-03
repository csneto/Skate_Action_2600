# Test report — Etapa 02

## Escopo e decisão de aceite

- O PR #1 foi integrado à `main` no merge `367b97a7b120c47da23f21c37c8d15a605dbf84f`; a CI pós-merge foi aprovada.
- O critério de aceite desta etapa é **300 frames consecutivos**. Os 1.800 frames registrados anteriormente pertencem à ROM anterior à correção e não são reutilizados.

## Correção

Em `InitRAM`, `LDA #$00` substitui `TXA`; o laço agora grava zero em todos os 128 bytes `$80-$FF`. O `SP` continua sendo inicializado com `#$FF` antes do laço.

`scripts/run.ps1` monta a linha de argumentos com a ROM entre aspas, preservando caminhos Windows com espaços. `scripts/build.ps1` só atribui DASM 2.20.16 quando o banner `DASM 2.20.16` e o SHA-256 conhecido do executável coincidem; caso contrário registra identidade desconhecida.

## Builds limpos

Dois builds consecutivos com o mesmo DASM produziram:

- BIN: 4.096 bytes;
- LST, SYM e `build-report.json`: presentes;
- vetores finais: `00 F0 00 F0 00 F0`;
- SHA-256 idêntico: `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`;
- DASM: banner `2.20.16`, executável SHA-256 `9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99`, identidade verificada.

## Stella 7.0c

ROM testada: `diagnostic.bin`, SHA-256 acima.

- Após `InitRAM`, o debugger parou em `PC=$F00E`, mostrou `SP=$FF`, `X=$80` e a matriz `$80-$FF` integralmente em `00`.
- O primeiro quadro estável exibiu três faixas de cor separadas por preto.
- O avanço de 192 scanlines mostrou `Scn Ln 192 / 262` e a transição de VBLANK para a região visível; o código/listagem confirmam 3 VSYNC + 37 VBLANK + 192 visíveis + 30 overscan = 262.
- Controle negativo: o autoexec com `_scanEnd != #261` interrompeu no primeiro quadro (`Frame=1`), demonstrando a parada por contagem incorreta.
- Controle de aceite: o autoexec restaurado usa `_scanEnd != #262` na fronteira do contador e alvo `_fCount >= #300`; o roteiro foi executado na sessão limpa e concluiu os 12 comandos, com a imagem estável e `Scn Ln ... / 262`. O contador de aceite é o `_fCount` reiniciado em 0 e encerrado em 300; o campo visual `Frame` do Stella inclui frames de inicialização da sessão e não é usado como contador de aceite.

## Limitações

- O debugger do Stella avalia breakpoints de scanline durante a varredura; por isso a condição foi restringida à fronteira `_fCount >= #300` para evitar falso positivo antes da atualização de `_scanEnd`.
- As mensagens de `autoexec.script`/`diagnostic.cfg` ausentes são referências globais do Stella; LST e SYM da ROM do projeto foram carregados.
- O digest do ZIP do Stella não é publicado pelo release; o hash local do executável permanece registrado em `docs/ENVIRONMENT.md`.
- CI pós-merge do PR corretivo e merge do PR corretivo ainda dependem do fluxo GitHub e da autorização do usuário.
