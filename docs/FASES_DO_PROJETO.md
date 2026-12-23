# Skate Action 2600: a história e as fases do projeto

Este documento conta, do começo ao fim, como um jogo em texto feito em C++ virou uma ROM de 4 KiB para o Atari 2600. Ele é pensado para quem chega ao repositório sem conhecer nada do projeto. Cada fase tem o objetivo, o que foi feito, uma ideia do porquê e onde estão as provas. Os números de PR, hashes e relatórios vêm dos arquivos do repositório; onde não há registro, o texto diz isso.

## 1. De onde veio o jogo

**O jogo original.** Skate Action nasceu como um jogo de console em ASCII, escrito em C++ (versão 1.7, de 2011), durante a pós-graduação em jogos digitais do autor, Carlos Silva Neto. Segundo a documentação que acompanhava a entrega original, a tela tinha 80×25 caracteres e o desenvolvimento levou cerca de 70 horas. Neste repositório não há registro da instituição, da disciplina ou das datas da atividade, e este documento não os inventa.

A ideia do jogo: um garoto de skate precisa chegar em casa antes de anoitecer, ou fica de castigo. Pular obstáculos dá pontos, as moedas amarelas valem mais, e cada dia fica mais curto que o anterior.

![Tela do jogo original em ASCII](img/original-cpp-v1.7.png)

**O desejo antigo.** Fazer um jogo para o Atari 2600 era um sonho de longa data do autor. Este projeto junta as duas coisas: leva o jogo da pós-graduação para o console que ele sempre quis programar. A regra do projeto é de **porte**, não de remake: o objetivo é o jogo rodar no Atari 2600 de verdade, com os limites do hardware, e não imitá-lo numa plataforma moderna.

**Como o projeto começou.** Em 30 de novembro de 2026, Carlos abriu duas conversas de planejamento com uma IA: uma para escolher o agente e o ambiente de programação, outra para analisar o jogo original. Ele já tinha achado o código-fonte e a apresentação do jogo nos materiais da pós-graduação, além de várias versões do executável e arquivos de texto com os sprites. Duas decisões dessa fase moldaram o resto: **começar simples**, usando a própria arquitetura dos jogos antigos, e trabalhar em **etapas**, em que cada etapa termina gerando o prompt (o texto de instruções) da etapa seguinte. A regra continuou: o repositório guarda vários desses prompts, em `docs/PROMPT_ETAPA_NN.md` e em `docs/original/`.

**Os limites que moldam tudo.** Uma ROM de 4096 bytes, sem troca de bancos; 128 bytes de RAM, incluindo a pilha; sem framebuffer, porque o Atari desenha a imagem linha a linha, no mesmo instante em que ela aparece na TV; vídeo NTSC de 262 linhas, 192 visíveis. Boa parte do trabalho foi fazer caber, e cada fase abaixo brigou com esses números.

**Como o trabalho foi conduzido.** Uma etapa de cada vez: primeiro um plano para o dono do projeto aprovar, depois a implementação num branch, com testes e um relatório, e só então a integração por pull request. As ROMs de etapas anteriores foram mantidas com hashes fixados, para que nada antigo quebrasse sem aviso. O trabalho foi feito por Carlos junto com agentes de IA (o histórico mostra commits de Claude e do Copilot).

## 2. Do ASCII ao Atari: como cada coisa foi traduzida

No original, tudo é desenhado com letras numa tela de texto. No Atari, tudo é feito de pixels e de poucos objetos de hardware. Veja o skatista do jogo de 2011, nas seis poses guardadas em `sticker_man.h`:

```text
 pose 0 (andando)  pose 1 (andando)  pose 2 (subindo)  pose 3 (descendo)  pose 4 (no ar)   pose 5 (abertura)
    O                 O                 O/               \O                \O/              \O/
   /|\               /|`               /|_                _|\                 |                |
 \_/_\_             \_//__              / __             \_  \             \_/_\_            / \
  o  o               o  o             \_--o              o--__              o  o            \_____
                                        o                    o                                o  o
```

Obstáculos e moeda do original:

```text
  buraco        cavalete        moeda
  ____            /\              .-.
 (    )          /  \            | $ |
  ----              /\            '-'
                   /  \
