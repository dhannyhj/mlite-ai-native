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
shift /1
goto :parse_args

:args_done

pushd "%~dp0.." >nul 2>nul
if errorlevel 1 (
	echo ERROR: gagal menentukan path installer.
	exit /b 1
)
set "REPO_ROOT=%CD%"
popd >nul
set "TEMPLATES_ROOT=%REPO_ROOT%\templates"
set "HAS_ERROR=0"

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

call :copy_file "%TEMPLATES_ROOT%\.github\copilot-instructions.md" "%TARGET_ROOT%\.github\copilot-instructions.md" ".github\copilot-instructions.md"
call :copy_file "%TEMPLATES_ROOT%\CLAUDE.md" "%TARGET_ROOT%\CLAUDE.md" "CLAUDE.md"

call :copy_file "%TEMPLATES_ROOT%\.ai\README.md" "%TARGET_ROOT%\.ai\README.md" ".ai\README.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\CURRENT-TASK.md" "%TARGET_ROOT%\.ai\CURRENT-TASK.md" ".ai\CURRENT-TASK.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\glossary.md" "%TARGET_ROOT%\.ai\glossary.md" ".ai\glossary.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\PRIORITY.md" "%TARGET_ROOT%\.ai\PRIORITY.md" ".ai\PRIORITY.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\architecture\anti-patterns.md" "%TARGET_ROOT%\.ai\architecture\anti-patterns.md" ".ai\architecture\anti-patterns.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\architecture\bounded-contexts.md" "%TARGET_ROOT%\.ai\architecture\bounded-contexts.md" ".ai\architecture\bounded-contexts.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\architecture\overview.md" "%TARGET_ROOT%\.ai\architecture\overview.md" ".ai\architecture\overview.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\architecture\system-layers.md" "%TARGET_ROOT%\.ai\architecture\system-layers.md" ".ai\architecture\system-layers.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\_template.context.md" "%TARGET_ROOT%\.ai\context\_template.context.md" ".ai\context\_template.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\bpjs_emr.context.md" "%TARGET_ROOT%\.ai\context\bpjs_emr.context.md" ".ai\context\bpjs_emr.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\bpjs.context.md" "%TARGET_ROOT%\.ai\context\bpjs.context.md" ".ai\context\bpjs.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\farmasi.context.md" "%TARGET_ROOT%\.ai\context\farmasi.context.md" ".ai\context\farmasi.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\igd.context.md" "%TARGET_ROOT%\.ai\context\igd.context.md" ".ai\context\igd.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\kasir_rawat_inap.context.md" "%TARGET_ROOT%\.ai\context\kasir_rawat_inap.context.md" ".ai\context\kasir_rawat_inap.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\kasir_rawat_jalan.context.md" "%TARGET_ROOT%\.ai\context\kasir_rawat_jalan.context.md" ".ai\context\kasir_rawat_jalan.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\laboratorium.context.md" "%TARGET_ROOT%\.ai\context\laboratorium.context.md" ".ai\context\laboratorium.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\laporan.context.md" "%TARGET_ROOT%\.ai\context\laporan.context.md" ".ai\context\laporan.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\master.context.md" "%TARGET_ROOT%\.ai\context\master.context.md" ".ai\context\master.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\pasien.context.md" "%TARGET_ROOT%\.ai\context\pasien.context.md" ".ai\context\pasien.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\radiologi.context.md" "%TARGET_ROOT%\.ai\context\radiologi.context.md" ".ai\context\radiologi.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\rawat_inap.context.md" "%TARGET_ROOT%\.ai\context\rawat_inap.context.md" ".ai\context\rawat_inap.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\rawat_jalan.context.md" "%TARGET_ROOT%\.ai\context\rawat_jalan.context.md" ".ai\context\rawat_jalan.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\satu_sehat.context.md" "%TARGET_ROOT%\.ai\context\satu_sehat.context.md" ".ai\context\satu_sehat.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\settings.context.md" "%TARGET_ROOT%\.ai\context\settings.context.md" ".ai\context\settings.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\context\vclaim.context.md" "%TARGET_ROOT%\.ai\context\vclaim.context.md" ".ai\context\vclaim.context.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\ADR-000-template.md" "%TARGET_ROOT%\.ai\decisions\ADR-000-template.md" ".ai\decisions\ADR-000-template.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\ADR-001-no_rkm_medis-immutable.md" "%TARGET_ROOT%\.ai\decisions\ADR-001-no_rkm_medis-immutable.md" ".ai\decisions\ADR-001-no_rkm_medis-immutable.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\ADR-002-no_rawat-immutable.md" "%TARGET_ROOT%\.ai\decisions\ADR-002-no_rawat-immutable.md" ".ai\decisions\ADR-002-no_rawat-immutable.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\ADR-003-soft-delete-policy.md" "%TARGET_ROOT%\.ai\decisions\ADR-003-soft-delete-policy.md" ".ai\decisions\ADR-003-soft-delete-policy.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\ADR-004-plugin-architecture.md" "%TARGET_ROOT%\.ai\decisions\ADR-004-plugin-architecture.md" ".ai\decisions\ADR-004-plugin-architecture.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\decisions\INDEX.md" "%TARGET_ROOT%\.ai\decisions\INDEX.md" ".ai\decisions\INDEX.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\db-map.md" "%TARGET_ROOT%\.ai\navigation\db-map.md" ".ai\navigation\db-map.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\dependencies.md" "%TARGET_ROOT%\.ai\navigation\dependencies.md" ".ai\navigation\dependencies.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\flow-map.md" "%TARGET_ROOT%\.ai\navigation\flow-map.md" ".ai\navigation\flow-map.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\module-map.md" "%TARGET_ROOT%\.ai\navigation\module-map.md" ".ai\navigation\module-map.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\service-map.md" "%TARGET_ROOT%\.ai\navigation\service-map.md" ".ai\navigation\service-map.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\ui-map.md" "%TARGET_ROOT%\.ai\navigation\ui-map.md" ".ai\navigation\ui-map.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\impact\kamar_inap.impact.md" "%TARGET_ROOT%\.ai\navigation\impact\kamar_inap.impact.md" ".ai\navigation\impact\kamar_inap.impact.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\impact\master_obat.impact.md" "%TARGET_ROOT%\.ai\navigation\impact\master_obat.impact.md" ".ai\navigation\impact\master_obat.impact.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\impact\nota_jual.impact.md" "%TARGET_ROOT%\.ai\navigation\impact\nota_jual.impact.md" ".ai\navigation\impact\nota_jual.impact.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\impact\pasien.impact.md" "%TARGET_ROOT%\.ai\navigation\impact\pasien.impact.md" ".ai\navigation\impact\pasien.impact.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\navigation\impact\reg_periksa.impact.md" "%TARGET_ROOT%\.ai\navigation\impact\reg_periksa.impact.md" ".ai\navigation\impact\reg_periksa.impact.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\orchestrator\config.md" "%TARGET_ROOT%\.ai\orchestrator\config.md" ".ai\orchestrator\config.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\orchestrator\README.md" "%TARGET_ROOT%\.ai\orchestrator\README.md" ".ai\orchestrator\README.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\rules\ALWAYS.md" "%TARGET_ROOT%\.ai\rules\ALWAYS.md" ".ai\rules\ALWAYS.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\rules\bpjs-rules.md" "%TARGET_ROOT%\.ai\rules\bpjs-rules.md" ".ai\rules\bpjs-rules.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\rules\coding-style.md" "%TARGET_ROOT%\.ai\rules\coding-style.md" ".ai\rules\coding-style.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\rules\db-rules.md" "%TARGET_ROOT%\.ai\rules\db-rules.md" ".ai\rules\db-rules.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\rules\NEVER.md" "%TARGET_ROOT%\.ai\rules\NEVER.md" ".ai\rules\NEVER.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\workflows\bpjs-feature-flow.md" "%TARGET_ROOT%\.ai\workflows\bpjs-feature-flow.md" ".ai\workflows\bpjs-feature-flow.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\workflows\bugfix-flow.md" "%TARGET_ROOT%\.ai\workflows\bugfix-flow.md" ".ai\workflows\bugfix-flow.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\workflows\feature-flow.md" "%TARGET_ROOT%\.ai\workflows\feature-flow.md" ".ai\workflows\feature-flow.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\workflows\refactor-flow.md" "%TARGET_ROOT%\.ai\workflows\refactor-flow.md" ".ai\workflows\refactor-flow.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\workflows\vscode-daily-workflow.md" "%TARGET_ROOT%\.ai\workflows\vscode-daily-workflow.md" ".ai\workflows\vscode-daily-workflow.md"
call :copy_file "%TEMPLATES_ROOT%\.ai\index\README.md" "%TARGET_ROOT%\.ai\index\README.md" ".ai\index\README.md"

