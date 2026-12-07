# Environment inventory

Data: 2026-12-03, Windows PowerShell 5.1.

| Item | Resultado |
|---|---|
| Git | 2.52.0.windows.1 em `C:\Program Files\Git\cmd\git.exe` |
| Windows PowerShell | 5.1.26100.9818 |
| pwsh | Shim `WindowsApps`; versão não resolvida |
| VS Code | comando encontrado, versão CLI não retornada neste ambiente |
| DASM | v2.20.16, ZIP oficial Windows; hash conferido com digest GitHub |
| Stella | 7.0c, ZIP oficial Windows; hash local registrado, digest não publicado |
| SO via WMI | indisponível: acesso negado |

Artefatos oficiais consultados:

- DASM: https://github.com/dasm-assembler/dasm/releases/tag/v2.20.16
- Stella: https://stella-emu.github.io/downloads.html e https://github.com/stella-emu/stella/releases/tag/7.0

Os ZIPs estão em `.tools/` apenas para uso local e são ignorados pelo Git. Nenhum material histórico foi copiado para o build.

## Instalação local reproduzível

`scripts/setup-tools.ps1` baixa os ZIPs oficiais para `.tools/<ferramenta>/`, confere o SHA-256 do ZIP antes de extrair, extrai em `.tools/<ferramenta>/expanded/` e confere o SHA-256 do executável e o banner do DASM. Já instalado e conferido, nada é baixado; `-Force` refaz tudo.

| Arquivo | SHA-256 | Origem do valor |
|---|---|---|
| `dasm-v2.20.16-windows.zip` | `5ffaba02afb2fda824d13a4f680c8105aad8297a6d40df647fb4beabb0270202` | digest publicado no release GitHub |
| `dasm.exe` | `9847e978380ccc856c38c5add3b2a6b991b47148f1eed2d852d0967dd995bb99` | igual ao exigido por `build.ps1` |
| `Stella-7.0c-windows.zip` | `44102ccf8af74b021cf143db346e561c5d6ed2a2e91d79ee6d3c99d7c42f4653` | registrado localmente em 2026-12-07; release não publica digest |
| `Stella-7.0c/Stella.exe` | `79388a8cd5c651f849ad693e069120268ff622e0b09349303935d4081e81e46b` | registrado localmente em 2026-12-07 |

Validação em 2026-12-07 com as ferramentas instaladas por este caminho: `verify-builds.ps1` reproduziu os quatro hashes históricos (step05 `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d`) e `test-step05-stella.py` terminou sem falhas, com 93 verificações em `results.json`.

## Ambiente auxiliar de auditoria (07/12/2026)

Na subetapa 06.0, um ambiente Linux em nuvem usou DASM 2.20.14.1 (pacote Ubuntu) e Python 3 para a auditoria estática. Ele reproduziu bit a bit os hashes de `diagnostic`, `step03`, `step04` e `step05`. Esse ambiente não substitui o DASM 2.20.16 nem o Stella 7.0c do Windows, que continuam oficiais. A CI executa a mesma auditoria. Na 06.2, o mesmo ambiente passou a ter o Stella 6.7.1 (pacote Ubuntu) sob Xvfb. Ele executou a suíte `test-step05-stella.py` (93 verificações) no step05 e no step06 e gerou capturas de tela. Essas evidências são auxiliares; o aceite oficial continua no Stella 7.0c.