```

Nuvens e a casa (a meta de cada dia) também eram desenhadas com letras:

```text
      ,--._,---.            (_)
    _(_,-'      )    ________[_]________
  ,'  (        )    /\        ______    \
 (     `--._,-'    //_\       \    /\    \
  `--.__,-'       //___\       \__/  \    \
                 //_____\       \ |[]|     \
```

| No jogo original (ASCII) | No Atari 2600 | Etapa |
|---|---|---|
| Boneco de 6 poses feito de letras | Sprite P0 de 8×12 pixels, uma cor por linha, 2 poses de movimento mais salto | 3, 4, 5 |
| Buraco `(    )` | Anel vermelho (depois, um buraco preto e achatado), sprite P1 | 5, 7, 8 |
| Cavalete em `/\` | Cavalete vermelho; na versão final, uma coluna preta pela rua toda (objeto Ball) | 5, 10 |
| Moeda `$` verde (40) ou amarela (100) | "$" em P1, comum ou especial, com os mesmos valores | 6, 7 |
| Texto `Score`, `Dist`, `Lifes` | Placar de seis dígitos, barra de distância e uma cabeça por vida | 6, 7 |
| Nuvens em letras | Blocos brancos do playfield que derivam devagar | 7, 8 |
| Sol de letras que desce | Sol amarelo que se põe atrás das montanhas | 7, 8, 10 |
| Casa grande no fim do dia | Casa que se aproxima nas últimas 100 unidades; "UFA CHEGUEI!" | 8 |
| Título em letras grandes e skatista animado | Tela de título SKATE ACTION com a melodia de início | 9 |
| Sem registro de som na análise do original | Efeitos de pulo, moeda, vida extra e impacto, e bipes de alerta | 9 |

O resultado em tela, no Stella (emulador):

![Cenário final com HUD](img/etapa-07-cenario.png)

## 3. Visão geral

| Etapa | Tema | Resultado principal |
|---|---|---|
| 00 | Recuperação do original | Leitura do C++ de 2011 e catálogo de sprites |
| 01 | Projeto e decisões | 93 decisões de design, critérios de aceite |
| 02 | Ambiente | Build reproduzível, Stella, CI |
| 03 | Gráficos | Skatista multicolorido, 262 linhas estáveis |
| 04 | Movimento | Andar, poses, limites da tela |
| 05 | Salto e obstáculos | Pular, buraco, cavalete, colisão |
| 06 | Moedas e placar | Pontos, vidas, GAME OVER, HUD |
| 07 | Mundo | Velocidade, distância, cenário, sol |
| 08 | Dias | Casa, montanhas, dias mais curtos |
| 09 | Abertura e som | Título, sons, RESET |
| 10 | Balanceamento | Dificuldade, testes longos |
| 11 a 12 | Jogo e candidata a release | Feitos junto com a Etapa 10 |
| 13 | Hardware real | Testado num Atari 2600 PAL-M |
| 14 | Release | v1.0.0 |

## 4. As fases

### Etapa 00: entender o jogo original
Antes de escrever uma linha de 6502, foi preciso descobrir o que o jogo de 2011 realmente fazia. A análise do código C++ (feita só lendo, sem executar) gerou 20 regras funcionais (RF01 a RF20): setas movem o skatista, a barra de espaço salta, buraco vale 10 pontos, cavalete 20, moeda verde 40, moeda amarela 100, 3 vidas, distância 1000, dia inicial de 60 s que encurta 5 s por dia, e assim por diante. A análise também listou defeitos do original que **não** deviam ser copiados, como variáveis não inicializadas e alocações erradas.
Onde ler: [docs/original/BASELINE_ORIGINAL.md](original/BASELINE_ORIGINAL.md), [catálogo de sprites](original/SPRITES_ORIGINAIS.md).

### Etapa 01: o projeto no papel
Decisões de design, arquitetura, orçamento de memória e critérios de aceite, num pacote de 93 decisões (D01-01 a D01-93). É a lei do projeto: em caso de dúvida, vale o que ficou decidido aqui, a menos que o dono tenha decidido outra coisa depois. Os arquivos foram importados na íntegra em [docs/original/etapa_01/](original/etapa_01/). Não há PR próprio desta etapa; ela é anterior ao repositório e foi importada na Etapa 06.0.

### Etapa 02: ambiente e primeira ROM
Antes do jogo, a fábrica: build por um comando (`scripts/build.ps1`), montador DASM, emulador Stella, CI no GitHub que monta tudo duas vezes e confere que o resultado é idêntico. A primeira ROM é só um diagnóstico. Um bug ensinou uma lição cedo: a inicialização da RAM preenchia `$00-$7F` por engano, e foi corrigida e documentada (PRs 1 e 2). Também nasceu aqui o critério de teste de **300 quadros consecutivos** com um controle negativo, isto é, um teste feito para falhar de propósito, provando que a verificação realmente pega erros.
Onde ler: [matriz](ETAPA_02_MATRIZ.md).

### Etapa 03: gráficos multicoloridos
Em um Atari, o jogador (P0) normalmente tem uma cor só. Aqui o kernel de vídeo muda a cor a cada linha, para o skatista ter chapéu, rosto, camisa, calça e skate coloridos. A ROM mantém exatamente 262 linhas por quadro (PR 3).
Onde ler: [relatório](TEST_REPORT_ETAPA_03.md).

### Etapa 04: movimento
O skatista anda com o joystick, alterna duas poses a cada 8 quadros e para nos limites da tela (X de 0 a 152, Y de 72 a 144). O teste de 300 quadros com `stepWhile` ficou como método padrão (PR 4).
Onde ler: [matriz](ETAPA_04_MATRIZ.md).

### Etapa 05: salto e obstáculos
FIRE faz o skatista pular (34 quadros). Surgiram o buraco, que exige altura, e o cavalete, que pode ser atravessado pulando. Há colisão com varredura entre quadros, queda e recuperação (PR 5). Aqui o jogo começa a ser jogo.

![Skatista e um cavalete](img/etapa-05-salto-obstaculo.png)

Onde ler: [matriz](ETAPA_05_MATRIZ.md), [relatório](TEST_REPORT_ETAPA_05.md). Duas dívidas técnicas da etapa (regressão histórica e prova do tempo de VBLANK) foram fechadas na subetapa 06.0.

### Etapa 06: moedas, placar e vidas
Subetapas 06.0 a 06.7 (PRs 6 a 13). A lógica do jogo saiu do VBLANK, que estava com só 1,9% de folga, e foi para o overscan. Entraram 3 vidas com GAME OVER, o placar em BCD de seis dígitos, vida extra a cada 2000 pontos (máximo 5) e as moedas de 40 e 100 pontos, com 20% de chance da especial. O RESET e o recomeço também nasceram aqui.

![Moedas comum e especial, com placar](img/etapa-06-moedas.png)

Onde ler: [matriz](ETAPA_06_MATRIZ.md), [relatório](TEST_REPORT_ETAPA_06.md).

### Etapa 07: o mundo se move
Velocidade que depende da posição do skatista (três faixas), distância de 1000 unidades, relógio de 60 s, céu que muda com o tempo e sol que se põe. O cenário foi refeito várias vezes seguindo a tela original e o gosto do dono: céu turquesa, grama, calçada com juntas que rolam, rua, faixa amarela, HUD no estilo "Smurfs" com barra de distância e uma cabeça por vida, e a moeda em forma de "$" (PRs 14 a 18).

![Cenário final com HUD](img/etapa-07-cenario.png)

Onde ler: [matriz](ETAPA_07_MATRIZ.md), [plano](ETAPA_07_PLANO.md).

### Etapa 08: dias, casa e montanhas
Ao chegar em casa ("UFA CHEGUEI!"), o FIRE começa o dia seguinte, com bônus de 200 pontos mais 10 por segundo que sobrou. Os dias encurtam (60, 55, 50, 45, 40 s) e é daí que vem a dificuldade: é preciso andar mais à direita, ou seja, mais rápido. A casa aparece nas últimas 100 unidades, as montanhas ficam no horizonte, o sol se põe atrás delas e as nuvens ganharam mais detalhe (PRs 19 e 20).

![Chegada em casa](img/etapa-08-chegada.png)

Onde ler: [matriz](ETAPA_08_MATRIZ.md).

### Etapa 09: abertura e som
Tela de título SKATE ACTION, efeitos sonoros (pulo, moeda, vida extra, impacto), um bipe nos segundos finais, a melodia de início e uma mais rápida na chegada. Corrigiu-se o interruptor RESET, ignorado desde a Etapa 06. Para abrir espaço, a ROM foi reorganizada antes, com comportamento comprovadamente idêntico em 9.000 quadros (PRs 21 a 23).
Onde ler: [matriz](ETAPA_09_MATRIZ.md).

### Etapas 10, 11 e 12: balanceamento e release candidata
Esta etapa foi guiada pelo dono jogando (PR 24, 20/12/2026): intervalo entre obstáculos menor a cada dia (32, 32, 24, 16 e 8 pixels), barricada como uma coluna preta que atravessa a rua inteira e só se passa pulando, sol visível até o tempo zero, alarme com 10 s restantes. Depois vieram os testes longos: 7 cenários de 10.000 quadros e uma corrida contínua de 108.000 quadros (30 minutos de jogo), sem falha. Ficaram duas ressalvas aceitas pelo dono e registradas: só 24 bytes de ROM livres e 8,0% de folga no overscan. As Etapas 11 (playtest) e 12 (candidata a release) foram cumpridas dentro desta.
Onde ler: [matriz](ETAPA_10_MATRIZ.md), [relatório](TEST_REPORT_ETAPA_10.md).

### Etapa 13: Atari de verdade
Até aqui, tudo rodava em emulador. Em 23/12/2026 a ROM foi jogada no Atari 2600 do próprio autor, um console brasileiro **PAL-M** fabricado em 01/11/1983 que funciona até hoje, com cartucho Harmony e TV Philips. Ou seja, um jogo de 2026 rodando num aparelho de 43 anos: som, joystick e jogabilidade normais, 7 dias seguidos sem problema, e o jogo inicia tanto pelo FIRE quanto pela chave de início do console. As cores saíram deslocadas, como as de cartuchos comerciais NTSC nesse mesmo console, e foram corrigidas no próprio aparelho, sem mudar a ROM. **Limite do teste:** o console é PAL-M, não NTSC, e não houve teste em console NTSC; o dono aceitou o teste como suficiente.
Onde ler: [roadmap](ROADMAP.md).

### Etapa 14: v1.0.0
Release publicada com a ROM de 4096 bytes e o arquivo de somas de verificação. SHA-256 da ROM: `a049db8fc0db71b5873d0528b5ae2e637b97cdbe127abef8bfbb4422154a82d1`. O projeto foi encerrado em 23/12/2026 com a aprovação do dono.

**O resultado em vídeo.** Uma partida jogada pelo autor na v1.0.0 (1 min 24 s): [assistir no YouTube](https://youtu.be/bihKD9Jon7k).

## 5. Lições que ficaram

- **Medir antes de afirmar.** Cada etapa deixou números (ciclos, bytes, quadros) e uma lista do que não foi verificado.
- **Teste que pode falhar.** O controle negativo provou que os testes enxergam o erro que procuram.
- **Congelar o que funciona.** Cada ROM antiga tem o hash fixado, então a regressão aparece sozinha.
- **O limite cria o desenho.** Os 4096 bytes e as 262 linhas decidiram sprites, kernel e até a dificuldade do jogo.
- **Dizer o que não se sabe.** Falta de hardware NTSC, de teste de ouvido e de parte do arquivo original ficaram escritas, em vez de supostas.

## 6. Como rodar e onde continuar

A ROM pronta está na [release v1.0.0](https://github.com/csneto/Skate_Action_2600/releases/tag/v1.0.0). Para montar a partir do fonte (Windows, PowerShell, DASM e Stella): `scripts\setup-tools.ps1`, depois `scripts\build.ps1 -Target step09` e `scripts\run.ps1 -Step09`. Para a documentação técnica detalhada, comece por [AGENTS.md](../AGENTS.md), [ROADMAP](ROADMAP.md), [GAME_DESIGN](GAME_DESIGN.md) e [CHANGELOG](../CHANGELOG.md).

## 7. Glossário rápido

- **6502/6507:** o processador do Atari 2600, de 1977. Roda a uns 1,19 MHz.
- **ROM / RAM:** a ROM guarda o programa (4096 bytes aqui); a RAM guarda o que muda durante o jogo (128 bytes, e a pilha divide esse espaço).
- **TIA:** o chip de vídeo e som. Não há memória de imagem: o programa precisa dizer ao chip o que desenhar a cada linha da TV, em tempo real. Isso se chama *racing the beam*, correr atrás do feixe.
- **Kernel:** a parte do programa que desenha as linhas visíveis. Tem de acabar a tempo, sempre, ou a imagem treme.
- **VBLANK e overscan:** as linhas em que a TV não mostra imagem. É onde cabe a lógica do jogo (mover obstáculos, somar pontos).
- **P0, P1, Ball:** objetos de hardware que o TIA sabe desenhar: dois "jogadores" e uma bola. O skatista é o P0, o buraco e a moeda são o P1, e a barricada é a Ball.
- **Playfield:** o fundo em blocos grandes (grama, céu em faixas, HUD).
- **NTSC e PAL-M:** padrões de TV. O jogo foi feito para NTSC; o console testado é PAL-M, brasileiro.
- **DASM e Stella:** o montador que transforma o código assembly em ROM, e o emulador do Atari para testar.
- **SHA-256:** uma impressão digital da ROM. Se um bit mudar, o resultado muda; assim se prova que duas ROMs são idênticas.
- **BCD:** forma de guardar números em que cada metade do byte é um dígito decimal, ideal para mostrar o placar.