call :copy_file "%TEMPLATES_ROOT%\plugins\pasien\README.ai.md" "%TARGET_ROOT%\plugins\pasien\README.ai.md" "plugins\pasien\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\bpjs_emr\README.ai.md" "%TARGET_ROOT%\plugins\bpjs_emr\README.ai.md" "plugins\bpjs_emr\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\rawat_jalan\README.ai.md" "%TARGET_ROOT%\plugins\rawat_jalan\README.ai.md" "plugins\rawat_jalan\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\rawat_inap\README.ai.md" "%TARGET_ROOT%\plugins\rawat_inap\README.ai.md" "plugins\rawat_inap\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\igd\README.ai.md" "%TARGET_ROOT%\plugins\igd\README.ai.md" "plugins\igd\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\farmasi\README.ai.md" "%TARGET_ROOT%\plugins\farmasi\README.ai.md" "plugins\farmasi\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\laboratorium\README.ai.md" "%TARGET_ROOT%\plugins\laboratorium\README.ai.md" "plugins\laboratorium\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\laporan\README.ai.md" "%TARGET_ROOT%\plugins\laporan\README.ai.md" "plugins\laporan\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\kasir_rawat_jalan\README.ai.md" "%TARGET_ROOT%\plugins\kasir_rawat_jalan\README.ai.md" "plugins\kasir_rawat_jalan\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\kasir_rawat_inap\README.ai.md" "%TARGET_ROOT%\plugins\kasir_rawat_inap\README.ai.md" "plugins\kasir_rawat_inap\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\settings\README.ai.md" "%TARGET_ROOT%\plugins\settings\README.ai.md" "plugins\settings\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\vclaim\README.ai.md" "%TARGET_ROOT%\plugins\vclaim\README.ai.md" "plugins\vclaim\README.ai.md"
call :copy_file "%TEMPLATES_ROOT%\plugins\satu_sehat\README.ai.md" "%TARGET_ROOT%\plugins\satu_sehat\README.ai.md" "plugins\satu_sehat\README.ai.md"

