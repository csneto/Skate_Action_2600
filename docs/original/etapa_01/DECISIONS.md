# Decisões aprovadas — Etapa 01

Todas as 93 decisões foram aprovadas pelo usuário nesta conversa. Aprovação do conteúdo não equivale à conclusão documental nem à comprovação técnica.

## Identidade

| ID | Decisão | Estado |
|---|---|---|
| D01-01 | Nome Skate Action 2600 | APROVADA |
| D01-02 | Adaptação fiel das mecânicas essenciais | APROVADA |
| D01-03 | Visão lateral com profundidade simulada | APROVADA |
| D01-04 | Movimentação vertical contínua | APROVADA |
| D01-05 | Assembly nativo e desenvolvimento incremental | APROVADA |
| D01-06 | MVP funcional conforme especificação aprovada | APROVADA |
| D01-07 | NTSC, ROM 4 KiB, 128 bytes RAM, sem expansões | APROVADA |
| D01-08 | Assembly 6502/6507, DASM, Stella, VS Code, Codex e GitHub | APROVADA |

## Controles

| ID | Decisão | Estado |
|---|---|---|
| D01-09 | Quatro direções, diagonais e FIRE para saltar | APROVADA |
| D01-10 | X e Y contínuos, Z virtual para salto | APROVADA |
| D01-11 | Três níveis de velocidade determinados pela posição X | APROVADA |
| D01-12 | Deslocamento direto sem inércia | APROVADA |
| D01-13 | Tabela de dez passos de altura | APROVADA |
| D01-14 | Salto inicial de 0,5 s, ajustável em testes | APROVADA |
| D01-15 | Controle completo em X e Y durante salto | APROVADA |
| D01-16 | Um salto por pressionamento, sem repetição automática nem salto duplo | APROVADA |
| D01-17 | Quatro poses, evoluindo para seis após MVP | APROVADA |
| D01-18 | RESET reinicia; SELECT reservado | APROVADA |

## Objetos

| ID | Decisão | Estado |
|---|---|---|
| D01-19 | Geração pseudoaleatória controlada por LFSR | APROVADA |
| D01-20 | Um obstáculo e uma moeda simultâneos | APROVADA |
| D01-21 | Geração por distância percorrida | APROVADA |
| D01-22 | Colisões por software X/Y/Z; TIA auxiliar | APROVADA |
| D01-23 | Hitbox reduzida na região do skate | APROVADA |
| D01-24 | Cavalete exige maior altura de salto que buraco | APROVADA |
| D01-25 | Moedas de 40 e 100 pontos | APROVADA |
| D01-26 | 80% moedas comuns e 20% especiais inicialmente | APROVADA |
| D01-27 | Todas as moedas no solo no MVP | APROVADA |
| D01-28 | Perder uma vida e continuar percurso | APROVADA |
| D01-29 | Queda de 0,25 s e invulnerabilidade posterior de 1,5 s | APROVADA |
| D01-30 | Cronômetro continua durante recuperação | APROVADA |
| D01-31 | Geração controlada, espaçamento mínimo e reserva de reação à direita | APROVADA |
| D01-32 | Dano tem prioridade sobre coleta de moedas | APROVADA |

## Progressão

| ID | Decisão | Estado |
|---|---|---|
| D01-33 | Pontuação arcade: moedas 40/100, saltos 10, conclusão 200 e bônus de tempo | APROVADA |
| D01-34 | BCD de seis dígitos, saturado em 999.999 | APROVADA |
| D01-35 | Três vidas iniciais | APROVADA |
| D01-36 | Preservar vidas restantes entre dias | APROVADA |
| D01-37 | Uma vida a cada 2.000 pontos, máximo cinco vidas | APROVADA |
| D01-38 | 1.000 unidades constantes por dia | APROVADA |
| D01-39 | 15, 20 e 30 unidades/s, ajustáveis em testes | APROVADA |
| D01-40 | 60 segundos no primeiro dia | APROVADA |
| D01-41 | Redução de cinco segundos por dia, mínimo 40 segundos | APROVADA |
| D01-42 | Redução de tempo, aumento de densidade e proporção de cavaletes | APROVADA |
| D01-43 | Game Over imediato ao anoitecer | APROVADA |
| D01-44 | Jogo infinito, dificuldade estabilizada após dia 10 | APROVADA |
| D01-45 | Resultado do dia e aguardar FIRE | APROVADA |
| D01-46 | Sem High Score no MVP | APROVADA |
| D01-47 | Prioridade RESET, colisão fatal, chegada à casa, tempo esgotado | APROVADA |

## Cenário

