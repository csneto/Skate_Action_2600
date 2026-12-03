# Test report — Etapa 02

## Implementado

- `src/diagnostic.asm` usa mapeamento NTSC de 4 KiB, vetores em `$FFFA`, inicializa `$80-$FF`, reserva efetivamente a pilha em `$F0-$FF` e produz 3+37+192+30 linhas por frame.
- `scripts/build.ps1` monta com `-f3`, `-o`, `-l`, `-s`, valida saídas e tamanho, e grava SHA-256.
- `scripts/run.ps1` abre a ROM validada no Stella, opcionalmente com `-debug`.

## Build executado

O build local foi executado duas vezes com o mesmo DASM. Ambas produziram 4096 bytes e SHA-256 `a1d24dd2f8eb2a6e9245300947460a84976fc389064cc07c2f65f1ae1edc2d44`. O executável DASM usado tem SHA-256 `9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99`.

Os seis bytes finais foram conferidos no BIN como três ponteiros little-endian para `$F000` (`00 F0 00 F0 00 F0`).

## Ainda não medido

O Stella 7.0c abriu a ROM em modo debugger e permaneceu responsivo, mas o canal de automação de janelas não estava disponível para inspecionar a tela ou emitir comandos do debugger. Portanto não se afirma a imagem estável, as transições observadas, o breakpoint de falha ou 10.000 frames.

## Limitações

O hash do ZIP do Stella é local porque o release não expõe digest. A consulta WMI do SO foi negada. A criação/alteração de repositório privado, PR e merge não foi realizada automaticamente.
