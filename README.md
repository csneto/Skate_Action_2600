# Skate Action 2600

Port do jogo ASCII em C++ Skate Action (2011) para o Atari 2600, concluído na v1.0.0. Para a história e todas as fases do projeto, leia [docs/FASES_DO_PROJETO.md](docs/FASES_DO_PROJETO.md).

## Veja o jogo rodando

Partida jogada na v1.0.0, com 1 min 24 s: [assistir no YouTube](https://youtu.be/bihKD9Jon7k).


## Build local

Na raiz do repositório:

```powershell
powershell -NoProfile -File .\scripts\build.ps1
```

Para montar a fundação gráfica:

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
powershell -NoProfile -File .\scripts\run.ps1 -Step03
```

Para a Etapa 04 (personagem e movimentação):

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step04
powershell -NoProfile -File .\scripts\run.ps1 -Step04
```

Para a Etapa 05 (salto e obstáculos):

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step05
powershell -NoProfile -File .\scripts\run.ps1 -Step05
```

## Teste prático no Stella

O fluxo padrão já abre o Stella com a ROM correta e monta automaticamente se necessário:

```powershell
powershell -NoProfile -File .\scripts\run.ps1 -Step03
```

Para o debugger, acrescente `-Debugger`. O procedimento completo para esta e para as próximas etapas está em [docs/TEST_WORKFLOW.md](docs/TEST_WORKFLOW.md).

O build gera `build/diagnostic.bin`, `.lst`, `.sym` e `build-report.json`. O script falha se DASM não for encontrado, retornar código diferente de zero ou produzir uma ROM que não tenha exatamente 4096 bytes.

Para abrir no Stella:

```powershell
powershell -NoProfile -File .\scripts\run.ps1 -Debugger
```

Ferramentas locais ficam fora do Git em `.tools/`. Para baixá-las e conferi-las por SHA-256 (DASM 2.20.16 e Stella 7.0c), rode na raiz:

```powershell
powershell -NoProfile -File .\scripts\setup-tools.ps1
```

O script é idempotente; `-Force` baixa e extrai de novo, `-Tool dasm|stella` limita a uma ferramenta. O inventário, hashes, critérios e limitações estão em `docs/TEST_REPORT_ETAPA_03.md`.

Após aprovação e autorização para integrar uma etapa, o PR deve ser integrado à `main`, validado novamente pela CI pós-merge e registrado no estado do projeto. A política completa está em [docs/TEST_WORKFLOW.md](docs/TEST_WORKFLOW.md).

## Continue development with any agent

Start with [AGENTS.md](AGENTS.md), [current roadmap](docs/ROADMAP.md), [working design](docs/GAME_DESIGN.md), and [Stage 07 planning prompt](docs/PROMPT_ETAPA_07.md). Original reference documentation is in [docs/original](docs/original/README.md). Full Stage 01 archive and raw C++ source still need import; see inventory. Stage 06 is complete (see docs/ETAPA_06_MATRIZ.md); Stage 07 is pending, not automatically authorized.
