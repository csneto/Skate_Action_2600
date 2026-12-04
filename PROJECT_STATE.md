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

Kernel 2LK, sprite P0 8×12 multicolorido, céu azul claro, rua cinza clara, movimento provisório e alvo `step03` implementados na branch `feat/step-03-multicolor-foundation`. Build local do alvo: 4096 bytes, SHA-256 `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa`. Stella confirmou `_scanEnd=#262` após diferença de 300 frames (`768→1068`); o controle negativo com `#261` disparou em `#1069`. Etapa 04 permanece PENDING.

## Etapa 04 — IMPLEMENTATION READY FOR REVIEW

Alvo `step04` implementado na branch `feat/step-04-character-movement`, com personagem 8×12, poses Normal/Impulso, movimento direto em X/Y, limite esquerdo visual em X=0, espelhamento horizontal ao mover para a esquerda e posicionamento horizontal alinhado à técnica `complexscene.a`. Build local: 4096 bytes, SHA-256 `6a7ac9a3fbfe0de579366ede4ddef05ccf93fa91df880c32f0fbe7a58d2efe31`. Stella, CI e aprovação do encerramento continuam pendentes.