| ID | Decisão | Estado |
|---|---|---|
| D01-48 | Placar, céu, horizonte, rua e indicadores inferiores | APROVADA |
| D01-49 | Rua com duas faixas decorativas | APROVADA |
| D01-50 | Deslocamento da sinalização conforme velocidade do skatista | APROVADA |
| D01-51 | Quatro estados solares: dia, tarde, entardecer, crepúsculo | APROVADA |
| D01-52 | Transições proporcionais ao tempo restante de cada dia | APROVADA |
| D01-53 | Trajetória solar simulada por tabela de posições | APROVADA |
| D01-54 | Nuvens e horizonte estáticos e simplificados; animação posterior | APROVADA |
| D01-55 | Casa no cenário seguida da tela de conclusão | APROVADA |
| D01-56 | Aproximação a partir de 100 unidades restantes | APROVADA |
| D01-57 | Interromper novas gerações e manter objetos existentes | APROVADA |
| D01-58 | Chegada automática com distância zero | APROVADA |
| D01-59 | Alerta sonoro uma vez por segundo nos últimos cinco segundos | APROVADA |
| D01-60 | Efeitos por eventos, sem música de fundo | APROVADA |

## Arquitetura

| ID | Decisão | Estado |
|---|---|---|
| D01-61 | NTSC: 262 linhas, 192 visíveis, aproximadamente 60 Hz | APROVADA |
| D01-62 | Kernel de duas scanlines (2LK) na região jogável | APROVADA |
| D01-63 | Kernels especializados por região da tela | APROVADA |
| D01-64 | P0 skatista, P1 obstáculo, Ball moeda, Playfield cenário | APROVADA |
| D01-65 | Reutilização vertical de objetos com temporização validada | APROVADA |
| D01-66 | Bitmap inicial 8 × 12 bits, ajustável em testes | APROVADA |
| D01-67 | Sprites multicoloridos desde o primeiro protótipo gráfico | APROVADA |
| D01-68 | Moedas diferenciadas pelo tamanho, valores 40/100 | APROVADA |
| D01-69 | Aceitar inicialmente cor compartilhada de Playfield e Ball | APROVADA |
| D01-70 | Sem flicker intencional no gameplay exceto invulnerabilidade | APROVADA |
| D01-71 | Fonte numérica dedicada, símbolos simples e kernel especializado | APROVADA |
| D01-72 | Dois canais, efeitos tabelados e não bloqueantes | APROVADA |
| D01-73 | Assembly modular montado em uma única ROM pelo DASM | APROVADA |
| D01-74 | Reserva inicial de 16 bytes de pilha, medir consumo efetivo | APROVADA |
| D01-75 | Orçamentos preliminares, medição a cada etapa e otimização antes de expansão | APROVADA |
| D01-76 | Validar antecipadamente riscos do kernel e indicadores | APROVADA |
| D01-77 | Instruções documentadas do 6502/6507 inicialmente | APROVADA |

## Qualidade e processo

| ID | Decisão | Estado |
|---|---|---|
| D01-78 | Windows nativo, VS Code, DASM, Stella e PowerShell | APROVADA |
| D01-79 | Somente ferramentas essenciais, sem Docker ou runtimes adicionais obrigatórios | APROVADA |
| D01-80 | Aprovar RNF01–RNF20 | APROVADA |
| D01-81 | Reserva aproximada de 10% de ROM e processamento, 16 bytes de pilha e margem de RAM | APROVADA |
| D01-82 | Validação automatizada, Stella Debugger, testes manuais e hardware físico | APROVADA |
| D01-83 | 10.000 frames consecutivos por cenário sem erros de temporização | APROVADA |
| D01-84 | 30 minutos de execução com testes de reinício e transição | APROVADA |
| D01-85 | Aprovar CA-MVP-01–48 e TC01–18 | APROVADA |
| D01-86 | Aprovar roadmap 00–14 | APROVADA |
| D01-87 | Repositório Skate_Action_2600 privado inicialmente | APROVADA |
| D01-88 | Branches por etapa, PRs, Conventional Commits e CI | APROVADA |
| D01-89 | Preservar materiais originais separadamente, sem publicação automática | APROVADA |
| D01-90 | ChatGPT arquitetura, Codex implementação, Copilot auxiliar | APROVADA |
| D01-91 | MVP funcional no Stella; hardware obrigatório para comprovar compatibilidade física | APROVADA |
| D01-92 | Markdown individuais, ZIP consolidado e prompt da Etapa 02 | APROVADA |
| D01-93 | Aprovação formal, checkpoints, nova conversa por etapa, sem início automático | APROVADA |

## Alterações explícitas
D01-04 substitui três faixas lógicas por movimento Y contínuo; D01-46 exclui High Score; D01-49 exige duas faixas decorativas; D01-67 exige multicolor desde o primeiro protótipo gráfico.
