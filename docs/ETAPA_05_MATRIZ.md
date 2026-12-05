# Matriz de aceite — Etapa 05

Implementação declarada concluída pelo usuário em 05/12/2026 e aceite visual concedido. ROM final: SHA-256 `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d`. PR #5 integrado após autorização em `5e6eae65857d30380e0fc9b66e421110eb595909`; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557). As pendências abaixo permanecem abertas. Detalhes e caminhos locais em [relatório](TEST_REPORT_ETAPA_05.md).

| Critério | Estado | Evidência na ROM final |
|---|---|---|
| C05-01 | validado | Dois builds limpos por alvo, 4096 bytes, BIN/LST/SYM, vetores e hashes conferidos. |
| C05-02 | validado no Stella | Salto de 34 quadros, platô Z=10 de dez quadros e controle X/Y no ar. |
| C05-03 | validado no Stella | FIRE por borda; mantido no pouso não reinicia salto até soltar e pressionar novamente. |
| C05-04 | validado no Stella | Cavalete em X=120 e O=159 causa impacto em F34; desvio em Y evita o impacto. |
| C05-05 | validado no Stella | Cavalete: caixa X de 6 e Y de 12 pixels; limiares X e Y testados, inclusive toque de borda. |
| C05-06 | validado no Stella | Buraco exige altura mínima; cavalete permite passagem durante o salto mesmo em baixa altura. |
| C05-07 | validado no Stella | Travessia do cavalete durante salto registrada uma vez; buraco também atravessado. |
| C05-08 | validado no Stella | Pouso sobre obstáculo, varredura entre amostras e tangência de canto testados. |
| C05-09 | validado no Stella | Impacto, queda de 15 quadros, recuperação e 90 quadros de proteção; obstáculo continua ativo até a saída. |
| C05-10 | validado no Stella | PNGs inspecionados com P0 em X=0 e P1 nas duas paridades, para ambos os tipos. |
| C05-11 | validado no Stella | PC `$F033` confirmado por passo; F7–F306 com 262 linhas; negativo 261 para em F7. |
| C05-12 | validado no Stella | Duas janelas de 300 quadros: salto/travessia e impacto/recuperação, ambas com controle negativo. |
| Regressão histórica completa | pendente | Builds preservam hashes; testes práticos parciais passaram, mas nem todos os limites e poses históricos foram repetidos. |
| Pior caminho VBLANK | pendente | Kernel auditado até 72/76 ciclos; limite estático completo de Update, Prepare e posicionamento não demonstrado. |

As regras finais diferem do plano anterior: salto de 34 quadros com controle aéreo; buraco elíptico de 12 linhas; cavalete vermelho-escuro 8×12 com colisão 6×12 e passagem durante todo o salto; obstáculos persistem após o impacto. Essas regras substituem os limiares e a remoção de obstáculos descritos nas medições antigas.
