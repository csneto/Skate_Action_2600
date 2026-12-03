# Changelog

## Etapa 02 — closeout corretivo

- Registrado o merge do PR #1 em `367b97a7b120c47da23f21c37c8d15a605dbf84f` e a CI pós-merge aprovada.
- Corrigida a inicialização da RAM: `LDA #$00` no laço de `$80-$FF`, removendo o preenchimento acidental com `$00-$7F`.
- Preservado o caminho da ROM com espaços no launcher do Stella.
- DASM 2.20.16 agora só é reportado quando banner e identidade SHA-256 são verificados.
- Critério de aceite formal atualizado para 300 frames consecutivos; os 1.800 frames anteriores ficam explicitamente vinculados à ROM pré-correção.
- Atualizados relatório e matriz com RAM, SP, imagem, 192 linhas visíveis, 262 linhas totais, controle negativo e limitações do debugger.
- Preparado o prompt da Etapa 03 — Fundação gráfica multicolorida; implementação mantida pendente.
- PR corretivo #2 integrado na `main` em `965a77b9729124365b84b56b744590b6c5aaf7fc`; CI pós-merge aprovada no run #7.
- Estado final registrado: Etapa 02 `COMPLETED`, Etapa 03 `PENDING`.
