@echo off
setlocal enabledelayedexpansion

rem --- Work from the folder this script is in ---
cd /d "%~dp0"

set "dir=%cd%"

rem --- Set up / activate venv once, regardless of how many files are passed ---
python -m venv venv
call "%dir%\venv\Scripts\activate"
pip install -r setup/requirements.txt

rem --- If no arguments were passed (double-clicked), prompt for paths ---
if "%~1"=="" (
    echo No file or folder was passed.
    echo Drag and drop one or more files or folders onto this window, or type a path, then press Enter.
    echo Enter a blank line when done.
    echo.

    set count=0
    :promptloop
    set "input="
    set /p "input=Path: "
    if "!input!"=="" goto donepromting
    set /a count+=1
    set "arg!count!=!input!"
    goto promptloop

    :donepromting
    if !count!==0 (
        echo No paths entered. Exiting.
        goto cleanup
    )

    for /l %%i in (1,1,!count!) do (
        call :process "!arg%%i!"
    )
) else (
    rem Arguments were passed - drag-drop or run followed by a path
    for %%A in (%*) do (
        call :process "%%~A"
    )
)

goto cleanup

:process
set "target=%~1"
rem Strip surrounding quotes if user typed them manually
set "target=%target:"=%"
echo.
echo Processing: "%target%"
python manual.py -nt -pa history.txt -i "%target%"
goto :eof

:cleanup
call "%dir%\venv\Scripts\deactivate"
endlocal