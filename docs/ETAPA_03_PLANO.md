# Etapa 03 — plano executado

## Organização

- `src/diagnostic.asm` permanece como regressão da Etapa 02.
- `src/step03_multicolor.asm` é uma ROM NTSC 4 KiB sem bank switching.
- O quadro é dividido em 3 VSYNC, 37 VBLANK, 192 visíveis e 30 overscan.
- A região visível usa 64 linhas de céu, rua estática e um kernel 2LK de 12 linhas lógicas por 2 scanlines físicas.
- P0 é reposicionado uma vez por quadro; a amostra de `SWCHA` ocorre uma vez por quadro.

## Memória

RAM usada: `$80`–`$83` (X, Y, joystick e temporário). `$84`–`$EF` permanece disponível; `$F0`–`$FF` é reservado à pilha. ROM útil até `$F117`: 280 bytes; padding explícito até `$FFFA` e vetores válidos.

Parâmetros provisórios: X `4..28`, Y lógico `4..40`, Y inicial `20`. Direções são ativas em nível baixo e podem combinar-se para diagonais. Física, salto, colisões e regras finais permanecem fora desta etapa.

## Método de teste

Montar cada alvo duas vezes com o mesmo DASM, comparar SHA-256, conferir tamanho e vetores, e validar a imagem/scanlines no Stella 7.0c. A inspeção visual do Stella não foi automatizada nesta sessão porque o canal nativo de controle de janelas não estava disponível; os itens pendentes estão explícitos no relatório.
