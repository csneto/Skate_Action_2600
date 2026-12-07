# Auditoria estática do pior caminho de VBLANK — step05

Data: 07/12/2026. Subetapa 06.0. ROM auditada: `step05`, 4096 bytes, SHA-256 `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d` (fonte inalterada desde `45ef8bd`). Fecha a pendência "Pior caminho VBLANK" da [matriz da Etapa 05](ETAPA_05_MATRIZ.md).

## Resultado

**Limite físico comprovado; meta de 10% de margem (D01-81) não atendida.** No pior caso, o código entre a escrita de `TIM64T` e a primeira leitura de `INTIM` usa **2673 de 2726 ciclos** (margem de 53 ciclos, 1,9%). Em todo estado alcançável, a espera sai na linha nominal, então o quadro continua com 262 linhas.

> **Correção (06.2, 07/12/2026):** a primeira versão deste relatório usou como limite 43×64 = 2752 ciclos e margem de 79 ciclos (2,9%). A calibração do overscan na 06.2 mostrou no Stella que `INTIM` chega a 0 em escrita + 1 + (N−1)×64 ciclos, e não em escrita + N×64. Com N=35, o overscan teve 29 linhas; com N=36, 30 linhas. O critério correto é que o `sta WSYNC` após a espera caia na linha em que `INTIM` zera (linha 35 da janela). Isso limita a primeira leitura ao ciclo 2730 da janela, ou 2726 ciclos após a escrita. O resultado continua PASS, com margem de 53 ciclos (1,9%). A margem é insuficiente para acrescentar lógica no VBLANK: a Etapa 06 deve mover `Update` para o overscan (D06-02) antes de acrescentar moeda, placar ou HUD.

| Caso (estado alcançável) | Update | Prepare | Ciclos usados | Margem |
|---|---:|---:|---:|---:|
| Obstáculo inativo, incluindo o quadro de geração (O=159 no `Prepare`) | 358 | 1820 | 2597 | 129 (4,7%) |
| Recorte à direita, O=153..159 (`Sweep` sai cedo) | 358 | 1820 | 2597 | 129 (4,7%) |
| **Recorte à esquerda, O=$F9..$FF, PlayerX ≤ 7 (`Sweep` completo)** | 658 | 1815 | **2673** | **53 (1,9%)** |
| Recorte à esquerda, PlayerX ≥ 8 (`Sweep` sai cedo) | 358 | 1815 | 2445 | 281 (10,3%) |
| Centro, O=0..152 (`Sweep` completo) | 658 | 427 | 1457 | 1269 (46,6%) |

O custo dominante é o deslocamento bit a bit do cavalete recortado nas bordas (`RampShiftRight`/`RampShiftLeft`: até 7 deslocamentos × 12 linhas). Uma tabela pré-deslocada ou o recorte por máscara eliminariam esse custo, mas isso muda código aceito e fica para decisão na 06.2.

## Método

Ferramenta: [`scripts/audit-vblank.py`](../scripts/audit-vblank.py), somente biblioteca padrão do Python, executada também pela CI.

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step05
python scripts/audit-vblank.py build/step05/step05.bin build/step05/step05.sym
```

1. **Update, MoveJoystick e Sweep** não têm laços. O limite é o caminho mais longo do grafo de controle, desmontado do BIN. Cada desvio tomado custa +1 ciclo, ou +2 se cruzar página. Toda leitura indexada é cobrada com o ciclo de cruzamento de página, mesmo quando ele não ocorre. Portanto, o resultado é um limite superior seguro, insensível a caminhos inviáveis. Uma aresta de retorno (laço) interrompe a análise. O caso de saída antecipada do `Sweep` (`FarAway`) é limitado da mesma forma.
2. **Prepare e SetHorizPos** têm laços limitados. Eles foram executados num interpretador 6502 que conta ciclos, para todos os valores das entradas que escolhem seus caminhos: `Active`, `ObstacleType`, `ObstacleX` alcançável (159..0 e $FF..$F9, já que $F8 desativa o obstáculo em `Update`), `Protection` 0..90 e `CurrentPose` 0..3. Para o posicionamento: P0 em 0..120 e P1 em 0..152. O resultado é o máximo exato.
3. **Composição:** `TIM64T` termina no ciclo 4 da linha. Somam-se `jsr Update`, `jsr Prepare`, as duas chamadas `SetHorizPos` (cada `WSYNC` arredonda para a linha seguinte), `WSYNC`, `HMOVE` e o preparo do kernel até a leitura de `INTIM`. Critério (corrigido na 06.2): `INTIM` zera em escrita + 1 + 42×64 = ciclo 2693, na linha 35 da janela. A primeira leitura deve terminar até o ciclo 2730, para que o `sta WSYNC` seguinte ainda caia na linha 35.
4. **Separação de casos:** o `Sweep` só passa do teste de faixa quando `O−X+8` está em 0..16. Com O=$100−k (k=1..7), isso exige PlayerX ≤ 8−k ≤ 7. Com O ≥ 128 e O < $F8, a saída é imediata.
5. **Verificação cruzada:** 200 mil estados aleatórios de `Update`, executados no interpretador, deram no máximo 548 ciclos, abaixo do limite estático de 658.
6. **Somente instruções documentadas** (D01-77); a ferramenta para em qualquer opcode desconhecido.

## Ferramental e limites da evidência

- O BIN e o SYM auditados foram gerados neste ambiente Linux com DASM 2.20.14.1 (pacote Ubuntu), que reproduziu bit a bit os quatro hashes aceitos (`diagnostic`, `step03`, `step04`, `step05`). A ferramenta oficial continua sendo o DASM 2.20.16 no Windows e na CI, que roda a mesma auditoria.
- É uma prova estática. Uma confirmação dinâmica no Stella 7.0c (ponto de parada em `WaitVBlank` com cavalete em O=$F9 e P0 em X ≤ 7) pode ser feita no Windows. Ela não substitui esta prova, apenas a complementa.
- O kernel visível (72/76 ciclos por linha, auditado na Etapa 05) e o overscan (30 linhas ociosas) estão fora deste escopo.