call :copy_file "%REPO_ROOT%\scripts\generate-ai-index.php" "%TARGET_ROOT%\tools\generate-ai-index.php" "tools\generate-ai-index.php"
call :copy_file "%REPO_ROOT%\scripts\update-ai-index.php" "%TARGET_ROOT%\tools\update-ai-index.php" "tools\update-ai-index.php"

if "%HAS_ERROR%"=="1" (
	echo [mlite-ai-native] Install gagal. Ada file yang tidak berhasil dicopy.
	exit /b 1
)

if "%DRY_RUN%"=="false" (
	call :verify_post_install
	if errorlevel 1 exit /b 1
)

echo [mlite-ai-native] Install selesai.
if "%DRY_RUN%"=="true" (
	echo DRY-RUN selesai - tidak ada perubahan yang dilakukan
	echo Untuk menjalankan install, gunakan: installer\install.bat "%TARGET_ROOT%"
) else (
	echo Backup tersimpan di: %BACKUP_DIR%
	set /p GENERATE_NOW=Jalankan generate index sekarang? [Y/n]:
	if /I "!GENERATE_NOW!"=="n" (
		echo Langkah lanjut manual: php %TARGET_ROOT%\tools\generate-ai-index.php
	) else (
		php "%TARGET_ROOT%\tools\generate-ai-index.php"
	)
)
exit /b 0

