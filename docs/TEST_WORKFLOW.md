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

## ROM de diagnóstico

O alvo histórico da Etapa 02 continua disponível:

```powershell
powershell -NoProfile -File .\scripts\run.ps1
powershell -NoProfile -File .\scripts\run.ps1 -Debugger
```

## Regra para novos alvos

Cada nova ROM deve ter um nome de artefato e uma opção explícita no launcher. O fluxo deve manter:

1. montagem automática somente quando o BIN não existir;
2. caminho absoluto resolvido pelo script, incluindo diretórios com espaços;
3. opção equivalente de debugger;
4. build manual separado para reproduzir o BIN, LST, SYM e relatório;
5. alvo diagnóstico preservado como regressão.

O launcher não substitui a validação: depois da abertura, registrar imagem observada, controles testados, limites, temporização e qualquer pendência no relatório da etapa.

## Ciclo recomendado

```powershell
powershell -NoProfile -File .\scripts\build.ps1 -Target step03
powershell -NoProfile -File .\scripts\run.ps1 -Step03
# testar visualmente no Stella
powershell -NoProfile -File .\scripts\run.ps1 -Step03 -Debugger
```
