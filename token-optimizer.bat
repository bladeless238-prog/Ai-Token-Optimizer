@echo off
setlocal EnableExtensions EnableDelayedExpansion
title AI Token Optimizer - App Launcher

:: ============================================================
:: CONFIG (edit these)
:: ============================================================
:: Command that runs the optimizer CLI. Examples:
::   token-optimizer
::   python -m token_optimizer
set "OPT_CMD=token-optimizer"
set "LEVEL=balanced"
set "DRYRUN=0"
set "PROJECT_DIR=%CD%"
:: ============================================================

for /f %%T in ('powershell -nologo -noprofile -command "Get-Date -Format yyyyMMdd-HHmmss"') do set "TS=%%T"

:: Verify the optimizer command is reachable
for /f "tokens=1" %%C in ("%OPT_CMD%") do set "OPT_EXE=%%C"
where %OPT_EXE% >nul 2>&1
if errorlevel 1 (
    echo [error] Optimizer command not found: %OPT_CMD%
    echo         Install it or edit OPT_CMD at the top of this file.
    pause
    exit /b 1
)

:menu
cls
set "DONE="
set "TOTAL=0"
echo ============================================================
echo   AI TOKEN OPTIMIZER - instruction file optimizer
echo ============================================================
echo   Project : %PROJECT_DIR%
echo   Level   : %LEVEL%
if "%DRYRUN%"=="1" (echo   Mode    : DRY RUN ^(no files changed^)) else (echo   Mode    : APPLY ^(backup created before every change^))
echo ------------------------------------------------------------
echo   1  Claude Code      (CLAUDE.md)
echo   2  Codex            (AGENTS.md)
echo   3  opencode         (AGENTS.md)
echo   4  Antigravity      (GEMINI.md, AGENTS.md, .agent\rules)
echo   5  Gemini CLI       (GEMINI.md)
echo   6  Cursor           (.cursorrules, .cursor\rules)
echo   7  Windsurf         (.windsurfrules)
echo   8  Cline            (.clinerules)
echo   9  GitHub Copilot   (copilot-instructions.md)
echo   A  ALL of the above
echo ------------------------------------------------------------
echo   L  Change level     P  Change project folder
echo   D  Toggle dry run   Q  Quit
echo ============================================================
choice /c 123456789ALPDQ /n /m "Select: "

if errorlevel 14 goto :quit
if errorlevel 13 goto :toggle_dry
if errorlevel 12 goto :set_project
if errorlevel 11 goto :set_level
if errorlevel 10 goto :run_all
if errorlevel 9 call :app_copilot & goto :finish
if errorlevel 8 call :app_cline & goto :finish
if errorlevel 7 call :app_windsurf & goto :finish
if errorlevel 6 call :app_cursor & goto :finish
if errorlevel 5 call :app_gemini & goto :finish
if errorlevel 4 call :app_antigravity & goto :finish
if errorlevel 3 call :app_opencode & goto :finish
if errorlevel 2 call :app_codex & goto :finish
if errorlevel 1 call :app_claude & goto :finish
goto :menu

:run_all
call :app_claude
call :app_codex
call :app_opencode
call :app_antigravity
call :app_gemini
call :app_cursor
call :app_windsurf
call :app_cline
call :app_copilot
goto :finish

:finish
echo.
echo ------------------------------------------------------------
echo   Total saved: !TOTAL! bytes
echo ------------------------------------------------------------
pause
goto :menu

:toggle_dry
if "%DRYRUN%"=="1" (set "DRYRUN=0") else (set "DRYRUN=1")
goto :menu

:set_level
echo.
echo   1 = safe   2 = balanced   3 = aggressive
choice /c 123 /n /m "Level: "
if errorlevel 3 set "LEVEL=aggressive" & goto :menu
if errorlevel 2 set "LEVEL=balanced" & goto :menu
set "LEVEL=safe"
goto :menu