:copy_file
set "SRC_FILE=%~1"
set "DEST_FILE=%~2"
set "REL_PATH=%~3"
for %%I in ("%DEST_FILE%") do set "DEST_DIR=%%~dpI"

if "%DRY_RUN%"=="true" (
	if exist "%DEST_FILE%" (
		echo   [DRY-RUN] backup: !REL_PATH!
	)
	echo   [DRY-RUN] install: !REL_PATH!
	exit /b 0
)

if not exist "%SRC_FILE%" (
	echo   [ERROR] source tidak ditemukan: %SRC_FILE%
	set "HAS_ERROR=1"
	exit /b 1
)

if exist "%DEST_FILE%" (
	for %%I in ("%BACKUP_DIR%\!REL_PATH!") do set "BACKUP_DIR_FILE=%%~dpI"
	mkdir "!BACKUP_DIR_FILE!" >nul 2>nul
	copy /Y "%DEST_FILE%" "%BACKUP_DIR%\!REL_PATH!" >nul
	if errorlevel 1 (
		echo   [ERROR] gagal backup: !REL_PATH!
		set "HAS_ERROR=1"
		exit /b 1
	)
	echo   backup: !REL_PATH!
)

mkdir "!DEST_DIR!" >nul 2>nul
copy /Y "%SRC_FILE%" "%DEST_FILE%" >nul
if errorlevel 1 (
	echo   [ERROR] gagal install: !REL_PATH!
	set "HAS_ERROR=1"
	exit /b 1
)
echo   install: !REL_PATH!
exit /b 0

:verify_post_install
echo [mlite-ai-native] Verifikasi pasca-install...

if not exist "%TARGET_ROOT%\.github\copilot-instructions.md" (
	echo   [ERROR] file wajib tidak ditemukan: .github\copilot-instructions.md
	exit /b 1
)

if not exist "%TARGET_ROOT%\CLAUDE.md" (
	echo   [ERROR] file wajib tidak ditemukan: CLAUDE.md
	exit /b 1
)

if not exist "%TARGET_ROOT%\tools\generate-ai-index.php" (
	echo   [ERROR] file wajib tidak ditemukan: tools\generate-ai-index.php
	exit /b 1
)

if not exist "%TARGET_ROOT%\tools\update-ai-index.php" (
	echo   [ERROR] file wajib tidak ditemukan: tools\update-ai-index.php
	exit /b 1
)

set "CTX_COUNT=0"
for /f %%N in ('dir /b /a-d "%TARGET_ROOT%\.ai\context\*.context.md" 2^>nul ^| find /c /v ""') do set "CTX_COUNT=%%N"

set "PLUGIN_README_COUNT=0"
for /r "%TARGET_ROOT%\plugins" %%F in (README.ai.md) do set /a PLUGIN_README_COUNT+=1

if %CTX_COUNT% LSS 17 (
	echo   [ERROR] jumlah context pack kurang. Ditemukan: %CTX_COUNT%, minimal: 17
	exit /b 1
)

if %PLUGIN_README_COUNT% LSS 13 (
	echo   [ERROR] jumlah plugin README.ai.md kurang. Ditemukan: %PLUGIN_README_COUNT%, minimal: 13
	exit /b 1
)

echo   [OK] context pack: %CTX_COUNT%
echo   [OK] plugin README.ai.md: %PLUGIN_README_COUNT%
echo   [OK] tools script terpasang
exit /b 0
