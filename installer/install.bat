@echo off
setlocal enabledelayedexpansion

REM install.bat
set "TARGET_ROOT="
set DRY_RUN=false
:parse_args
if "%~1"=="" goto :args_done
if /I "%~1"=="--dry-run" (
	set DRY_RUN=true
) else if not defined TARGET_ROOT (
	set "TARGET_ROOT=%~1"
)
shift
goto :parse_args

:args_done

if "%TARGET_ROOT%"=="" (
	for %%C in ("%~dp0..\..\mLite-6.3.0" "%~dp0..\..\mlite-6.3.0" "%~dp0..\..\mLite" "%~dp0..\..\mlite" "%CD%") do (
		if exist "%%~fC\index.php" (
			set "TARGET_ROOT=%%~fC"
			goto :target_ready
		)
	)
	echo mLite root tidak terdeteksi otomatis.
	set /p TARGET_ROOT=Masukkan path root mLite:
	if "!TARGET_ROOT!"=="" (
		echo Usage: installer\install.bat ^<path-to-mlite-root^> [--dry-run]
		exit /b 1
	)
)

:target_ready

if "%TARGET_ROOT%"=="" (
	echo ERROR: target root tidak ditemukan.
	exit /b 1
)

if not exist "%TARGET_ROOT%" (
	echo ERROR: target root tidak ditemukan: %TARGET_ROOT%
	exit /b 1
)

if not exist "%TARGET_ROOT%\index.php" (
	echo ERROR: target tidak terlihat seperti root mLite ^(index.php tidak ada^)
	exit /b 1
)

for /f "tokens=1-4 delims=/ " %%a in ('date /t') do set D=%%d%%b%%c
for /f "tokens=1-3 delims=:" %%a in ('time /t') do set T=%%a%%b
set BACKUP_DIR=%TARGET_ROOT%\.ai-backup\%D%-%T%

if "%DRY_RUN%"=="true" (
	echo [mlite-ai-native] DRY-RUN mode - preview only, no changes will be made
) else (
	mkdir "%BACKUP_DIR%" >nul 2>nul
)

echo [mlite-ai-native] Install ke: %TARGET_ROOT%

if "%DRY_RUN%"=="true" (
	echo   [DRY-RUN] install: .github\copilot-instructions.md
	if exist "%TARGET_ROOT%\.github\copilot-instructions.md" (
		echo   [DRY-RUN] backup: .github\copilot-instructions.md
	)
) else (
	if exist "%TARGET_ROOT%\.github\copilot-instructions.md" (
		mkdir "%BACKUP_DIR%\.github" >nul 2>nul
		copy /Y "%TARGET_ROOT%\.github\copilot-instructions.md" "%BACKUP_DIR%\.github\copilot-instructions.md" >nul
	)
	mkdir "%TARGET_ROOT%\.github" >nul 2>nul
	copy /Y "%TEMPLATES_ROOT%\.github\copilot-instructions.md" "%TARGET_ROOT%\.github\copilot-instructions.md" >nul
	echo   install: .github\copilot-instructions.md
)

if "%DRY_RUN%"=="true" (
	echo   [DRY-RUN] install: CLAUDE.md
	if exist "%TARGET_ROOT%\CLAUDE.md" (
		echo   [DRY-RUN] backup: CLAUDE.md
	)
) else (
	if exist "%TARGET_ROOT%\CLAUDE.md" (
		copy /Y "%TARGET_ROOT%\CLAUDE.md" "%BACKUP_DIR%\CLAUDE.md" >nul
	)
	copy /Y "%TEMPLATES_ROOT%\CLAUDE.md" "%TARGET_ROOT%\CLAUDE.md" >nul
	echo   install: CLAUDE.md
)

mkdir "%TARGET_ROOT%\.ai" >nul 2>nul
if "%DRY_RUN%"=="true" (
	echo   [DRY-RUN] install: .ai\PRIORITY.md
	if exist "%TARGET_ROOT%\.ai\PRIORITY.md" (
		echo   [DRY-RUN] backup: .ai\PRIORITY.md
	)
) else (
	if exist "%TARGET_ROOT%\.ai\PRIORITY.md" (
		copy /Y "%TARGET_ROOT%\.ai\PRIORITY.md" "%BACKUP_DIR%\PRIORITY.md" >nul
	)
	copy /Y "%TEMPLATES_ROOT%\.ai\PRIORITY.md" "%TARGET_ROOT%\.ai\PRIORITY.md" >nul
	echo   install: .ai\PRIORITY.md
)

if not exist "%TARGET_ROOT%\.ai\CURRENT-TASK.md" (
	copy /Y "%TEMPLATES_ROOT%\.ai\CURRENT-TASK.md.template" "%TARGET_ROOT%\.ai\CURRENT-TASK.md" >nul
	echo   install: .ai\CURRENT-TASK.md
)

mkdir "%TARGET_ROOT%\.ai\context" >nul 2>nul
if not exist "%TARGET_ROOT%\.ai\context\_template.context.md" (
	copy /Y "%TEMPLATES_ROOT%\.ai\context\_template.context.md" "%TARGET_ROOT%\.ai\context\_template.context.md" >nul
	echo   install: .ai\context\_template.context.md
)

mkdir "%TARGET_ROOT%\.ai\workflows" >nul 2>nul
if not exist "%TARGET_ROOT%\.ai\workflows\vscode-daily-workflow.md" (
	copy /Y "%TEMPLATES_ROOT%\.ai\workflows\vscode-daily-workflow.md" "%TARGET_ROOT%\.ai\workflows\vscode-daily-workflow.md" >nul
	echo   install: .ai\workflows\vscode-daily-workflow.md
)

mkdir "%TARGET_ROOT%\tools" >nul 2>nul
if "%DRY_RUN%"=="true" (
	echo   [DRY-RUN] install: tools\generate-ai-index.php
	echo   [DRY-RUN] install: tools\update-ai-index.php
) else (
	copy /Y "%REPO_ROOT%\scripts\generate-ai-index.php" "%TARGET_ROOT%\tools\generate-ai-index.php" >nul
	copy /Y "%REPO_ROOT%\scripts\update-ai-index.php" "%TARGET_ROOT%\tools\update-ai-index.php" >nul
	echo   install: tools\generate-ai-index.php
	echo   install: tools\update-ai-index.php
)

echo [mlite-ai-native] Install selesai.
if "%DRY_RUN%"=="true" (
	echo DRY-RUN selesai - tidak ada perubahan yang dilakukan
	echo Untuk menjalankan install, gunakan: installer\install.bat "%TARGET_ROOT%"
) else (
	echo Backup tersimpan di: %BACKUP_DIR%
	echo Langkah lanjut: php %TARGET_ROOT%\tools\generate-ai-index.php
)
exit /b 0
