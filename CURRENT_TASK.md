# Current Task

## Etapa 02 — COMPLETED

Correção integrada no PR #2; CI do PR e CI pós-merge aprovadas. Evidências do Stella, critério formal de 300 frames consecutivos e limitações do debugger estão preservados.

## Etapa 03 — COMPLETED

Fundação gráfica multicolorida concluída no PR #3. Build, movimento, debugger e teste de 300 frames foram validados.

## Etapa 04 — COMPLETED

Aceite aprovado, PR #4 integrado e CI pós-merge aprovada. Use `stepWhile` para os próximos testes de temporização no Stella conforme [o fluxo de teste](docs/TEST_WORKFLOW.md).

## Etapa 05 — integrada; validações pendentes

Salto, obstáculos e colisões implementados em `feat/step-05-jump-obstacles-collision`.

Implementação completa:
- Salto via FIRE edge detection com 34 quadros e platô Z=10 de dez quadros
- Dois tipos de obstáculos: buraco e cavalete
- Colisão por software com sweep interpolado
- Impacto: 15 quadros congelado, 90 de invulnerabilidade com pisca
- Quatro poses P0 (Normal, Impulso, Salto, Queda)
- Limites X=0–120, Y=72–144 preservados
- ROM final: duas janelas de 300 quadros com 262 scanlines, controles negativos e fronteira confirmada por passo no Stella 7.0c.

ROM: 4096 bytes, SHA-256 de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d.

Caixa vertical do buraco atualizada para [Yo+22, Yo+34), correspondente às 12 scanlines da elipse. Stella confirmou impacto em Y=104 e ausência de impacto por toque de borda em Y=109, com Yo=96.

Buracos e cavaletes permanecem ativos e avançam após o impacto até sair da tela; a contagem para o próximo começa na saída.

Cavalete: sprite 8×12 vermelho escuro na cor $44, caixa X=[O+1,O+7), Y=[Yo+10,Yo+22). Salto em andamento permite a passagem; após o pouso, colisão volta a valer.

Etapa declarada concluída a pedido do usuário; aceite visual confirmado. Builds duplos e suíte Stella da ROM final passaram. Permanecem pendentes a regressão histórica prática exaustiva e a auditoria do pior caminho de VBLANK; ver [matriz](docs/ETAPA_05_MATRIZ.md) e [relatório](docs/TEST_REPORT_ETAPA_05.md). PR #5 integrado após autorização em `5e6eae65857d30380e0fc9b66e421110eb595909`; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557). Etapa 06 permanece pendente.


## Etapa 05.1 — documentação de transferência (07/12/2026)

Consolidação publicada: [AGENTS.md](AGENTS.md), [roadmap operacional](docs/ROADMAP.md), [design recuperado](docs/GAME_DESIGN.md), [matriz de rastreabilidade](docs/REQUIREMENTS_MATRIX.md), [referências originais](docs/original/README.md), [prompt Etapa 06](docs/PROMPT_ETAPA_06.md). A Etapa 05 continua integrada com as duas pendências técnicas registradas. A Etapa 06 está PENDING, planejamento sujeito à aprovação. O pacote definitivo da Etapa 01 e os fontes originais foram localizados, mas não foi possível extrair seus bytes; importação e reconciliação dos 93 IDs ainda pendentes. Nenhum código ou ferramenta foi alterado. Baseline de código anterior a esta consolidação: `45ef8bd8f2f33b63489f9af1a64d23aa98f540ca`, CI 47477803009 aprovada.

## Etapa 06 — IN PROGRESS

Plano aprovado pelo proprietário em 07/12/2026: [plano e decisões D06](docs/ETAPA_06_PLANO.md). Branch `feat/step-06-coins-score-hud`.

Subetapa 06.0 (nenhuma ROM alterada):
- Pacote definitivo da Etapa 01 importado em [docs/original/etapa_01](docs/original/etapa_01/DECISIONS.md), com SHA-256 do ZIP conferido.
- Pendências da Etapa 05 fechadas: [regressão histórica por equivalência de hash](docs/REGRESSION_CLOSURE_STEP05.md), aprovada pelo proprietário; [prova estática de VBLANK](docs/AUDIT_VBLANK_STEP05.md): pior caso de 2673/2752 ciclos, limite atendido, margem de 2,9% (abaixo da meta de 10%).
- Hash do step05 fixado em `verify-builds.ps1`; `STELLA_PATH` no harness Python; auditoria de VBLANK executada na CI.
- 06.0 integrada pelo PR #6 em `494be781593546965a777637505890c3a2b0a994`, após teste visual e autorização do proprietário; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47870009188).
- 06.1 em revisão: alvo `step06` (build/run/debug/verify/CI/VS Code) como cópia fiel do step05, com o mesmo SHA-256.
