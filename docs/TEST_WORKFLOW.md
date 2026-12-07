# Fluxo padrão de teste prático no Stella

Este é o procedimento oficial para testar ROMs do projeto no Windows. O launcher abre o Stella já apontando para a ROM selecionada e monta o alvo automaticamente quando o BIN ainda não existe.

## Etapa 03 — ROM gráfica

Na raiz do repositório:

```powershell
powershell -NoProfile -File .\scripts\run.ps1 -Step03
```

O comando monta `src\step03_multicolor.asm` se necessário e abre `build\step03\step03.bin` no Stella.

Para abrir o debugger:

```powershell
powershell -NoProfile -File .\scripts\run.ps1 -Step03 -Debugger
```

## Etapa 04 — personagem e movimentação

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step04
powershell -NoProfile -File .\scripts\run.ps1 -Step04
powershell -NoProfile -File .\scripts\run.ps1 -Step04 -Debugger
```

No debugger, avance com `frame #5` e `runToPc $f040` até `FrameMeasured`.
Leia `print _fCount` e `print _scanEnd`. Os scripts de controle e negativo
usam as pseudovariáveis do Stella e assumem F0=6. Para outro ponto de
partida, ajuste F0 e F0+300 nas condições. Execute
`exec scripts/stella-step04-control.script` e registre PC, contador e scanlines.
Partindo de F0 em uma sessão limpa, repita com
`exec scripts/stella-step04-negative.script`. O positivo deve parar em
F0+300 com 262 linhas. O negativo deve parar em F0+1 por encontrar 262
quando a expectativa foi ajustada para 261.

Use `stepWhile` nos próximos testes de temporização no Stella. Para cada
ROM, confirme pelo SYM e por passo a instrução executada uma vez por quadro
logo após a atualização de `_fCount` e `_scanEnd`. A condição deve parar
na primeira divergência elegível ou no contador-alvo. Registre F0, PC,
contadores inicial e final, linhas e motivo da parada. Repita o controle
negativo com a mesma ROM e a mesma fronteira.

## ROM de diagnóstico

O alvo histórico da Etapa 02 continua disponível:

```powershell
powershell -NoProfile -File .\scripts\run.ps1
powershell -NoProfile -File .\scripts\run.ps1 -Debugger
```

## Etapa 05 — salto e obstáculos

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step05
powershell -NoProfile -File .\scripts\run.ps1 -Step05
powershell -NoProfile -File .\scripts\run.ps1 -Step05 -Debugger
```

O roteiro `scripts/test-step05-stella.py` e os controles de temporização estão disponíveis para validação. Os resultados da ROM final e as pendências estão no [relatório da Etapa 05](TEST_REPORT_ETAPA_05.md).

## Etapa 06 — moedas, pontuação, vidas e HUD

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step06
powershell -NoProfile -File .\scripts\run.ps1 -Step06
powershell -NoProfile -File .\scripts\run.ps1 -Step06 -Debugger
python scripts/audit-vblank.py build/step06/step06.bin build/step06/step06.sym
```

Para testar um PR com um único comando (baixa o PR, monta e confere todos os alvos, mostra o SHA-256 e abre no Stella):

```powershell
powershell -NoProfile -File .\scripts\test-pr.ps1 -Pr 8
powershell -NoProfile -File .\scripts\test-pr.ps1 -Pr 8 -Step step05 -Debugger
```

O script recusa rodar se houver alterações locais não salvas. A suíte automática do step06 (herdada do step05 + casos da Etapa 06) é `python scripts/test-step06-stella.py`. Depois do teste, volte com `git checkout main`.

Cada subetapa da Etapa 06 é revisada em um PR próprio, cuja descrição traz o roteiro de teste visual. A ROM também pode ser baixada do artefato `diagnostic-rom` da CI do PR. Na 06.1, o `step06` é uma cópia fiel do `step05`, com o mesmo hash.

## Etapa 07 — velocidade, distância e tempo

```powershell
powershell -NoProfile -File .\scriptsuild.ps1 -Target step07
powershell -NoProfile -File .\scriptsun.ps1 -Step07
python scripts/test-step07-stella.py
python scripts/audit-vblank.py build/step07/step07.bin build/step07/step07.sym
```

`test-pr.ps1` abre o `step07` por padrão.

## Regra para novos alvos

Cada nova ROM deve ter um nome de artefato e uma opção explícita no launcher. O fluxo deve manter:

1. montagem automática somente quando o BIN não existir;
2. caminho absoluto resolvido pelo script, incluindo diretórios com espaços;
3. opção equivalente de debugger;
4. build manual separado para reproduzir o BIN, LST, SYM e relatório;
5. alvo diagnóstico preservado como regressão.

O launcher não substitui a validação: depois da abertura, registrar imagem observada, controles testados, limites, temporização e qualquer pendência no relatório da etapa.

## Política de encerramento e merge

Quando uma etapa tiver todos os critérios de aceite atendidos e for marcada como `COMPLETED`:

1. confirmar build e CI do commit final;
2. integrar o PR da etapa na `main`;
3. aguardar e verificar a CI pós-merge;
4. sincronizar a `main` local;
5. registrar o SHA do merge e manter a próxima etapa como `PENDING`.

Quando o usuário solicitar revisão ou reservar a autorização de merge, manter o PR aberto e aguardar essa autorização. Se a CI final ainda estiver pendente, aguardar o resultado antes da integração.

## Ciclo recomendado

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
powershell -NoProfile -File .\scripts\run.ps1 -Step03
# testar visualmente no Stella
powershell -NoProfile -File .\scripts\run.ps1 -Step03 -Debugger
```
