# Game design — Skate Action 2600
## Identidade e proveniência
Adaptação do Skate Action v1.7 de 20/05/2011. A baseline histórica recuperada em `reference_etapa_00/BASELINE_ORIGINAL.md` descreve C++, ASCII 80×25, oito versões executáveis (0.1, 1.0, 1.1, 1.2, 1.3, 1.5, 1.6, 1.7) e RF01–RF20. As decisões D01 são normativas para a adaptação; a matriz distingue regras preservadas, adaptadas e postergadas. Nenhuma nova execução ou recompilação do original foi feita.
## Loop e controles
Visão lateral com profundidade simulada. Joystick quatro direções e diagonais, deslocamento direto sem inércia, FIRE por borda de pressionamento, RESET reinicia, SELECT reservado. X/Y discretizados mas sem faixas lógicas; Z virtual e posição gráfica dos pés Y-Z. Controle aéreo X/Y; sem salto duplo ou repetição automática. Quatro poses: normal, impulso, salto, queda; seis após MVP. Sprites multicoloridos desde primeiro protótipo gráfico. Limitar X para reação a objetos da direita; limites de Y consideram sprite e salto.
## Objetos, física e eventos
Um obstáculo e uma moeda simultâneos; entram pela direita, deslocam-se à esquerda. LFSR não nulo, seed fixa em testes; geração por distância, espaçamento mínimo, rota de desvio e reserva de reação. Moedas comuns 40 (80%) e especiais 100 (20%) no solo, distinguir tamanho, sem duplicação. Colisão por software X/Y/Z, hitbox na região do skate, TIA auxiliar. Cavalete exige Z maior que buraco. Tabela inicial ilustrativa de salto [0,3,6,8,10,10,8,6,3,0], 3 frames por passo, 30 frames. Limiares ilustrativos buraco 3, cavalete 8; validar unidades e travessia inteira em todas velocidades. Queda de 15 frames, depois invulnerabilidade 90 frames, piscar; proposta de bloquear controle durante queda e restaurar após, desativar obstáculo atingido, preservar pontos e distância acumulada; cronômetro continua. Confirmar deslocamento durante queda no planejamento funcional detalhado. Dano tem prioridade sobre coleta no frame. Invulnerabilidade não impede coleta. Saltos premiados apenas por travessia válida completa, sem dano, desvio ou uso de invulnerabilidade; uma vez por obstáculo.
## Pontuação e progressão
BCD seis dígitos saturados em 999.999. Moedas +40/+100, salto válido +10, conclusão +200 e +10 por segundo inteiro restante (especificação discutida). Vida extra a cada 2.000 pontos, máximo cinco; consumir marco mesmo se no máximo. Três vidas iniciais; manter entre dias. Colisão fatal termina antes de conceder bônus. High Score excluído. Distância restante inicial 1.000 em cada dia. Velocidade conforme X (15,20,30 u/s nominais), sem relação direta entre posição X e distância. Tempo inicial max(40,60-5*(dia-1)) s. Jogo infinito, parâmetros estabilizados a partir do dia 10; contador de dia saturado em 99 conforme discussão. Ao chegar, creditar bônus uma vez; aguardar novo FIRE, reiniciar posição, distância, tempo, objetos e recuperação; preservar score, vidas e sequência LFSR. Ordem final RESET > colisão fatal > chegada > tempo zero. Chegar junto com tempo zero é sucesso se restam vidas. Game Over se tempo zero sem chegada ou sem vidas. FIRE reinicia após Game Over, proposta discutida.
## Balanceamento inicial (não medido)
| Dia | Tempo s | Densidade relativa | Cavaletes |
|---|---:|---:|---:|
| 1 | 60 | 100% | 25% |
| 2 | 55 | 110% | 30% |
| 3 | 50 | 120% | 35% |
| 4 | 45 | 130% | 40% |
| 5 | 40 | 140% | 45% |
| 6 | 40 | 150% | 50% |
| 7 | 40 | 160% | 55% |
| 8 | 40 | 170% | 60% |
| 9 | 40 | 180% | 65% |
| 10 | 40 | 190% | 70% |

Dia 10+ mantém os valores do dia 10. Frequências são alvos, não obrigação de criar objetos sem espaço. Garantias de jogabilidade prevalecem. Velocidade máxima permite percurso teórico de 33,3 s; validar margem real nos dias finais. Escala pixels/unidade e limites X/Y são parâmetros a definir.
## Apresentação
Placar superior (score, dia, vidas), céu, horizonte, rua, indicadores inferiores (distância, tempo). Duas linhas tracejadas decorativas animadas; não delimitam movimento. Sol com tabela de posições (16 posições como proposta), nuvens e horizonte estáticos. Estados solares por percentual restante: >75% dia; >50% tarde; >25% entardecer; >0% crepúsculo. Zero encerra se não houver chegada prioritária. Nas últimas 100 unidades, casa aparece e se aproxima; interromper novas gerações, manter existentes e colisões. Distância zero conclui automaticamente, sem entrada manual. Tela de resultado e novo FIRE; texto pode ser substituído por símbolos legíveis.
## Áudio
Dois canais, eventos não bloqueantes: salto, moedas (diferenciados), colisão, vida extra, alerta a cada segundo nos últimos cinco, chegada, Game Over. Colisão prioritária sobre alerta. Sem música de fundo nem som contínuo de rodas no MVP.
## Fora do MVP
High Score, seis poses completas, nuvens animadas, parallax completo, música, objetos adicionais, moedas aéreas, hardware expandido, fontes completas. Não ampliar escopo automaticamente.

## Reconciliação histórica
O original atribuía 10 pontos ao buraco e 20 ao cavalete; D01-33 estabelece 10 para ambos. Moedas especiais tinham chance nominal de 1/10 por montagem; D01-26 estabelece 20% condicionais. O céu original era ciano claro, ciano, azul e preto após o limite; D01-51 aprova quatro fases diurnas. As poses originais 0–1 são movimento, 2 subida, 3 descida, 4 suspensão, 5 introdução. A queda histórica tem animação separada. As quatro poses do MVP são novas adaptações; catálogo ASCII é referência, não bitmap pronto. Pontos flutuantes e introdução animada elaborada não são obrigatórios no MVP; avaliar pós-MVP sem alterar decisões. A tela inicial simplificada permanece prevista. Pedestres, pássaros, montanhas e buffer eram pendências autorais, não requisitos do MVP.
