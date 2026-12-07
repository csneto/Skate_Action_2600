# Estratégia de testes

Quatro níveis: montagem e scripts; Stella Debugger; jogabilidade manual no Stella; Atari físico. Usar seed fixa de LFSR para reprodução e registrar versão das ferramentas, hash da ROM, cenário, duração e resultado.

| ID | Cenário | Esperado |
|---|---|---|
| TC01 | FIRE mantido | Apenas um salto |
| TC02 | FIRE durante salto | Nenhum salto duplo |
| TC03 | Contato durante vários frames | Uma vida perdida |
| TC04 | Contato durante invulnerabilidade | Nenhuma vida perdida |
| TC05 | Sobreposição prolongada com moeda | Pontos uma única vez |
| TC06 | Salto sobre moeda no solo | Sem coleta se não houver sobreposição Z |
| TC07 | Distância e tempo zero juntos | Dia concluído se restam vidas |
| TC08 | Distância zero e colisão fatal | Game Over |
| TC09 | Cruzar marco 2.000 | Uma vida extra até limite |
| TC10 | Cruzar marco com cinco vidas | Sem vida extra pendente |
| TC11 | Score próximo de 999.999 | Saturação sem retorno a zero |
| TC12 | RESET durante salto ou recuperação | Estado inicial restaurado |
| TC13 | FIRE mantido ao iniciar dia | Sem salto involuntário |
| TC14 | Zona final com objetos ativos | Objetos preservados |
| TC15 | Dia 99 | Contador não retorna a zero |
| TC16 | Sobreposição máxima P0/P1/Ball | Imagem estável e objetos visíveis conforme prioridade gráfica |
| TC17 | RAM aleatória | Inicialização correta |
| TC18 | Alerta e colisão simultâneos | Prioridade sonora da colisão |

## Evidência e regressão
- DASM: BIN, LST, SYM; relatório de montagem, tamanho, mapa de RAM, vetores e SHA-256.
- Temporização: 10.000 frames consecutivos por cenário sem erros, 262 linhas e 192 visíveis. Verificar pior caminho, cruzamento de páginas e branches, cada fase separadamente. Não confundir contagem nominal com medição.
- Cenários gráficos: extremos X/Y/Z, ambas moedas, ambos obstáculos, mesma scanline, troca de regiões, cada estado solar, casa, HUD, reset e transições. Ocultação física por prioridade do TIA deve ser distinguida de flicker.
- MVP: sessão de 30 minutos, incluindo reinícios e transições; usar cenários instrumentados para estados raros, registrar limitações. Testar todos os critérios aplicáveis a cada etapa.
- Automatização Stella ainda não verificada; não assumir modo headless ou API. Caso indisponível, documentar método alternativo e evidências; não marcar teste como aprovado sem execução.
- Teste físico na Etapa 13; registrar console, padrão, cartucho e resultados. Nenhuma validação executada nesta etapa de planejamento.
