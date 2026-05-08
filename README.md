# Smart Installer

[![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)](CHANGELOG.md)
[![Python](https://img.shields.io/badge/python-3.9%2B-blue.svg)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/platform-Windows-lightgrey.svg)]()
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

> Instalador automatizado do sistema **Smart (Pixeon)** para clinicas.
> Automatiza 7 etapas de instalacao em ~5 minutos, sem intervencao do
> tecnico.

## Sumario

- [O que faz](#o-que-faz)
- [Pre-requisitos](#pre-requisitos)
- [Instalacao do projeto](#instalacao-do-projeto)
- [Como usar](#como-usar)
- [Estrutura esperada](#estrutura-esperada)
- [Codigos de saida](#codigos-de-saida)
- [Detalhes de cada etapa](#detalhes-de-cada-etapa)
- [Resolvendo problemas](#resolvendo-problemas)
- [Arquitetura](#arquitetura)
- [Contribuindo](#contribuindo)

## O que faz

Automatiza a instalacao COMPLETA do sistema Smart, em 7 etapas:

| # | Programa | Tipo | Como instala |
|---|----------|------|--------------|
| 1 | SmartUtil | UI | 3x Avancar -> Fechar |
| 2 | BRySignerCAdESCOM (1a) | UI | 3x Next -> Close |
| 3 | BRySignerCAdESCOM (2a) | UI | 3x Next -> Close |
| 4 | PBDK_R2 | Silencioso | Roda sozinho |
| 5 | PB19DKR3 | CMD | Aguarda processo terminar |
| 6 | PB12DKSQL | UI complexa | RegSvr32 + SQL Server + CMD |
| 7 | PowerBuilder 11.5 Runtime | UI (sem admin) | 2x Next -> Install -> Finish |

Tempo total estimado: **4-7 minutos**.

## Pre-requisitos

### Para gerar o `.exe` (uma vez na maquina dev)

- **Windows** (qualquer versao moderna)
- **Python 3.9+** com pip ([download](https://www.python.org/downloads/))

### Para usar o `.exe` (nas clinicas)

- **Windows 7 SP1+ / 10 / 11 / Server**
- Usuario com permissao de **administrador** (UAC)
- Pasta `smart\` original do Smart (Pixeon)

## Instalacao do projeto

```cmd
git clone https://github.com/SEU-USUARIO/smart-installer.git
cd smart-installer
build.bat
```

O `build.bat` instala as dependencias (`pywinauto`, `pyinstaller`, `comtypes`)
e gera o executavel em `dist\InstaladorSmart.exe`.

## Como usar

### Modo interativo (tecnico operando)

1. Copie `InstaladorSmart.exe` + a pasta `smart\` para a maquina cliente
2. Monte a estrutura conforme [a secao abaixo](#estrutura-esperada)
3. **Duplo clique** no `InstaladorSmart.exe`
4. Aceite o UAC
5. Confirme as 7 etapas mostradas
6. **Nao mexa no mouse/teclado** durante a instalacao

### Modo nao interativo (deploy)

```cmd
InstaladorSmart.exe --yes
```

### Outras opcoes

```cmd
InstaladorSmart.exe --help              REM ajuda completa
InstaladorSmart.exe --version           REM mostra a versao
InstaladorSmart.exe --force             REM reinstala se ja existir
InstaladorSmart.exe --base-dir D:\X     REM caminho customizado
InstaladorSmart.exe --log-dir D:\Logs   REM pasta de logs customizada
```

## Estrutura esperada

```
<pasta-do-exe>/
├── InstaladorSmart.exe
└── smart/
    ├── Util/
    │   └── SmartUtil.exe                       <- Etapa 1 (e gera 2 e 3)
    └── SmartPB12/
        ├── PBDK_R2.exe                         <- Etapa 4
        ├── PB19DKR3.exe                        <- Etapa 5
        ├── PB12DKSQL.exe                       <- Etapa 6
        └── PowerBuilder11.5-RUNTIME.exe        <- Etapa 7
```

> O instalador **valida tudo antes de comecar**. Se algum dos arquivos
> estiver faltando, ele aborta com mensagem clara antes de fazer
> qualquer coisa.

## Codigos de saida

| Codigo | Significado |
|--------|-------------|
| `0` | Instalacao concluida com sucesso |
| `1` | Erro durante a instalacao (veja o log) |
| `2` | Cancelado pelo usuario |
| `3` | Sistema ja estava instalado (use `--force` pra reinstalar) |

Exemplo em batch:
```cmd
InstaladorSmart.exe --yes
if %errorlevel% equ 0 echo Sucesso!
if %errorlevel% equ 3 echo Ja estava instalado
```

## Detalhes de cada etapa

### Etapa 1: SmartUtil
3x Avancar (Bem-vindo / Pasta / Confirmar) -> aguarda -> Fechar.

### Etapas 2-3: BRySignerCAdESCOM
3x Next (Welcome / Folder / Confirm) -> aguarda -> Close.

### Etapa 4: PBDK_R2
Executa em modo silencioso, sem janela. Aguarda terminar (timeout 60s).

### Etapa 5: PB19DKR3
Abre um CMD que roda scripts e fecha sozinho. Aguarda processo terminar
(timeout 180s).

### Etapa 6: PB12DKSQL
Fluxo complexo com varias janelas:

- Janela `RegSvr32` -> OK
- `Instalação do Microsoft SQL Server Native Client 2008`:
  - Bem-vindo -> Avancar
  - Termos de licenca -> marca **"Aceito"** -> Avancar
  - Informacoes de Registro -> preenche **Nome com USERNAME do Windows** -> Avancar
  - Selecao de Recursos -> Avancar
  - Pronto para Instalar -> Instalar
  - Conclusao -> Concluir
- CMD final ("Press any key") -> envia ENTER automaticamente

### Etapa 7: PowerBuilder 11.5 Runtime
**NAO roda como administrador.** O instalador escreve no perfil do usuario.

Tecnica de des-elevacao:
1. Lanca via `Shell.Application` (proxy do explorer.exe)
2. Se falhar, tenta via `PowerShell Start-Process`
3. Se falhar, **cai pra rodar como admin mesmo** (decisao do projeto)

Fluxo da janela `Sybase PowerBuilder Standard Runtime Setup`:
- Welcome -> Next
- Destination Folder -> Next
- Ready to Install -> Install
- Complete -> Finish

## Resolvendo problemas

| Sintoma | Causa / solucao |
|---------|----------------|
| `Instaladores PB faltando: ...` | Estrutura errada. Confira se os 4 .exe estao em `smart\SmartPB12\`. |
| `Janela 'X' nao apareceu em 15s` | Versao do instalador mudou. Confira no log qual janela falhou. |
| Travamento na instalacao | Timeouts: 60s pra janelas; 90s pra instalacao. Consulte o log. |
| Erro `AccessDenied` | UAC foi negado. Rode novamente e clique em Sim. |
| `[INFO] Smart ja instalado` | Sistema ja completo. Use `--force` pra reinstalar. |
| PowerBuilder rodando como admin | Tecnica de des-elevacao falhou. Etapa continua valida. |
| CMD do PB12DKSQL nao fecha | O ENTER pode nao ter sido enviado. Manualmente: aperte qualquer tecla no CMD. |
| Antivirus bloqueia o `.exe` | Adicione excecao ou assine o binario. |

## Arquitetura

- **`pywinauto` + backend `win32`**: identifica controles via API nativa do
  Windows. Robusto a DPI/tema/resolucao. ~10-50x mais rapido que UIA pra
  instaladores classicos.
- **Match por texto, nao posicao**: continua funcionando se o instalador
  reposicionar botoes em uma nova versao.
- **Lista de aliases por botao**: cobre PT/EN, com e sem mnemonic (`&`).
- **Auto-elevacao via UAC**: nao precisa abrir CMD admin manualmente.
- **Des-elevacao seletiva**: PowerBuilder Runtime precisa rodar sem admin.
- **Validacao previa de arquivos**: aborta antes de comecar se algum
  installer falta.
- **Aborta na primeira falha**: garante consistencia (uma etapa quebrada =
  sistema inconsistente).
- **Logs detalhados**: sistema, versao, hostname, cada etapa, cada clique.

## Contribuindo

Issues e PRs sao bem-vindos! Para mudancas grandes, abra uma issue antes
pra discutirmos.

Estrutura do projeto:

```
smart-installer/
├── instalador_smart.py    # codigo principal
├── build.bat              # script para gerar o .exe
├── requirements.txt       # dependencias Python
├── README.md              # este arquivo
├── CHANGELOG.md           # historico de versoes
├── LICENSE                # MIT
└── .gitignore
```

## Licenca

[MIT](LICENSE) - codigo livre pra uso, modificacao e distribuicao.

> **Nota:** o software automatiza a instalacao de programas de
> terceiros (Pixeon, BRy, Microsoft, Sybase). Voce e responsavel
> por possuir licencas validas dos programas que instalar.

## Autor

**Gustavo Bezerra** - Data7 Tecnologia
