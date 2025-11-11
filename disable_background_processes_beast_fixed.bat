@echo off
title 🧠 DISABLING BACKGROUND PROCESSES - BEAST MODE
color 0C

:: --- Admin check
net session >nul 2>&1 || (echo ❌ Please run as Administrator! & pause & exit)

echo ===============================================
echo 🧠  BEAST MODE - BACKGROUND PROCESSES CLEANUP
echo ===============================================
timeout /t 1 >nul

:: --- Disable telemetry and diagnostics
echo [1/10] Disabling telemetry and diagnostics...
sc stop DiagTrack >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1
sc stop dmwappushservice >nul 2>&1
sc config dmwappushservice start= disabled >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul

:: --- Disable background apps
echo [2/10] Turning off all background apps...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 0 /f >nul

:: --- Disable Xbox + Game Bar
echo [3/10] Removing Xbox and Game Bar services...
for %%S in (XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc) do (
    sc stop %%S >nul 2>&1
    sc config %%S start= disabled >nul 2>&1
)
reg add "HKCU\Software\Microsoft\GameBar" /v ShowStartupPanel /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\GameBar" /v AllowAutoGameMode /t REG_DWORD /d 1 /f >nul

:: --- Disable Windows Search indexing
echo [4/10] Disabling search indexing (for gaming)...
sc stop WSearch >nul 2>&1
sc config WSearch start= disabled >nul 2>&1

:: --- Disable Windows Updates
echo [5/10] Turning off automatic Windows updates...
for %%S in (wuauserv UsoSvc WaaSMedicSvc) do (
    sc stop %%S >nul 2>&1
    sc config %%S start= disabled >nul 2>&1
)

:: --- Disable OneDrive
echo [6/10] Disabling OneDrive sync engine...
taskkill /f /im OneDrive.exe >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSyncNGSC /t REG_DWORD /d 1 /f >nul

:: --- Disable telemetry scheduled tasks
echo [7/10] Cleaning telemetry and tracking tasks...
for %%T in (
    "Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "Microsoft\Windows\Autochk\Proxy"
    "Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem"
) do schtasks /Change /TN %%T /Disable >nul 2>&1

:: --- Disable Remote Registry and Remote Assistance
echo [8/10] Locking remote access and assistance...
sc stop RemoteRegistry >nul 2>&1
sc config RemoteRegistry start= disabled >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance" /v fAllowToGetHelp /t REG_DWORD /d 0 /f >nul

:: --- Disable Cortana & Search background
echo [9/10] Removing Cortana and background search...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f >nul
taskkill /f /im SearchApp.exe >nul 2>&1
taskkill /f /im SearchHost.exe >nul 2>&1

:: --- Disable tips and ads
echo [10/10] Disabling all system tips and ads...
for %%K in (
    "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
) do (
    reg add %%K /v SubscribedContent-310093Enabled /t REG_DWORD /d 0 /f >nul
    reg add %%K /v SubscribedContent-338387Enabled /t REG_DWORD /d 0 /f >nul
    reg add %%K /v SubscribedContent-338388Enabled /t REG_DWORD /d 0 /f >nul
)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v ToastEnabled /t REG_DWORD /d 0 /f >nul

:: --- Boost CPU power
echo [⚡] Boosting CPU and power performance...
powercfg -setactive SCHEME_MIN >nul
powercfg -setacvalueindex SCHEME_MIN SUB_PROCESSOR PERFBOOSTMODE 2 >nul
powercfg -setacvalueindex SCHEME_MIN SUB_PROCESSOR PERFBOOSTPOL 100 >nul

echo.
echo ===============================================
echo ✅ ALL BACKGROUND PROCESSES DISABLED
echo 🚀 MAX PERFORMANCE MODE ENABLED
echo 🧠 No telemetry, no Xbox, no Cortana, no indexing
echo ⚡ CPU tuned for real-time gaming response
echo ===============================================
pause
exit
