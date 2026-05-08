@echo off
REM ============================================================
REM  commit.bat
REM
REM  Atalho pra fazer commit + push de mudancas no projeto.
REM
REM  Uso:
REM    commit.bat "mensagem do commit"
REM    commit.bat                       (vai pedir mensagem)
REM ============================================================

setlocal EnableDelayedExpansion

cd /d "%~dp0"

REM Verifica se estamos num repo git
if not exist .git (
    echo [ERRO] Pasta atual nao e um repositorio Git.
    echo Rode init_repo.bat primeiro.
    pause & exit /b 1
)

REM Mostra status atual
echo.
echo === Status atual do repositorio ===
git status --short
echo.

REM Pega mensagem de commit
set MSG=%~1
if "!MSG!"=="" (
    set /p MSG="Mensagem do commit (use prefixos: feat/fix/docs/chore): "
)

if "!MSG!"=="" (
    echo [ERRO] Mensagem de commit nao pode ser vazia.
    pause & exit /b 1
)

REM Add + commit + push
echo.
echo === Adicionando arquivos ===
git add .

echo.
echo === Commitando: "!MSG!" ===
git commit -m "!MSG!"
if errorlevel 1 (
    echo [INFO] Nada para commitar.
    pause & exit /b 0
)

echo.
echo === Enviando para GitHub ===
git push
if errorlevel 1 (
    echo [ERRO] Push falhou. Verifique conexao/credenciais.
    pause & exit /b 1
)

echo.
echo ============================================================
echo  Commit enviado com sucesso!
echo ============================================================
echo.

pause
endlocal
