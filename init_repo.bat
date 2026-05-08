@echo off
REM ============================================================
REM  init_repo.bat
REM
REM  Inicializa o repositorio Git local e cria/conecta ao
REM  repositorio "smart-installer" no seu GitHub via GitHub CLI.
REM
REM  Pre-requisitos:
REM    - Git instalado: https://git-scm.com/download/win
REM    - GitHub CLI instalado: https://cli.github.com/
REM    - Voce ja autenticado: gh auth login (rode uma vez)
REM
REM  Execucao: rode este .bat na pasta do projeto.
REM ============================================================

setlocal EnableDelayedExpansion

REM Garante que estamos no diretorio do .bat
cd /d "%~dp0"

echo.
echo ============================================================
echo  Smart Installer - Setup do Repositorio GitHub
echo ============================================================
echo.

REM ---------- Verifica pre-requisitos ----------
where git >nul 2>nul
if errorlevel 1 (
    echo [ERRO] Git nao esta instalado ou nao esta no PATH.
    echo Baixe em: https://git-scm.com/download/win
    pause & exit /b 1
)

where gh >nul 2>nul
if errorlevel 1 (
    echo [ERRO] GitHub CLI nao esta instalado ou nao esta no PATH.
    echo Baixe em: https://cli.github.com/
    pause & exit /b 1
)

REM Verifica autenticacao do gh
gh auth status >nul 2>nul
if errorlevel 1 (
    echo [AVISO] Voce nao esta autenticado no GitHub CLI.
    echo Vou rodar 'gh auth login' agora. Siga as instrucoes.
    echo.
    gh auth login
    if errorlevel 1 (
        echo [ERRO] Autenticacao falhou. Tente manualmente:
        echo   gh auth login
        pause & exit /b 1
    )
)

echo [OK] Git, GitHub CLI e autenticacao validados.
echo.

REM ---------- Inicializa repo local (se ainda nao existir) ----------
if exist .git (
    echo [INFO] Repositorio Git ja inicializado em .git\
) else (
    echo === Inicializando repositorio Git local ===
    git init
    if errorlevel 1 ( echo [ERRO] git init falhou. & pause & exit /b 1 )
    git branch -M main
)

REM ---------- Configura nome/email se ainda nao tiver ----------
git config user.name >nul 2>nul
if errorlevel 1 (
    set /p GIT_NAME="Seu nome (para commits): "
    git config user.name "!GIT_NAME!"
)
git config user.email >nul 2>nul
if errorlevel 1 (
    set /p GIT_EMAIL="Seu email (para commits): "
    git config user.email "!GIT_EMAIL!"
)

REM ---------- Primeiro commit ----------
echo.
echo === Adicionando arquivos e fazendo primeiro commit ===
git add .
git status --short
echo.

git commit -m "feat: versao inicial 2.0.0 do Smart Installer" -m "Automatiza instalacao de 7 programas do sistema Smart (Pixeon): SmartUtil, 2x BRySignerCAdESCOM, PBDK_R2, PB19DKR3, PB12DKSQL e PowerBuilder 11.5 Runtime."
if errorlevel 1 (
    echo [INFO] Nada novo para commitar OU commit falhou.
)

REM ---------- Cria o repositorio remoto no GitHub ----------
echo.
echo === Criando repositorio remoto "smart-installer" no GitHub ===

REM Verifica se o repo ja existe
gh repo view smart-installer >nul 2>nul
if not errorlevel 1 (
    echo [INFO] Repositorio "smart-installer" ja existe no seu GitHub.
    echo [INFO] Vou apenas conectar e fazer push.
    for /f %%u in ('gh api user --jq .login') do set GH_USER=%%u
    git remote remove origin >nul 2>nul
    git remote add origin https://github.com/!GH_USER!/smart-installer.git
) else (
    REM Cria o repo PUBLICO e ja conecta como origin
    gh repo create smart-installer --public --source=. --remote=origin --description "Instalador automatizado do sistema Smart (Pixeon) para clinicas. Automatiza 7 programas em ~5 minutos sem intervencao do tecnico."
    if errorlevel 1 (
        echo [ERRO] Falha ao criar repositorio no GitHub.
        pause & exit /b 1
    )
)

REM ---------- Push ----------
echo.
echo === Enviando para o GitHub ===
git push -u origin main
if errorlevel 1 (
    echo [ERRO] Push falhou. Verifique credenciais.
    pause & exit /b 1
)

echo.
echo ============================================================
echo  PRONTO! Repositorio criado e enviado.
echo ============================================================
for /f %%u in ('gh api user --jq .login') do set GH_USER=%%u
echo  URL: https://github.com/!GH_USER!/smart-installer
echo ============================================================
echo.

REM Abre o repo no navegador
gh repo view --web

pause
endlocal
