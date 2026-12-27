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
    echo Please Install Cepstral Swift 5 on Cepstral Archive on https://ddnsgeek.com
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
echo  !ca![3]!reset! Text-to-Speech (Direct Input / .txt Mode)
echo  !ca![4]!reset! Exit
echo  !ca![5]!reset! Register Voice Preset (from initialize\)
echo  !ca![6]!reset! host it as a server
echo !cb!==========================================!reset!
echo.
:choice
choice /c 123456 /n /m "Select an option [1-6]: "
if errorlevel 7 goto WEMADEVFUNTILCFEDITUP
if errorlevel 6 goto SERVER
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
set "tts_voice=David"
set /p "tts_voice=Enter Voice [Default: David]: "

echo.
echo !ca![1]!reset! Direct User Input (Loop)
echo !ca![2]!reset! Text File Mode (.txt Loop)
choice /c 12 /n /m "Select input mode [1-2]: "

if errorlevel 2 goto TXT_MODE_CONFIG

:DIRECT_MODE_CONFIG
echo.
echo !ca![1]!reset! Speak aloud (Speakers)
echo !ca![2]!reset! Save to output.wav
choice /c 12 /n /m "Choose output mode [1-2]: "
set "out_mode=!errorlevel!"

:DIRECT_LOOP
echo.
echo !cb!--- Direct Input Mode [!tts_voice!] (Press Enter on blank line to exit) ---!reset!
set "tts_text="
set /p "tts_text=Text: "
if "!tts_text!"=="" goto MENU

if "!out_mode!"=="2" (
    set /p "name=filename: "
    !SWIFT_PATH! -n "!tts_voice!" "!tts_text!" -o "%~dp0output-!name!.wav"
    echo !ca!Saved to output.wav!reset!
) else (
    !SWIFT_PATH! -n "!tts_voice!" "!tts_text!"
)
goto DIRECT_LOOP

:TXT_MODE_CONFIG
echo.
echo !ca![1]!reset! Speak aloud (Speakers)
echo !ca![2]!reset! Save to output.wav
choice /c 12 /n /m "Choose output mode [1-2]: "
set "out_mode=!errorlevel!"

:TXT_LOOP
echo.
echo !cb!--- .txt File Mode [!tts_voice!] (Type 'exit' to return to menu) ---!reset!
set "txt_file=input.txt"
set /p "txt_file=Enter .txt filename [Default: input.txt]: "
if /i "!txt_file!"=="exit" goto MENU

if not exist "%~dp0!txt_file!" (
    echo !cc!Error: !txt_file! not found in %~dp0!reset!
    goto TXT_LOOP
)

if "!out_mode!"=="2" (
    set /p "name=filename: "
    !SWIFT_PATH! -n "!tts_voice!" -f "%~dp0!txt_file!" -o "%~dp0output-!name!.wav"
    echo !ca!Saved to output.wav!reset!
) else (
    !SWIFT_PATH! -n "!tts_voice!" -f "%~dp0!txt_file!"
)
goto TXT_LOOP

:server
cls
echo !cb!==========================================!reset!
echo !cf!      STARTING NODE.JS TTS WEB SERVER!reset!
echo !cb!==========================================!reset!
echo.

REM 1. Node.js 설치 여부 확인
where node >nul 2>&1
if errorlevel 1 (
    echo !cc!ERROR: Node.js is not installed or not in PATH.!reset!
    echo Please install Node.js from https://nodejs.org
    pause
    goto MENU
)

REM 2. server.js 존재 여부 확인
if not exist "%~dp0server.js" (
    echo !cc!ERROR: server.js not found in %~dp0!reset!
    echo Please place server.js in the same folder as this batch file.
    pause
    goto MENU
)

REM 3. express 모듈이 없으면 자동으로 package.json 생성 및 설치 (괄호 제거)
if not exist "%~dp0node_modules\express" (
    echo !ce!Installing required Node.js package: express...!reset!
    if not exist "%~dp0package.json" call npm init -y >nul
    call npm install express
)

REM 4. 배치 파일에서 찾은 swift.exe 경로를 환경 변수로 전달 (큰따옴표 제거)
set "SWIFT_BIN=!SWIFT_PATH:"=!"

echo !ca!Swift Path:!reset! !SWIFT_BIN!
echo !ca!Server URL:!reset! http://localhost:3000/tts?voice=Allison^&text=Hello
echo !ce!Press Ctrl+C to stop the server and return to menu.!reset!
echo.

node "%~dp0server.js"

echo.
pause
goto MENU

:EXIT
exit /b 0
