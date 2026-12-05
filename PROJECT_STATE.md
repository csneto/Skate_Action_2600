# Project State

## Etapa 02 — COMPLETED

- PR #1 integrado à `main` em `367b97a7b120c47da23f21c37c8d15a605dbf84f`; CI pós-merge aprovada.
- Branch de trabalho: `fix/step-02-closeout`.
- Correção aplicada: `InitRAM` grava `#$00` em `$80-$FF` e mantém `SP=$FF`.
- ROM atual: 4.096 bytes; SHA-256 `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`.
- DASM 2.20.16 identificado por banner e SHA-256 do executável; Stella 7.0c local registrado em `docs/ENVIRONMENT.md`.
- Aceite vigente: 300 frames consecutivos. Os 1.800 frames são históricos da ROM anterior.
- Stella: RAM zerada após `InitRAM`, `SP=FF`, imagem estável, 192 linhas visíveis e total 262; controle negativo `#261` acionado.

PR corretivo #2 integrado em `965a77b9729124365b84b56b744590b6c5aaf7fc`; CI pós-merge aprovada no run #7. `main` local sincronizada nesse SHA.

## Etapa 03 — COMPLETED

Kernel 2LK, sprite P0 8×12 multicolorido, céu azul claro, rua cinza clara, movimento provisório e alvo `step03` implementados na branch `feat/step-03-multicolor-foundation`. Build local do alvo: 4096 bytes, SHA-256 `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa`. Stella confirmou `_scanEnd=#262` após diferença de 300 frames (`768→1068`), e o controle negativo com `#261` disparou em `#1069`.

## Etapa 04 — COMPLETED

PR #4 integrado à `main` em `63364c846c5cf758ed39c5b089684982d8eb1cec`. A [CI pós-merge](https://github.com/csneto/Skate_Action_2600/actions/runs/47260328358) passou nos três alvos.

ROM `step04` validada com DASM e Stella 7.0c. Limites X=0–152 e Y=72–144. ROM de 4096 bytes, SHA-256 `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a`. O aceite aprovado usa `stepWhile` nos testes de temporização. Ver [relatório da Etapa 04](docs/TEST_REPORT_ETAPA_04.md).

## Etapa 05 — REVIEW

Implementação completa: salto via FIRE, obstáculos (buraco e cavalete), colisão com sweep interpolado, impacto e recuperação.

ROM `step05` construída com DASM 2.20.16. Limites X=0–120, Y=72–144. ROM de 4096 bytes, SHA-256 `0946bd774f3e61e141ad024de17c54dfe12c4f32110cf561aeb4d4668e167d3f`.

Branch: `feat/step-05-jump-obstacles-collision`.
Commit: `aab32e5` (feat: implement etapa 05 jump, obstacles and collision).

Builds reproduzíveis confirmados (DASM 2.20.16, verify-builds.ps1).

Testes formais no Stella aguardando execução:
- Python test harness: `scripts/test-step05-stella.py`
- Control script: `scripts/stella-step05-control.script` (262 linhas × 300 frames)
- Negative script: `scripts/stella-step05-negative.script` (expectativa 261)

Ver [matriz de aceite](docs/ETAPA_05_MATRIZ.md) e [relatório técnico](docs/TEST_REPORT_ETAPA_05.md).

