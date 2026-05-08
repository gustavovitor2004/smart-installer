# Changelog

Todas as mudancas notaveis deste projeto sao documentadas aqui.

O formato e baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Semantic Versioning](https://semver.org/lang/pt-BR/).

---

## [2.0.0] - 2026-05-07

### Adicionado
- 4 novas etapas de instalacao na fase PB:
  - **PBDK_R2** - execucao silenciosa
  - **PB19DKR3** - CMD automatico monitorado
  - **PB12DKSQL** - fluxo complexo com RegSvr32 + SQL Server Native Client 2008 + CMD final
  - **PowerBuilder 11.5 Runtime** - com tecnica de **des-elevacao**
- Funcao `launch_unelevated()` que tenta lancar processos sem herdar elevacao
  via `Shell.Application` (proxy do explorer.exe), com fallback PowerShell
- Funcao `run_silent_admin()` usando `CREATE_NEW_CONSOLE` pra evitar
  conflitos entre o console do script e o dos instaladores filhos
- Funcao `fill_text_field()` pra preencher campos de texto (usado no SQL Server)
- Funcao `send_enter_to_cmd()` que detecta CMDs aguardando input e envia ENTER
- Validacao previa de TODOS os instaladores antes de comecar (falha rapida)
- Pause no fim do script pra usuario sempre ver mensagem final

### Alterado
- Versao 1.0.0 -> 2.0.0
- `total_steps` de 4 para 7
- Tela de pre-instalacao agora lista as 7 etapas
- `kill_stuck_installers` agora cobre todos os 7 processos
- Tempo estimado: 1-2 minutos -> 4-7 minutos

### Corrigido
- Problema do CMD fechar imediatamente apos confirmacao com S
  (causa: `subprocess.run` com `capture_output=False` em console elevado)

---

## [1.0.0] - 2026-05-07

### Adicionado
- Versionamento com `__version__`
- Logging de informacoes do sistema (Windows version, arquitetura, locale,
  hostname, usuario)
- Deteccao de instalacao pre-existente via registro do Windows
- Tela de "Pronto pra comecar" com info do sistema e confirmacao
- Codigos de saida padronizados (0=ok, 1=erro, 2=cancelado, 3=ja instalado)
- Aliases multi-idioma para botoes (PT/EN, com e sem mnemonic `&`)
- Funcao `kill_stuck_installers()` pra processos zumbi
- Build script com `--noupx` (anti-falso-positivo de antivirus)

### Alterado
- Backend pywinauto: `uia` -> `win32` (10-50x mais rapido)
- `CLICK_DELAY`: 5s -> 1s
- `INSTALL_SETTLE_DELAY`: 7s -> 5s
- Aliases dos botoes reordenados (mais provaveis primeiro - eliminou ~6s
  de tentativa-e-erro por clique)

### Corrigido
- `[WinError 740] requested operation requires elevation` ao lancar
  SmartUtil sem elevacao (substituido `subprocess.Popen` por
  `ShellExecuteExW` com auto-elevacao)
- `wait_for_window` lento por usar `wait()` em vez de `exists()` direto

---

## [0.1.0] - 2026-05-06

### Adicionado
- Versao inicial do instalador automatizado
- Suporte a SmartUtil + 2 instancias do BRySignerCAdESCOM
- Backend pywinauto com matching por titulo de janela e texto de botao
- Logging em arquivo + console
- Retry automatico (max 2 tentativas por etapa)
- Barra de progresso simples no console
- Auto-elevacao via UAC

[2.0.0]: https://github.com/SEU-USUARIO/smart-installer/releases/tag/v2.0.0
[1.0.0]: https://github.com/SEU-USUARIO/smart-installer/releases/tag/v1.0.0
[0.1.0]: https://github.com/SEU-USUARIO/smart-installer/releases/tag/v0.1.0
