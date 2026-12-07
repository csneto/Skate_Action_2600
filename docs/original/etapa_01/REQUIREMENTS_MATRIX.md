# Matriz de requisitos e rastreabilidade

## 1. Histórico (RF01–RF20)
Transcrição das regras e fontes de `reference_etapa_00/BASELINE_ORIGINAL.md`; correspondência editorial com decisões aprovadas, não equivalência de comportamento. Todos os RF reconciliados documentalmente; implementação e testes pendentes. Prefixos D01- e CA-MVP- implícitos nas colunas.

| ID | Regra original | Fonte histórica | RA | D01- | CA-MVP- | Disposição na adaptação |
|---|---|---|---|---|---|---|
| RF01 | Objetivo: chegar em casa antes de anoitecer | DOC; skate_action.cpp 173–196 | RA01, RA13, RA16 | 01–02,43,47,55–58 | 21,25 | Preservado: objetivo; chegada redefinida. |
| RF02 | Setas: direita +1 X, esquerda -2 X, cima -1 Y, baixo +1 Y; limites X 5–40, Y 15–20 fora do salto | skate_action.cpp 140–144, 219–255 | RA02 | 04,09–12 | 02–04 | Adaptado: quatro direções e diagonais, limites e velocidades próprios; sem assimetria original obrigatória. |
| RF03 | Obstáculos deslocam 1 coluna por iteração; segundo condicionado à separação >40 ou negativa | skate_action.cpp 122–129; Obstaculos.cpp 72–93 | RA05, RA11 | 19–21,31,39 | 07–08,17,45 | Adaptado: um obstáculo e geração por distância; scroll variável. |
| RF04 | Espaço inicia salto se não estiver pulando; passos 1–3 sobem Y e avançam X, 4–7 suspensão, 8–10 descem Y e avançam X; intervalo 50 ticks de clock | skate_action.cpp 246–249, 377–405 | RA03 | 13–16 | 05–06 | Adaptado: dez passos, Z independente, FIRE, controle aéreo; 0,5 s nominal ajustável. |
| RF05 | Buraco 10 pontos por sobreposição durante salto; sem salto, colisão | Obstaculos.cpp 13–29, 108–132 | RA06, RA09 | 22–24,33 | 09–12,15 | Adaptado: 10 pontos por travessia completa válida; altura mínima própria. |
| RF06 | Cavaletes 20 pontos, mesma regra | Obstaculos.cpp 31–48, 108–132 | RA06, RA09 | 22–24,33 | 09–12,15 | Adaptado: 20 pontos originais passam a 10; maior altura exigida. |
| RF07 | Moeda verde 40 pontos | Obstaculos.cpp 50–67 | RA07, RA19 | 25–27,68–69 | 14,34 | Valor preservado; tamanho substitui cor verde obrigatória. |
| RF08 | Moeda amarela 100 pontos; chance nominal 1/10 por montagem | Obstaculos.cpp 54–56 | RA07, RA19 | 25–27,68–69 | 14,34 | Valor preservado; chance condicional nominal de 10% passa a 20%; tamanho substitui cor amarela. |
| RF09 | 3 vidas, queda reduz uma e reinicia posição; recria objetos sem reiniciar tempo/distância | skate_action.cpp 49–101, 482–523 | RA08, RA10 | 28–30,35–37 | 12–13,16,22 | Adaptado: 3 vidas, preservar progresso; recuperação e invulnerabilidade; sem reinício obrigatório da posição/objetos. |
| RF10 | Distância 1000, decremento 0,6 por iteração | skate_action.cpp 43,60,106 | RA11 | 38–39 | 01,17 | Distância preservada; decremento por velocidade e frames. |
| RF11 | Dia inicial 60 s, clock()/1000 no ambiente original | skate_action.cpp 42,108 | RA11 | 40–41,61 | 01,17 | 60 s preservados; relógio por frames NTSC. |
| RF12 | Novo dia reduz tempo em 5 s, reinicia distância e relógio; mantém pontuação e vidas | skate_action.cpp 182–196 | RA10, RA11, RA12, RA13 | 36,41–45 | 22–24 | Preservado com piso 40 s, dificuldade estabilizada e FIRE entre dias. |
| RF13 | Céu ciano claro até 50%, ciano até 75%, azul até limite, preto após limite | skate_action.cpp 110–115 | RA15 | 51–52 | 18 | Adaptado: quatro fases diurnas proporcionais; preto original ocorria após limite. |
| RF14 | Sol desce conforme (12.0/dia)*tfase | skate_action.cpp 423–428 | RA15 | 53 | 18 | Adaptado: trajetória tabelada por tempo restante. |
| RF15 | Distância zero ativa casa; vitória quando casa.xobs <=40 | skate_action.cpp 119,182 | RA16, RA13 | 47,55–58 | 19–21,46 | Adaptado: casa surge a 100 u e chegada em zero; sem condição casa.xobs. |
| RF16 | Anoitecer ou vidas zero encerra; volta à introdução; Esc sai | skate_action.cpp 173–209,225 | RA04, RA12, RA13 | 18,43,45,47 | 25–26,42,46 | Adaptado: Game Over, FIRE/RESET; Esc não se aplica ao console. |
| RF17 | Score, Dist, Lifes e pontos flutuantes | skate_action.cpp 457–472,525–533 | RA09, RA14, RA20 | 34,48,71 | 35 | HUD preservado e ampliado com dia/tempo; pontos flutuantes não exigidos no MVP, avaliar pós-MVP. |
| RF18 | Introdução animada, créditos, Enter inicia, Esc sai | skate_action.cpp 257–375; sticker_man.h | RA01, RA13 | 06,18,45 | 26,47 | Parcial: título/início simplificado e FIRE; introdução animada e créditos elaborados postergados; Esc não se aplica. |
| RF19 | Sleep(30+speed-xpos*0.55); + reduz speed em 2, - aumenta em 2 | skate_action.cpp 171,240–244 | RA02, RA11 | 11–12,39 | 04,17 | Adaptado: três níveis por X; sem teclas +/-; não inferir velocidade original absoluta. |
| RF20 | Queda animada, cerca de 18 pausas de 100 ms | skate_action.cpp 482–523 | RA08, RA19 | 17,28–30,67 | 12–13,33 | Adaptado: pose de queda, 15 frames e 90 frames de invulnerabilidade; animação original separada. |

