@echo off
cd /d "%~dp0"
setlocal EnableDelayedExpansion
chcp 65001 >nul
cls
title Cepstral Swift Via Command / Windows Server

for /F %%a in ('echo prompt $E ^| cmd') do set "esc=%%a"
set "home=!esc![H"
set "c0_val=30" & set "c1_val=34" & set "c2_val=32" & set "c3_val=36" & set "c4_val=31" & set "c5_val=35" & set "c6_val=33" & set "c7_val=37"
set "c8_val=90" & set "c9_val=94" & set "ca_val=92" & set "cb_val=96" & set "cc_val=91" & set "cd_val=95" & set "ce_val=93" & set "cf_val=97"
set "b0_val=40" & set "b1_val=44" & set "b2_val=42" & set "b3_val=46" & set "b4_val=41" & set "b5_val=45" & set "b6_val=43" & set "b7_val=47"
set "b8_val=100" & set "b9_val=104" & set "ba_val=102" & set "bb_val=106" & set "bc_val=101" & set "bd_val=105" & set "be_val=103" & set "bf_val=107"

for %%f in (0 1 2 3 4 5 6 7 8 9 a b c d e f) do (
    set "c%%f=!esc![!c%%f_val!m"
    for %%b in (0 1 2 3 4 5 6 7 8 9 a b c d e f) do (
        if "%%f"=="0" set "b%%b=!esc![!b%%b_val!m"
        set "c%%f_b%%b=!esc![!c%%f_val!;!b%%b_val!m"
    )
)
set "reset=!esc![0m"

REM Auto-detect 64-bit vs 32-bit Cepstral installation
if exist "C:\Program Files\Cepstral\bin\swift.exe" (
    set SWIFT_PATH="C:\Program Files\Cepstral\bin\swift.exe"
) else if exist "C:\Program Files (x86)\Cepstral\bin\swift.exe" (
    set SWIFT_PATH="C:\Program Files (x86)\Cepstral\bin\swift.exe"
) else (
    color cf
    echo ERROR: Could not find swift.exe!
    echo Please Install Cepstral Swift 5 on Cepstral Archive on https://netgames.approximasterstudios2004.ddnsgeek.com
    pause
    exit /b
)

:MENU
cls
echo !cb!==========================================!reset!
echo !cf!         CEPSTRAL SWIFT MENU!reset!
echo !cb!==========================================!reset!
echo  !ca![1]!reset! Register Voice (via reg_info.txt)
echo  !ca![2]!reset! Check Installed Voices ^& License Status
echo  !ca![3]!reset! Convert input.txt to output.wav
echo  !ca![4]!reset! Exit
echo  !ca![5]!reset! Register Voice Preset (from initialize\)
echo !cb!==========================================!reset!
echo.

choice /c 12345 /n /m "Select an option [1-5]: "

if errorlevel 5 goto REGISTER_PRESET
if errorlevel 4 goto EXIT
if errorlevel 3 goto GENERATE
if errorlevel 2 goto CHECK
if errorlevel 1 goto REGISTER

:REGISTER
echo.
if exist "%~dp0reg_info.txt" (
    echo Registering voice from reg_info.txt...
    !SWIFT_PATH! --reg-voice < "%~dp0reg_info.txt"
) else (
    echo !cc!Error: reg_info.txt not found in %~dp0!reset!
)
echo.
pause
goto MENU

:REGISTER_PRESET
echo.
set /p "voice=Enter Voice Name (e.g. David): "
if exist "%~dp0initialize\!voice!.txt" (
    echo Registering !voice! from initialize\!voice!.txt...
    !SWIFT_PATH! --reg-voice < "%~dp0initialize\!voice!.txt"
) else (
    echo !cc!Error: initialize\!voice!.txt not found in %~dp0!reset!
)
echo.
pause
goto MENU

:CHECK
echo.
!SWIFT_PATH! --voices
echo.
pause
goto MENU

:GENERATE
echo.
if exist "%~dp0input.txt" (
    echo Generating output.wav...
    !SWIFT_PATH! -n David -f "%~dp0input.txt" -o "%~dp0output.wav"
    echo !ca!Done! Saved to output.wav!reset!
) else (
    echo !cc!Error: input.txt not found in %~dp0!reset!
)
echo.
pause
goto MENU

:EXIT
exit /b 0
