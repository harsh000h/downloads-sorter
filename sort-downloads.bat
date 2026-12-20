@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Downloads Sorter
cd /d "%~dp0" || exit /b 1
set "self=%~nx0"
set "failed=0"
set "dryrun=0"
set "quiet=0"

:ParseArgs
if "%~1"=="" goto Start
if /i "%~1"=="/quiet" (
    set "quiet=1"
    shift
    goto ParseArgs
)
if /i "%~1"=="/dry-run" (
    set "dryrun=1"
    shift
    goto ParseArgs
)
if /i "%~1"=="/help" goto Help
echo Unknown option: "%~1"
goto HelpError

:Start
call :ValidateConfig
if errorlevel 1 exit /b 3
for %%F in (*) do if not exist "%%~fF\" (
    set "source=%%~fF"
    set "name=%%~nxF"
    set "ext=%%~xF"
    call :OrganizeFile
)
if "%quiet%"=="1" exit /b %failed%
echo.
echo Finished. Review any messages above.
pause
exit /b %failed%

:Help
echo Usage: sort-downloads.bat [/dry-run] [/quiet] [/help]
echo   /dry-run  Show planned moves without changing files or folders.
echo   /quiet    Skip the final pause.
echo   /help     Show this help.
exit /b 0

:HelpError
echo Use /help for usage.
exit /b 2

:ValidateConfig
if not exist "categories.ini" exit /b 0
set "invalidConfig=0"
for /f "usebackq tokens=1,* delims==" %%A in ("categories.ini") do (
    set "customExt=%%A"
    set "customTarget=%%B"
    call :ValidateMapping
)
if "%invalidConfig%"=="1" exit /b 1
exit /b 0

:ValidateMapping
if not defined customExt goto InvalidMapping
if not defined customTarget goto InvalidMapping
if "%customExt:~0,1%"=="." goto InvalidMapping
if not "%customExt%"=="%customExt: =%" goto InvalidMapping
if "%customTarget%"=="." goto InvalidMapping
if "%customTarget%"==".." goto InvalidMapping
for %%D in ("%customTarget%") do if /i not "%%~nxD"=="%customTarget%" goto InvalidMapping
exit /b 0

:InvalidMapping
echo Invalid category mapping: "%customExt%=%customTarget%"
set "invalidConfig=1"
exit /b 1

:OrganizeFile
if /i "%name%"=="%self%" exit /b 0
if /i "%name%"=="categories.ini" exit /b 0
if /i "%ext%"==".crdownload" exit /b 0
if /i "%ext%"==".part" exit /b 0
if /i "%ext%"==".tmp" exit /b 0
set "target=Others"
for %%E in (mp4 mkv avi mov wmv flv webm 3gp) do if /i "%ext%"==".%%E" set "target=Videos"
for %%E in (jpg jpeg png gif bmp webp heic svg) do if /i "%ext%"==".%%E" set "target=Photos"
for %%E in (pdf doc docx xls xlsx csv ppt pptx) do if /i "%ext%"==".%%E" set "target=Documents"
for %%E in (txt) do if /i "%ext%"==".%%E" set "target=Txt Files"
for %%E in (mp3 wav aac flac m4a ogg) do if /i "%ext%"==".%%E" set "target=Music"
for %%E in (zip rar 7z tar gz) do if /i "%ext%"==".%%E" set "target=Zip"
for %%E in (exe msi apk) do if /i "%ext%"==".%%E" set "target=Apps"

if exist "categories.ini" for /f "usebackq tokens=1,* delims==" %%A in ("categories.ini") do (
    set "customExt=%%A"
    set "customTarget=%%B"
    call :ApplyCustom
)
if exist "%target%" if not exist "%target%\" goto DestinationBlocked
if exist "%target%\%name%" (
    echo Skipped existing destination: "%name%"
    exit /b 0
)
if "%dryrun%"=="1" (
    echo Would move "%name%" to "%target%\"
    exit /b 0
)
if not exist "%target%\" md "%target%"
if not exist "%target%\" goto MoveFailed
move /y "%source%" "%target%\" >nul
if errorlevel 1 goto MoveFailed
echo Moved "%name%" to "%target%\"
exit /b 0

:DestinationBlocked
echo Destination is not a folder: "%target%"
set "failed=1"
exit /b 1

:ApplyCustom
if not defined customExt exit /b 0
if not defined customTarget exit /b 0
if /i not "%ext%"==".%customExt%" exit /b 0
if "%customTarget%"=="." exit /b 0
if "%customTarget%"==".." exit /b 0
for %%D in ("%customTarget%") do if /i not "%%~nxD"=="%customTarget%" exit /b 0
set "target=%customTarget%"
exit /b 0

:MoveFailed
echo Could not move "%name%"
set "failed=1"
exit /b 1
