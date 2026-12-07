# Revisão consolidada: riscos e inconsistências
| ID | Achado | Tratamento | Estado |
|---|---|---|---|
| P01-01 | Documentação histórica recuperada em docs.zip | RF01–RF20, catálogo de sprites e roadmap reconciliados; ZIP íntegro | RESOLVIDO |
| P01-02 | Viabilidade completa em 4 KiB não demonstrada | Medir ROM/RAM/ciclos nas etapas 03–12, otimizar antes de alterar escopo | Risco futuro |
| P01-03 | Automação do Stella para 10.000 frames não verificada | Investigar na etapa 02, evidência manual ou instrumentada quando necessário | Risco futuro |
| P01-04 | Orçamento de ROM anterior a D01-67 | Prever 12–48 bytes de cores se ainda não incluídos; medir código adicional e pior caso | Risco futuro |
| R01-05 | 2LK não permite ultrapassar 76 ciclos por linha; transições entre regiões também consomem linhas | Incluir reposicionamento e writes de cor no orçamento, provar nas etapas 03–04 | Aberto |
| R01-06 | Ball e PF compartilham cor, ocultação por prioridade não equivale a flicker | Testar contraste, prioridade e sobreposição P0/P1/Ball | Aberto |
| R01-07 | 15 dígitos de HUD não cabem necessariamente em um kernel de seis dígitos | Dividir em sublinhas e validar layout real na etapa 04 | Aberto |
| R01-08 | Saltos de duração fixa, largura de obstáculos e velocidade podem criar travessias impossíveis | Definir unidades Z, escala pixels/unidade, largura e velocidade; testar todos os tipos nas três velocidades; garantir desvio | Aberto |
| R01-09 | Velocidade lenta exige 66,7 s; máxima exige 33,3 s; margem final de 6,7 s é só teórica | Validar estratégia realizável, inclusive queda e mudança de X, densidade limitada por reação | Aberto |
| R01-10 | Contadores por intervalo variável podem perder progresso ao alternar velocidade | Usar acumulador de progresso conservando resto ao mudar de velocidade (proposta técnica: adicionar 3/4/6 a cada frame, limiar 12 para 1 unidade) | Proposta para etapa 05/08 |
| R01-11 | Prioridade colisão fatal deve anteceder eventual vida extra obtida no mesmo frame | Resolver fatalidade antes de recompensas, sem alterar D01-32 e D01-47 | Clarificação |
| R01-12 | Placar BCD pode transbordar; próximo marco de vida extra após 998.000 excede limite | Saturar score e desabilitar marcos após último válido, nunca repetir bônus | Proposta técnica |
| R01-13 | 10.000 frames de vídeo não equivalem a sessão de 30 min | Aplicar testes distintos; CA-MVP-48 é gate físico Etapa 13, não gate emulado Etapa 12 | Clarificação |
| R01-14 | Dois traços decorativos não podem virar faixas lógicas | Preservar Y contínuo em 2LK, discretizado por unidades gráficas | Resolvido na especificação |
| R01-15 | Ausência de High Score e exigência multicolor podem conflitar com propostas anteriores | D01-46 e D01-67 prevalecem; ROM de diagnóstico não é protótipo gráfico | Resolvido na especificação |
| R01-16 | Política de avanço e autorização de alterações | Não iniciar próxima etapa sem aprovação; registrar mudanças propostas antes de implementar | Resolvido na especificação |
| R01-17 | Definição exata da tolerância de sobreposição, duração da recuperação e avanço durante queda | Durações e cronômetro aprovados; definir escala, trajetória e efeito da queda no progresso na etapa funcional, sem contrariar D01-28–30 | Aberto |
| R01-18 | Fontes, versão de ferramentas e licenças dos includes ainda não verificadas | Conferir fontes oficiais e versões no planejamento da etapa 02; materiais históricos não publicar automaticamente | Aberto |

Os achados não são defeitos observados em ROM: nenhuma ROM foi produzida. As propostas técnicas adicionais desta revisão não constituem decisões aprovadas. Nenhum risco futuro autoriza reduzir o MVP ou ampliar hardware unilateralmente.

## Riscos históricos não reproduzidos
A baseline registra alocação insuficiente de ponteiros, variáveis não inicializadas, ausência de limites de dia/velocidade, temporização bloqueante e duplicação de pontuação. RNF16–17 e CA-MVP-39,42–46 tratam esses riscos. Não portar APIs Win32, malloc ou defeitos do C++. A execução/recompilação histórica e verificação dos hashes dos binários não foram repetidas.
