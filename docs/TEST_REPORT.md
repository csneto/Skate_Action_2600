# Test report — Etapa 02

## Implementado

- `src/diagnostic.asm` usa mapeamento NTSC de 4 KiB, vetores em `$FFFA`, inicializa `$80-$FF`, reserva efetivamente a pilha em `$F0-$FF` e produz 3+37+192+30 linhas por frame.
- `scripts/build.ps1` monta com `-f3`, `-o`, `-l`, `-s`, valida saídas e tamanho, e grava SHA-256.
- `scripts/run.ps1` abre a ROM validada no Stella, opcionalmente com `-debug`.

## Build executado

O build local foi executado duas vezes com o mesmo DASM. Ambas produziram 4096 bytes e SHA-256 `a1d24dd2f8eb2a6e9245300947460a84976fc389064cc07c2f65f1ae1edc2d44`. O executável DASM usado tem SHA-256 `9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99`.

Os seis bytes finais foram conferidos no BIN como três ponteiros little-endian para `$F000` (`00 F0 00 F0 00 F0`).

## Validação no Stella

O teste padrão foi reduzido para 1.800 frames por decisão do usuário. Pelo `@Computer`, o Stella 7.0c abriu a ROM em modo debugger e exibiu a imagem diagnóstica estável com três faixas coloridas (amarela, ocre e vermelha), delimitadas por áreas pretas.

Evidências observadas no debugger:

- no primeiro avanço, `Frame=1`, `Scn Ln=21`, `SP=FF` e RAM `$80=00`;
- após 1.800 avanços de frame, `Frame=1800` e `Scn Ln=262`;
- após 232 avanços de scanline, o debugger mostrou `Scn Ln=232/262`, confirmando a transição dentro do frame seguinte;
- a matriz de RAM permaneceu zerada na inicialização e o registrador de pilha permaneceu em `SP=FF`;
- o código e a listagem mostram 3 linhas de VSYNC, 37 de VBLANK, 192 visíveis (três blocos de 64) e 30 de overscan, totalizando 262 linhas.

Como controle negativo, a condição de breakpoint com expectativa incorreta `_scanEnd != #261` foi ativada no primeiro frame e interrompeu a execução. Isso demonstra que o breakpoint detecta uma contagem de linhas incorreta; a condição de aceite usada para a ROM é `_scanEnd != #262`.

O teste de 1.800 frames não apresentou divergência de contagem. O alvo original de 10.000 frames não é declarado como executado nesta validação, pois foi explicitamente reduzido.

## Limitações

O hash do ZIP do Stella é local porque o release não expõe digest. A consulta WMI do SO foi negada. As mensagens antigas sobre `diagnostic.script`/`diagnostic.cfg` ausentes são referências de configuração global do Stella; a listagem e o arquivo de símbolos da ROM do projeto foram carregados com sucesso. Merge não foi realizado; a integração continua condicionada à autorização do usuário.
