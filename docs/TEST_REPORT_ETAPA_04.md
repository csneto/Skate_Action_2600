# Relatório de teste — Etapa 04

## Build

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target diagnostic
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
powershell -NoProfile -File .\scripts\build.ps1 -Target step04
```

| alvo | tamanho | SHA-256 |
|---|---:|---|
| diagnostic | 4096 | `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5` |
| step03 | 4096 | `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa` |
| step04 | 4096 | `5ec30e06ad76437fbf13744827fcca204a79fe0e3821379cacd761e9d255cba8` |

Cada alvo foi recompilado e o `step04` teve SHA idêntico em duas execuções. O script remove somente BIN/LST/SYM/relatório do alvo. Os seis bytes finais da listagem são `00 F0 00 F0 00 F0`.

## Auditoria estática

- RAM de jogo: `$80–$89`; `$F0–$FF` reservado à pilha.
- Inicialização: `PlayerX=128`, `PlayerY=96`, fase e contadores zerados.
- SWCHA é lido uma vez em VBLANK e salvo em `JoyState`; D7/D6/D5/D4 são direita/esquerda/baixo/cima, ativos em nível baixo.
- Limites inclusivos: X `$10..$99` (16..153) e Y `$48..$90` (72..144).
- Fase 0..15; a pose usa a fase anterior ao incremento. Neutro ou bloqueio total grava Normal e zera a fase.
- Dados gráficos: duas tabelas de 24 bytes e cores compartilhadas de 24 bytes, total real 72 bytes. Endereços: Normal `$F160`, Impulso `$F178`, cores `$F190`.
- Kernel: 12 linhas lógicas × 2 = 24 scanlines físicas; frame nominal 3 + 37 + 192 + 30 = 262.
- ROM útil até `$F1A7`; vetores em `$FFFA`; sem bank switching.

## Stella e pendências

O executável local existe em `.tools\stella\expanded\Stella-7.0c\Stella.exe`, mas o controle nativo retornou: `Computer Use native pipe is unavailable: failed to connect native pipe: O sistema não pode encontrar o arquivo especificado. (os error 2)`. Não foram declaradas capturas, passos no debugger, 300 quadros ou SP medidos.

Quando disponível, abrir `build\step04\step04.bin` com `scripts\run.ps1 -Step04 -Debugger`, usar `stella-step04-control.script` em `FrameObservation`, confirmar `_scanEnd + 256 * _scanEndHi == 262`, repetir com expectativa 261 e testar diagonais, extremos, troca de direção, poses e SP.
