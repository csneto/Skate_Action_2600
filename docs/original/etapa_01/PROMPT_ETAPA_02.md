# Prompt — Etapa 02: configuração do ambiente de desenvolvimento

Use em uma nova conversa do projeto **Atari 8 bit**, somente depois de a Etapa 01 ser formalmente encerrada e o usuário autorizar seu início. Este texto não é autorização de execução. Baseline final: Etapas 00 e 01 COMPLETED; P01-01 resolvida; Etapa 02 PENDING, sem autorização automática.

## Contexto e gate obrigatório
Vamos planejar a Etapa 02 do Skate Action 2600. Consulte os documentos consolidados da Etapa 01, especialmente PROJECT_STATE.md, DECISIONS.md, ARCHITECTURE.md, MEMORY_BUDGET.md, TEST_STRATEGY.md, REQUIREMENTS_MATRIX.md e ROADMAP.md, e a documentação recuperada da Etapa 00. Confirme que 00 e 01 estão COMPLETED e que 02 está autorizada; caso contrário, não instalar, criar repositório ou implementar. O jogo original é Skate Action v1.7, 20/05/2011. Existem 93 decisões aprovadas, RF01–20 reconciliados com a baseline histórica, RA01–23, RNF01–20, CA-MVP-01–48, TC01–18. Não altere regras unilateralmente.

## Objetivo e limites
Preparar ambiente Windows nativo para Assembly 6502/6507, DASM, Stella, VS Code, PowerShell, Git e Codex (Copilot auxiliar). Sem Docker, WSL ou runtimes adicionais obrigatórios. ROM 4 KiB NTSC sem bank switching, RAM 128 bytes incluindo pilha. Não iniciar gameplay, sprites do jogo, kernel 2LK definitivo, placar, colisões, áudio ou lógica de progressão. Uma ROM mínima de diagnóstico é permitida após aprovação do plano; não é protótipo gráfico do jogo. D01-67 obriga sprites multicoloridos desde a Etapa 03.

## Planejamento antes de executar
1. Inspecionar o ambiente existente, PATH, Git, PowerShell, VS Code e ferramentas; listar versões reais e lacunas. Não reinstalar o que funciona. Conferir fontes oficiais, licenças e integridade das ferramentas/includes; fixar versões verificadas, sem inventar números. Não baixar de fontes não confiáveis. Explicar ações que exigem autorização/credenciais; não coletar segredos.
2. Propor estrutura mínima de repositório, scripts PowerShell, tarefas VS Code e CI. Criar repositório privado Skate_Action_2600 somente com autorização e conta confirmada. Usar main, branch feat/step-02-environment, PR, Conventional Commits, proteção de artefatos locais. Não publicar referências históricas automaticamente. Definir licença da nova implementação antes de publicação, sem presumir decisão do usuário.
3. Definir procedimentos reproduzíveis de montagem, execução no Stella e depuração. Gerar BIN/LST/SYM e relatório com SHA-256, tamanho, versão e comando; configurar build limpo, falha não zero e validação do tamanho. Scripts sem dependências desnecessárias; decidir como disponibilizar DASM em CI sem assumir pacote ou versão. Evitar caminho absoluto de máquina.
4. Projetar ROM de diagnóstico mínima: reset e inicialização determinística, vetores válidos, frame NTSC 3+37+192+30=262, 76 ciclos/linha, tela de cores simples. Sem gameplay. Garantir ROM de exatamente 4096 bytes com padding, instruções documentadas, pilha protegida. Verificar em Stella e registrar evidência; não afirmar validação física.
5. Investigar capacidade real de automação e depuração Stella, especialmente contagem de 10.000 frames e scanlines. Se não houver método automático, documentar alternativa verificável. Não declarar execução inexistente.
6. Apresentar plano, decisões específicas D02-xx, critérios C02-xx, matriz e prompt de implementação para Codex antes de realizar mudanças. Aguardar aprovação do usuário para instalação, criação de repositório e implementação. Não solicitar confirmação a cada comando rotineiro dentro do escopo aprovado.

## Critérios propostos para a Etapa 02 (sujeitos à aprovação no planejamento)
- C02-01: inventário e versões das ferramentas essenciais verificados, com fontes e instruções de instalação reproduzíveis.
- C02-02: montagem em Windows nativo por comando único, falha detectável e sem dependências obrigatórias extras.
- C02-03: ROM diagnóstico exatamente 4.096 bytes, vetores e mapeamento verificados, BIN/LST/SYM e relatório gerados.
- C02-04: ROM abre no Stella, diagnóstico visual estável, contagem de 262 linhas e 192 visíveis comprovada; 10.000 frames conforme método acordado, sem erros de temporização.
- C02-05: RAM inicializada e pilha dentro da reserva; instruções documentadas, sem expansões.
- C02-06: build reproduzível (comparar SHA-256 em builds limpos com versões fixadas), scripts e tarefas documentados.
- C02-07: repositório privado e CI de montagem e integridade aprovados, sem publicar materiais originais ou credenciais.
- C02-08: documentação, limitações, evidências, checkpoint, revisão técnica e correções bloqueantes registradas.
- C02-09: PR integrado somente após aprovação; main sincronizada e CI pós-merge aprovada; preparar prompt da Etapa 03, sem iniciá-la.

## Metodologia e entregáveis
Separar planejamento (ChatGPT), implementação (Codex), revisão auxiliar (Copilot se disponível) e aprovação (usuário). Registrar decisões, requisitos, riscos, resultados e último commit validado. Criar README, CHANGELOG, PROJECT_STATE, CURRENT_TASK, matriz da Etapa 02 e relatórios de build/teste no repositório conforme escopo. Não declarar COMPLETED antes das evidências e aprovação formal. Se bloqueado, indicar exatamente o impedimento, trabalho realizado e próximo passo. Ao encerrar, gerar prompt completo da Etapa 03 — Fundação gráfica multicolorida. Não iniciar a Etapa 03 automaticamente.
