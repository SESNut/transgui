@echo off

echo "Usage: %~nx0 <lazarus_dir>"

if "%1" NEQ "" (
    set "LAZARUS_DIR=%1"
) else if not defined LAZARUS_DIR (
    set "LAZARUS_DIR=C:\lazarus"
)

set path=%LAZARUS_DIR%;%LAZARUS_DIR%\fpc\3.2.2\bin\x86_64-win64;%path%
set "PROG_VER="
set /p "PROG_VER="<..\..\VERSION.txt
if not defined PROG_VER goto err

if defined LAZARUS_PCP (
    lazbuild --add-package ../../trcomp.lpk "--lazarusdir=%LAZARUS_DIR%" "--pcp=%LAZARUS_PCP%"
    if errorlevel 1 goto err
    lazbuild -B ../../trcomp.lpk "--lazarusdir=%LAZARUS_DIR%" "--pcp=%LAZARUS_PCP%"
    if errorlevel 1 goto err
    lazbuild -B ../../transgui.lpi "--lazarusdir=%LAZARUS_DIR%" "--pcp=%LAZARUS_PCP%"
) else (
    lazbuild --add-package ../../trcomp.lpk
    if errorlevel 1 goto err
    lazbuild -B ../../trcomp.lpk
    if errorlevel 1 goto err
    lazbuild -B ../../transgui.lpi
)
if errorlevel 1 goto err

if not exist ..\..\transgui.exe (
    for /f "delims=" %%F in ('dir /b /s ..\..\transgui.exe 2^>nul') do (
        copy /y "%%F" ..\..\transgui.exe >nul
        goto :exe_ready
    )
    echo Built transgui.exe was not found anywhere under repository root.
    goto err
)
:exe_ready

upx --best --compress-resources=0 ..\..\transgui.exe
if errorlevel 1 goto err

if not (%CODECERT%) == () (
  signtool.exe sign /d "Transmission Remote GUI" /du "https://github.com/transmission-remote-gui/transgui" /f "%CODECERT%" /fd sha256 /tr "http://timestamp.digicert.com" /td sha256 /v ..\..\transgui.exe
  if errorlevel 1 goto err
)

if not exist ..\..\Release mkdir ..\..\Release
del /q ..\..\Release\transgui-%PROG_VER%-x86_64-win64.zip 2>nul
zip -9 -j ..\..\Release\transgui-%PROG_VER%-x86_64-win64.zip ..\..\transgui.exe ..\..\LICENSE.txt ..\..\README.md ..\..\history.txt
if errorlevel 1 goto err
pushd ..\..
zip -9 -r Release\transgui-%PROG_VER%-x86_64-win64.zip lang -x "*.po"
if errorlevel 1 (
  popd
  goto err
)
popd

if not defined CI pause
exit /b 0

:err
if not defined CI pause
exit /b 1
