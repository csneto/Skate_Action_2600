# Roadmap e metodologia

Cada etapa possui conversa própria no projeto Atari 8 bit. Iniciar com o prompt da etapa anterior. Planejar, registrar decisões, implementar apenas o escopo aprovado (quando aplicável), verificar critérios de aceitação, documentar riscos e produzir prompt integral para a próxima conversa. Não iniciar automaticamente a etapa seguinte. Usar Codex para implementação e GitHub para versionamento quando configurados. A partir da fundação técnica: branch/PR, testes, SHA de merge, estado limpo e documentação de rastreabilidade; não alegar verificações que não ocorreram.

| Etapa | Entrega | Estado |
|---|---|---|
| 00 | Recuperação e auditoria do original | COMPLETED |
| 01 | Especificação funcional e decisões de adaptação | PENDING |
| 02 | Ambiente, repositório, build reproduzível e testes | PENDING |
| 03 | Kernel gráfico e primeira ROM | PENDING |
| 04 | Personagem, sprites e movimentação | PENDING |
| 05 | Obstáculos, salto e colisões | PENDING |
| 06 | Moedas, pontuação e vidas | PENDING |
| 07 | Cenário, scroll e ciclo solar | PENDING |
| 08 | Casa, fases e progressão | PENDING |
| 09 | Introdução e áudio | PENDING |
| 10 | Otimização e validação final | PENDING |

Premissas propostas, não aprovadas individualmente: Atari 2600 original, Assembly 6502/6507, DASM, Stella, VS Code, Codex, NTSC, ROM inicial 4 KiB sem bank switching, 128 bytes RAM. Confirmar na Etapa 01 e verificar ferramentas atuais na Etapa 02. A ordem pode ser ajustada após estudo do kernel; arquitetura gráfica deve considerar desde cedo HUD, múltiplos objetos e movimento vertical.

Critérios da Etapa 00: inventário, integridade dos ZIPs, baseline identificada, regras rastreadas, sprites catalogados, documento e apresentação analisados, defeitos e limites registrados, roadmap e prompt de transição. Todos atendidos para encerramento documental. Teste interativo do original permanece opcional e não bloqueante.
