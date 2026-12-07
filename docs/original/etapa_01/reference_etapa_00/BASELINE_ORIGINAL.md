# Baseline histórica — Skate Action v1.7

## Fontes e integridade
Os dois ZIPs foram testados com unzip -t, sem erros. O executável da entrega e Skate_Action_v1.7.exe têm SHA-256 idêntico: `fcf7fe1bb9f7ce9b944259007874d36f7a9a85ad341ffd6e75cee760abadbe3e`. PE32 i386, console Windows, imports KERNEL32.dll e MSVCR100.dll. Isso não prova que o fonte reproduz byte a byte o binário: não houve recompilação. O ZIP de desenvolvimento tem versões 0.1, 1.0, 1.1, 1.2, 1.3, 1.5, 1.6, 1.7. A versão 1.4 não está presente. O DOC foi extraído por antiword; a apresentação tem seis slides.

## Intenção autoral
Garoto skatista deve chegar em casa antes de anoitecer para não ficar de castigo. Saltar obstáculos dá pontos, moedas amarelas valem mais e cada dia anoitece mais cedo. Tela original 80×25 caracteres; cerca de 70 horas de desenvolvimento. Fonte: DOC da entrega (A atividade, O jogo, O Desenvolvimento) e slides 2–5. Slide 6 mostra chegada à casa, distância zero, pontuação 450 e três vidas. Pendências autorais: mais obstáculos, pedestres, pássaros soltando bombas, montanhas aleatórias e renderização com buffer. Não são requisitos obrigatórios do MVP.

## Rastreabilidade funcional
| ID | Regra observada | Fonte |
|---|---|---|
| RF01 | Objetivo: chegar em casa antes de anoitecer | DOC; skate_action.cpp 173–196 |
| RF02 | Setas: direita +1 X, esquerda -2 X, cima -1 Y, baixo +1 Y; limites X 5–40, Y 15–20 fora do salto | skate_action.cpp 140–144, 219–255 |
| RF03 | Obstáculos deslocam 1 coluna por iteração; segundo condicionado à separação >40 ou negativa | skate_action.cpp 122–129; Obstaculos.cpp 72–93 |
| RF04 | Espaço inicia salto se não estiver pulando; passos 1–3 sobem Y e avançam X, 4–7 suspensão, 8–10 descem Y e avançam X; intervalo 50 ticks de clock | skate_action.cpp 246–249, 377–405 |
| RF05 | Buraco 10 pontos por sobreposição durante salto; sem salto, colisão | Obstaculos.cpp 13–29, 108–132 |
| RF06 | Cavaletes 20 pontos, mesma regra | Obstaculos.cpp 31–48, 108–132 |
| RF07 | Moeda verde 40 pontos | Obstaculos.cpp 50–67 |
| RF08 | Moeda amarela 100 pontos; chance nominal 1/10 por montagem | Obstaculos.cpp 54–56 |
| RF09 | 3 vidas, queda reduz uma e reinicia posição; recria objetos sem reiniciar tempo/distância | skate_action.cpp 49–101, 482–523 |
| RF10 | Distância 1000, decremento 0,6 por iteração | skate_action.cpp 43,60,106 |
| RF11 | Dia inicial 60 s, clock()/1000 no ambiente original | skate_action.cpp 42,108 |
| RF12 | Novo dia reduz tempo em 5 s, reinicia distância e relógio; mantém pontuação e vidas | skate_action.cpp 182–196 |
| RF13 | Céu ciano claro até 50%, ciano até 75%, azul até limite, preto após limite | skate_action.cpp 110–115 |
| RF14 | Sol desce conforme (12.0/dia)*tfase | skate_action.cpp 423–428 |
| RF15 | Distância zero ativa casa; vitória quando casa.xobs <=40 | skate_action.cpp 119,182 |
| RF16 | Anoitecer ou vidas zero encerra; volta à introdução; Esc sai | skate_action.cpp 173–209,225 |
| RF17 | Score, Dist, Lifes e pontos flutuantes | skate_action.cpp 457–472,525–533 |
| RF18 | Introdução animada, créditos, Enter inicia, Esc sai | skate_action.cpp 257–375; sticker_man.h |
| RF19 | Sleep(30+speed-xpos*0.55); + reduz speed em 2, - aumenta em 2 | skate_action.cpp 171,240–244 |
| RF20 | Queda animada, cerca de 18 pausas de 100 ms | skate_action.cpp 482–523 |

## Detalhes de objetos e cenário
Dois obstáculos, cada um sorteado entre buraco e cavaletes; Y aleatório 17–21 para buraco e moeda, 17–20 para cavaletes. Uma moeda ativa; se inativa, rand()%50==2 pode ativá-la por iteração. Moeda não coletada reaparece com mesma cor/valor quando recicla; ao coletar, desativa. A coleta usa colisão com pulo=false, mas recebe o Y atual do personagem. Nuvens e casa avançam uma coluna a cada 20 chamadas após contador atingir limite; contador não inicializado no código. Casa começa X=46. A vitória depende da posição da casa, não de tocar a porta. A rua e a calçada usam marcações periódicas com t%13. Não há velocidade absoluta em pixels/s recuperável sem teste.

## Arquitetura histórica
`skate_action.cpp`: estado global, loop, entrada, HUD, cenário, introdução, salto, queda. `Obstaculos.cpp/.h`: objetos, sorteio, scroll e colisão. `Paisagem.cpp/.h`: nuvens e casa. `sticker_man.h`: seis poses, títulos e outros desenhos auxiliares. `CONSOLE.CPP`/`Console.h`: funções clrscr, gotoxy, mostratexto, mostrar (texto/long); chamadas diretas ao console Win32, sem framebuffer próprio. Não portar API de console nem malloc para Atari.

## Riscos e defeitos observados (não reproduzir inadvertidamente)
- Alocações de ponteiros insuficientes: sticker 4 e uso de índice 4; título 10 e índice 10; subtítulo 4 e índice 4. Alocações substituídas por literais, sem free; objeto tem alocação/uso inconsistente (skate_action.cpp 64–72; sticker_man.h). Risco de comportamento indefinido.
- Paisagem::t não inicializado; Obstaculos::ysk1/ysk2 e pontuou podem depender de estado anterior/não inicializado. Colisão no salto usa coordenadas Y armazenadas. A duração de salto de 0,5 s é nominal, não medida.
- `dia` e `speed` globais não reinicializados no rótulo inicio. Sem limite inferior para dia ou speed; Sleep pode receber valor negativo convertido em unsigned; divisão por zero possível em dia zero.
- Tempo usa clock e pausas bloqueantes; duração real depende de execução. Não há srand explícito no loop principal. A lógica de vitória pode sobrescrever status de anoitecer na mesma iteração; dois obstáculos podem provocar quedas no mesmo ciclo. Pontuação pode repetir após sair e voltar à região de sobreposição.
- Não inferir que todas as regras problemáticas são intencionais. Etapa 01 deve definir prioridades, reinício, colisão, RNG, limites e temporização determinística.

## Validação e limites
Análise estática completa para especificação inicial. Wine ausente; nenhuma execução, recompilação, medição de timing ou teste físico. Nenhuma afirmação de equivalência exata fonte/binário. A arquitetura Atari e os limites efetivos de sprites ainda precisam ser projetados e validados em Stella. Não há ROM nesta etapa.
