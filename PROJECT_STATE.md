# Project State

## Etapa 02 — em execução local

- Baseline histórica: preservada em `etapas/` e não incluída na implementação.
- Branch de trabalho: `feat/step-02-environment`.
- DASM: v2.20.16 Windows ZIP, SHA-256 `5ffaba02afb2fda824d13a4f680c8105aad8297a6d40df647fb4beabb0270202`.
- Stella: 7.0c Windows ZIP, SHA-256 local `44102ccf8af74b021cf143db346e561c5d6ed2a2e91d79ee6d3c99d7c42f4653`; o release consultado não publica digest.
- CI e build local são independentes de instalação por pacote.

O teste de longa duração foi reduzido por decisão do usuário para 1.800 frames; o estado só deve ser marcado `COMPLETED` após a revisão da ROM no Stella, a evidência desse teste e a aprovação do usuário para integração.

Validação local concluída no Stella: imagem diagnóstica estável, `Frame=1800`, `Scn Ln=262`, transição observada em `Scn Ln=232/262`, `SP=FF` e RAM inicial `$80=00`. O controle negativo com expectativa `#261` acionou o breakpoint no primeiro frame. A integração permanece aguardando autorização.