## 2. Requisitos da adaptação
IDs RA01–RA23 são novos agrupamentos editoriais para rastrear as decisões aprovadas, não equivalentes aos RF históricos. Todos aguardam implementação/validação. Os intervalos de D01 e CA-MVP são inclusivos.

| ID | Requisito | Decisões D01- | Critérios CA-MVP- | Etapas |
|---|---|---|---|---|
| RA01 | Identidade, hardware e escopo | 01–08 | 01,27–32,47–48 | 02–13 |
| RA02 | Controles, X/Y/Z e movimento | 09–12 | 02–04 | 03,05 |
| RA03 | Salto e poses | 13–17 | 05–06,09–10,33 | 03,05 |
| RA04 | RESET e SELECT | 18 | 26,42 | 03,10 |
| RA05 | Geração e objetos simultâneos | 19–21,31 | 07–08,45 | 04,06 |
| RA06 | Hitboxes e obstáculos | 22–24 | 09–12 | 06 |
| RA07 | Moedas, coleta e prioridade | 25–27,32 | 14,46 | 07 |
| RA08 | Recuperação e vidas por colisão | 28–30 | 12–13,25 | 06 |
| RA09 | Pontuação e BCD | 33–34 | 14–15,35,44 | 07 |
| RA10 | Vidas, marcos e persistência | 35–37 | 01,16,22,25 | 07 |
| RA11 | Distância, velocidades e tempo | 38–41 | 01,04,17 | 05,08 |
| RA12 | Dificuldade e fim da partida | 42–44 | 23–25,44–45 | 08,12 |
| RA13 | Resultado, High Score excluído, prioridades | 45–47 | 21–22,26,46 | 08,10 |
| RA14 | Layout e duas faixas animadas | 48–50 | 35–36 | 04,09 |
| RA15 | Sol, céu e nuvens | 51–54 | 18 | 09 |
| RA16 | Casa e zona final | 55–58 | 19–21 | 10 |
| RA17 | Áudio e alerta | 59–60,72 | 37–38 | 11 |
| RA18 | Kernel e alocação TIA | 61–65 | 08,31–32,34 | 03–04 |
| RA19 | Sprites e moedas visuais | 66–70 | 33–34 | 03–04 |
| RA20 | Indicadores e fontes | 71 | 35 | 04,07–08 |
| RA21 | Assembly, pilha, limites e riscos | 73–77 | 27–32,40,43 | 02–12 |
| RA22 | Ambiente e qualidade | 78–85 | 27–48 | 02–13 |
| RA23 | Roadmap, Git, preservação e governança | 86–93 | 40,47–48 | 02–14 |

## 3. RNF → aceitação

| ID | Critérios CA-MVP- | Evidência complementar |
|---|---|---|
| RNF01 | 29,48 | Teste/análise conforme TEST_STRATEGY |
| RNF02 | 27–28 | Teste/análise conforme TEST_STRATEGY |
| RNF03 | 30,43 | Teste/análise conforme TEST_STRATEGY |
| RNF04 | 31 | Teste/análise conforme TEST_STRATEGY |
| RNF05 | 32 | Teste/análise conforme TEST_STRATEGY |
| RNF06 | 02,04–06,17 | Teste/análise conforme TEST_STRATEGY |
| RNF07 | 29 | Revisão de fonte e listagem |
| RNF08 | 33 | Teste/análise conforme TEST_STRATEGY |
| RNF09 | 34 | Teste/análise conforme TEST_STRATEGY |
| RNF10 | 35 | Teste/análise conforme TEST_STRATEGY |
| RNF11 | 37–38 | Teste/análise conforme TEST_STRATEGY |
| RNF12 | 18,34–35,47 | Teste/análise conforme TEST_STRATEGY |
| RNF13 | 40 | Revisão de fonte e listagem |
| RNF14 | 27,40 | Teste/análise conforme TEST_STRATEGY |
| RNF15 | 29,40 | Revisão de fonte e listagem |
| RNF16 | 39,42 | Teste/análise conforme TEST_STRATEGY |
| RNF17 | 30,43–44 | Teste/análise conforme TEST_STRATEGY |
| RNF18 | 04,17,23,45 | Revisão de fonte e listagem |
| RNF19 | 40,47 | Relatório e rastreabilidade por etapa |
| RNF20 | 40,47–48 | Relatório e rastreabilidade por etapa |

## 4. Casos críticos → critérios

| TC | CA-MVP- |
|---|---|
| TC01 | 05 |
| TC02 | 05–06 |
| TC03 | 12 |
| TC04 | 13 |
| TC05 | 14 |
| TC06 | 14 |
| TC07 | 21,46 |
| TC08 | 25,46 |
| TC09 | 16 |
| TC10 | 16 |
| TC11 | 44 |
| TC12 | 26,42 |
| TC13 | 05,26 |
| TC14 | 19–20 |
| TC15 | 24,44 |
| TC16 | 08,31–34 |
| TC17 | 39 |
| TC18 | 37–38,46 |

A matriz deve ser completada com evidências, arquivos e commits nas etapas de implementação; não há evidências de execução nesta etapa.