:set_project
echo.
set "NEWDIR="
set /p "NEWDIR=New project folder (empty = keep): "
if not defined NEWDIR goto :menu
if exist "!NEWDIR!\" (set "PROJECT_DIR=!NEWDIR!") else (echo [error] Folder not found. & pause)
goto :menu

:quit
endlocal
exit /b 0

:: ============================================================
:: Per-app target lists
:: Paths follow each tool's commonly documented conventions;
:: adjust them if your setup differs.
:: ============================================================
:app_claude
echo.
echo === Claude Code ===
call :process "%PROJECT_DIR%\CLAUDE.md"
call :process "%USERPROFILE%\.claude\CLAUDE.md"
goto :eof

:app_codex
echo.
echo === Codex ===
call :process "%PROJECT_DIR%\AGENTS.md"
call :process "%USERPROFILE%\.codex\AGENTS.md"
goto :eof

:app_opencode
echo.
echo === opencode ===
call :process "%PROJECT_DIR%\AGENTS.md"
call :process "%USERPROFILE%\.config\opencode\AGENTS.md"
goto :eof

:app_antigravity
echo.
echo === Antigravity ===
call :process "%PROJECT_DIR%\GEMINI.md"
call :process "%PROJECT_DIR%\AGENTS.md"
if exist "%PROJECT_DIR%\.agent\rules\" for %%R in ("%PROJECT_DIR%\.agent\rules\*.md") do call :process "%%~fR"
goto :eof

:app_gemini
echo.
echo === Gemini CLI ===
call :process "%PROJECT_DIR%\GEMINI.md"
call :process "%USERPROFILE%\.gemini\GEMINI.md"
goto :eof

:app_cursor
echo.
echo === Cursor ===
call :process "%PROJECT_DIR%\.cursorrules"
if exist "%PROJECT_DIR%\.cursor\rules\" for %%R in ("%PROJECT_DIR%\.cursor\rules\*.mdc") do call :process "%%~fR"
goto :eof

:app_windsurf
echo.
echo === Windsurf ===
call :process "%PROJECT_DIR%\.windsurfrules"
goto :eof

:app_cline
echo.
echo === Cline ===
call :process "%PROJECT_DIR%\.clinerules"
goto :eof

:app_copilot
echo.
echo === GitHub Copilot ===
call :process "%PROJECT_DIR%\.github\copilot-instructions.md"
goto :eof

:: ============================================================
:: :process <file>
:: Optimizes one file. Backs up only when the file is replaced.
:: ============================================================
:process
set "F=%~f1"
if not exist "%F%" echo   [skip] not found: %F%& goto :eof
if not "!DONE:;%F%;=!"=="!DONE!" echo   [skip] already processed: %F%& goto :eof
set "DONE=!DONE!;%F%;"

set "OUTF=%F%.opt.tmp"
set "ERRF=%F%.opt.err"
echo   [work] %F%

%OPT_CMD% optimize "%F%" --level %LEVEL% -o "%OUTF%" >nul 2>"%ERRF%"
if errorlevel 1 echo   [fail] optimizer returned an error, see: %ERRF%& del "%OUTF%" 2>nul & goto :eof
del "%ERRF%" 2>nul
if not exist "%OUTF%" echo   [fail] optimizer produced no output& goto :eof

for %%A in ("%F%") do set /a ORIG=%%~zA
for %%A in ("%OUTF%") do set /a NEW=%%~zA
set /a SAVED=ORIG-NEW

if !SAVED! LEQ 0 echo   [keep] no gain ^(!ORIG! to !NEW! bytes^)& del "%OUTF%" & goto :eof
if "%DRYRUN%"=="1" echo   [dry ] would save !SAVED! bytes ^(!ORIG! to !NEW!^)& del "%OUTF%" & goto :eof

copy /y "%F%" "%F%.%TS%.bak" >nul
move /y "%OUTF%" "%F%" >nul
echo   [done] saved !SAVED! bytes ^(!ORIG! to !NEW!^), backup: %F%.%TS%.bak
set /a TOTAL+=SAVED
goto :eof
