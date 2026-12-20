@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "dry="
set "undo="
set "quiet="
set "help="
:Parse
if "%~1"=="" goto Run
if /i "%~1"=="/dry-run" goto DryRun
if /i "%~1"=="/undo" goto Undo
if /i "%~1"=="/quiet" goto Quiet
if /i "%~1"=="/help" goto HelpOption
echo Unknown option: "%~1"
echo Use /help for usage.
exit /b 2
:DryRun
set "dry=-DryRun"
goto Next
:Undo
set "undo=-Undo"
goto Next
:Quiet
set "quiet=-Quiet"
goto Next
:HelpOption
set "help=-Help"
:Next
shift /1
goto Parse
:Run
where pwsh.exe >nul 2>nul
if errorlevel 1 goto WindowsPowerShell
pwsh.exe -NoLogo -NoProfile -File "%~dp0sort-downloads.ps1" %dry% %undo% %quiet% %help%
goto Result
:WindowsPowerShell
powershell.exe -NoLogo -NoProfile -File "%~dp0sort-downloads.ps1" %dry% %undo% %quiet% %help%
:Result
set "result=%errorlevel%"
if not "%result%"=="0" echo Sorter exited with code %result%.
exit /b %result%
