# Relatório de teste — Etapa 03

## Ambiente e build

- DASM: `2.20.16`, executável SHA-256 `9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99`.
- Stella: pacote local `7.0c`; captura/debugger ainda pendentes.
- Comandos:

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target diagnostic
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
```

O alvo diagnóstico conserva SHA-256 `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`. O alvo gráfico gera `build\step03\step03.bin`, 4096 bytes, SHA-256 `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa`, além de LST, SYM e `build-report.json`. Os vetores dos dois são `00 F0 00 F0 00 F0`.

## Controle adaptado da referência

A rotina de direções foi alinhada ao exemplo `controls.a` do 8bitworkshop: P0 usa `SWCHA` com `D7=direita`, `D6=esquerda`, `D5=baixo` e `D4=cima`, em nível baixo. A amostra continua sendo armazenada uma vez por quadro em `JoyState`, permitindo diagonais ao processar os dois eixos da mesma leitura.

Referência consultada: [8bitworkshop Atari 2600 controls example](https://8bitworkshop.com/latest/?platform=vcs&file=examples%2Fcontrols.a).

O build foi executado localmente com sucesso para os dois alvos. Dois builds consecutivos de cada alvo produziram os mesmos hashes; a comparação também está configurada na CI para ambos.

CI de push: run `#33`, workflow `build`, conclusão `success`; o job `diagnostic-rom` passou e inclui a montagem/repetição do alvo `step03`.

## Memória e temporização deduzidas

- ROM útil: `$F000..$F117` = 280 bytes; padding: 3810 bytes antes dos vetores.
- RAM: 4 bytes de estado; 124 bytes permanecem fora do estado atual, com `$F0..$FF` reservado à pilha.
- Profundidade máxima observada/calculada da pilha: 0 bytes usados; não há `JSR`, `PHA` ou `PHP` no caminho principal.
- Kernel 2LK: tabela contém 24 bitmaps e 24 cores físicos, com cada linha lógica duplicada; há uma instrução `STA WSYNC` por scanline física, portanto 24 scanlines físicas.
- Cada trecho de scanline do kernel tem grande margem para 76 ciclos: a carga de cor/bitmap e a escrita em TIA ocorre antes de `WSYNC`; branches e cruzamentos foram mantidos em páginas próximas e a listagem deve ser a fonte final para auditoria de ciclos.

## Matriz de aceite

| Critério | Estado | Evidência/pendência |
|---|---|---|
| C03-01 Build e regressão | atendido localmente | Dois alvos montam; tamanho, artefatos e vetores conferidos; CI configurada para repetir ambos. |
| C03-02 Multicor no mesmo frame | implementado, visual pendente | `SpriteColors` alterna `$1E`, `$C6` e `$0E` nas 12 linhas; captura do Stella ainda não obtida. |
| C03-03 Kernel 2LK | atendido por listagem | 24 iterações físicas, uma `WSYNC` por linha e tabela 24+24; debugger ainda não confirmou visualmente as 24 linhas. |
| C03-04 Movimento e limites | implementado, teste manual pendente | SWCHA amostrado uma vez; X/Y limitados; diagonais derivam da mesma amostra. |
| C03-05 Quadro NTSC | deduzido da listagem | 3+37+192+30 implementado; teste de 300 frames e condição negativa no Stella pendentes. |
| C03-06 Memória | atendido por análise estática | 4 KiB, sem bank switching, `$F0..$FF` reservado, uso RAM e padding registrados. |

## Pendências honestas

O canal de controle nativo do Windows retornou erro de pipe indisponível ao tentar abrir/observar o Stella. Não foi alegada captura, medição de debugger, teste de 300 frames ou confirmação física. Para concluir: executar `scripts\run.ps1 -Step03 -Debugger`, observar as 24 scanlines do P0, testar repouso/direções/diagonais/extremos e registrar a captura junto deste SHA.

Tentativa adicional: o `autoexec.script` temporário do Stella foi testado para executar `frame 300`, `saveSes` e `saveSnap`, mas o Stella encerrou sem produzir sessão/captura válida. O arquivo temporário foi removido; não há evidência de 300 frames nesta sessão.
