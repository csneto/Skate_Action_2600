# Prompt para nova conversa — Etapa 01

Vamos iniciar a Etapa 01 — Especificação funcional e arquitetura conceitual do Skate Action 2600, no projeto Atari 8 bit.

A Etapa 00 foi concluída documentalmente. Consulte os arquivos README.md, BASELINE_ORIGINAL.md, SPRITES_ORIGINAIS.md e ROADMAP.md do pacote Etapa 00, além do código original em skate_action_entrega.zip e da apresentação da pós-graduação. Baseline original v1.7, 20/05/2011; executável da entrega idêntico ao v1.7, SHA-256 fcf7fe1bb9f7ce9b944259007874d36f7a9a85ad341ffd6e75cee760abadbe3e. Não houve execução ou recompilação do original; não há ROM nem repositório novo validado.

Objetivo: adaptar o jogo autoral de 2011 para hardware Atari 2600 real, começando simples e evoluindo por etapas. Preservar o conceito do garoto skatista que precisa chegar em casa antes de anoitecer, obstáculos, moedas, saltos e progressão de dias. Não traduzir literalmente C++ nem replicar seus defeitos.

Premissas a discutir: Assembly 6502/6507, DASM, Stella, VS Code, Codex, GitHub, NTSC, ROM inicial 4 KiB e hardware sem expansão. São propostas e não compromissos finais. Não instalar ferramentas ou escrever código nesta etapa.

Organize a discussão em blocos: (1) identidade e escopo MVP; (2) controles e movimento, incluindo profundidade da rua e salto; (3) obstáculos, moedas, colisões e pontuação; (4) distância, tempo, ciclo solar, fases, vidas e prioridades de vitória/derrota; (5) representação gráfica, HUD, sprites e viabilidade no TIA; (6) requisitos não funcionais e critérios verificáveis de aceitação. Diferencie regra original, adaptação proposta e decisão aprovada. Considere limites de RAM, ROM, scanlines, ciclos e objetos TIA, sem prometer simultaneidade não validada. Apresente alternativas e trade-offs, recomende defaults e reduza confirmações intermediárias.

Ao encerrar, entregue especificação Markdown, matriz RF01–RF20 com preservar/adaptar/adiar, decisões numeradas, critérios de aceitação e roadmap revisado. Gere pacote documental e prompt completo para nova conversa da Etapa 02 — Ambiente de desenvolvimento. Não inicie a etapa 02 automaticamente. Declare explicitamente pendências e verificações que não foram feitas. Use a metodologia de etapas, rastreabilidade e encerramento formal; não alegue execução ou commits inexistentes.
