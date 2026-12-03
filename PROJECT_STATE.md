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

## Etapa 03 — EM IMPLEMENTAÇÃO

Kernel 2LK, sprite P0 8×12 multicolorido, rua estática, movimento provisório e alvo `step03` implementados na branch `feat/step-03-multicolor-foundation`. Build local do alvo: 4096 bytes, SHA-256 `2063707d0e33d0071dab54092d43f0b55c68dd4ca1bf4e26b10d4c7389b85f44`. Captura/debugger Stella e teste de 300 frames permanecem pendentes; não marcar como COMPLETED antes dessas evidências.
