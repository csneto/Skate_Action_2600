# Skate Action 2600

Fundação técnica do port Atari 2600. A Etapa 02 contém somente uma ROM de diagnóstico NTSC, build reproduzível em PowerShell e validações de ambiente. Gameplay, sprites e kernel definitivo ficam para etapas posteriores.

## Build local

Na raiz do repositório:

```powershell
powershell -NoProfile -File .\scripts\build.ps1
```

O build gera `build/diagnostic.bin`, `.lst`, `.sym` e `build-report.json`. O script falha se DASM não for encontrado, retornar código diferente de zero ou produzir uma ROM que não tenha exatamente 4096 bytes.

Para abrir no Stella:

```powershell
powershell -NoProfile -File .\scripts\run.ps1 -Debug
```

Ferramentas locais ficam fora do Git em `.tools/`. O inventário, hashes, critérios e limitações estão em `docs/`.
