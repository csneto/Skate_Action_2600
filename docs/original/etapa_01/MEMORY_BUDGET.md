# Orçamento de memória e ciclos
Valores conceituais, não medições. Metas não substituem limites físicos; exceder meta exige revisão, exceder limite impede aprovação. A exigência multicolorida foi aprovada depois da estimativa de ROM.
## RAM
| Componente | Bytes |
|---|---:|
| Personagem | 10 |
| Objetos e colisões | 16 |
| Pontos, vidas e estado | 16 |
| Cenário | 7 |
| Kernel/posicionamento | 16 |
| HUD | 16 |
| Áudio | 6 |
| Temporários gerais | 8 |
| Pilha | 16 |
| Total | 111 |
| Reserva | 17 |
Meta até 112, limite 128 incluindo pilha. High Score removido. Medir profundidade de chamadas, pushes e reutilização de temporários.
## ROM
| Componente | Bytes |
|---|---:|
| Kernel/posicionamento | 1024 |
| Lógica/colisões | 1024 |
| HUD | 512 |
| Sprites/fontes/tabelas | 384 |
| Inicialização/estados | 320 |
| Áudio | 192 |
| Telas | 128 |
| Vetores | 6 |
| Total | 3590 |
| Reserva | 506 |
Meta até 3.690 bytes úteis, ROM final exatamente 4.096 com preenchimento. Cores: 48 bytes de bitmap mais 12 compartilhados ou 48 individuais. Se não previstos no orçamento, adicionar 12–48 bytes, resultando em 3.602–3.638 e reserva 494–458, sem contar código/alinhamentos adicionais. Não somar duas vezes se já incluídos nos 384. Medir listagem e símbolos; incluir preenchimentos de alinhamento na ocupação efetiva, distinguir padding final. Otimizar antes de propor expansão; nenhuma expansão autorizada automaticamente.
## Ciclos
| Fase | Linhas | Ciclos brutos |
|---|---:|---:|
| VSYNC | 3 | 228 |
| VBLANK | 37 | 2812 |
| Visível | 192 | 14592 |
| Overscan | 30 | 2280 |
| Total | 262 | 19912 |
VBLANK+overscan = 5092 ciclos brutos; meta 4582 (aproximadamente 90%). Cada janela deve caber separadamente, inclusive WSYNC, temporização e reposicionamento. Verificar pior caso e pontos exatos de escrita TIA. Frame nominal ~60 Hz, não exatamente 60,000; tempos de gameplay nominais por frames. Nenhuma medição executada.
