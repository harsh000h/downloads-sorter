@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Downloads Sorter
cd /d "%~dp0" || exit /b 1
set "self=%~nx0"
set "failed=0"

for %%F in (*) do if not exist "%%~fF\" (
    set "source=%%~fF"
    set "name=%%~nxF"
    set "ext=%%~xF"
    call :OrganizeFile
)

if /i "%~1"=="/quiet" exit /b %failed%
echo.
echo Finished. Review any messages above.
pause
exit /b %failed%

:OrganizeFile
if /i "%name%"=="%self%" exit /b 0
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

if not exist "%target%\" md "%target%"
if not exist "%target%\" goto MoveFailed
if exist "%target%\%name%" (
    echo Skipped existing destination: "%name%"
    exit /b 0
)
move /y "%source%" "%target%\" >nul
if errorlevel 1 goto MoveFailed
exit /b 0

:MoveFailed
echo Could not move "%name%"
set "failed=1"
exit /b 1
