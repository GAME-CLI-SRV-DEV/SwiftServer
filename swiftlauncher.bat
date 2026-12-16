@echo off
setlocal Enabledelayedexpansion
chcp 65001
cls
title Cepstral Swift Via Command / Windows Server
for /F %%a in ('echo prompt $E ^| cmd') do set "esc=%%a"
echo Cepstral Launcher For Windows
echo loading Color Support

echo Loading Cepstral...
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


