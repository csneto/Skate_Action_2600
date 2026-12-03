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
