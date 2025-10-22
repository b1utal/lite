@echo off
REM =====================================================================
REM Script : SetupComplete.cmd
REM Emplacement : C:\Windows\Setup\Scripts\SetupComplete.cmd
REM Execution : Automatique apres l'installation Windows
REM =====================================================================

echo [%date% %time%] SetupComplete.cmd started >> C:\Windows\Temp\SetupComplete.log
REM Creation de la tache de premiere connexion
echo [%date% %time%] Creating first logon task... >> C:\Windows\Temp\SetupComplete.log
powershell.exe -ExecutionPolicy Bypass -NoProfile -File "C:\Windows\Setup\Scripts\CreateFirstLogonTask.ps1" >> C:\Windows\Temp\SetupComplete.log 2>&1

REM Installation d'Office
echo [%date% %time%] Starting Office installation... >> C:\Windows\Temp\SetupComplete.log
powershell.exe -ExecutionPolicy Bypass -NoProfile -File "C:\Windows\Setup\Scripts\Install_office.ps1" >> C:\Windows\Temp\SetupComplete.log 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [%date% %time%] Office installation failed with code %ERRORLEVEL% >> C:\Windows\Temp\SetupComplete.log
) else (
    echo [%date% %time%] Office installation completed >> C:\Windows\Temp\SetupComplete.log
)

REM Configuration CIS Level 1
echo [%date% %time%] Starting CIS L1 configuration... >> C:\Windows\Temp\SetupComplete.log
powershell.exe -ExecutionPolicy Bypass -NoProfile -File "C:\Windows\Setup\Scripts\CIS_Windows_11_Services_L1.ps1" >> C:\Windows\Temp\SetupComplete.log 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [%date% %time%] CIS L1 failed with code %ERRORLEVEL% >> C:\Windows\Temp\SetupComplete.log
) else (
    echo [%date% %time%] CIS L1 completed >> C:\Windows\Temp\SetupComplete.log
)

REM Configuration CIS Level 2
echo [%date% %time%] Starting CIS L2 configuration... >> C:\Windows\Temp\SetupComplete.log
powershell.exe -ExecutionPolicy Bypass -NoProfile -File "C:\Windows\Setup\Scripts\CIS_Windows_11_Services_L2.ps1" >> C:\Windows\Temp\SetupComplete.log 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [%date% %time%] CIS L2 failed with code %ERRORLEVEL% >> C:\Windows\Temp\SetupComplete.log
) else (
    echo [%date% %time%] CIS L2 completed >> C:\Windows\Temp\SetupComplete.log
)

REM Installation des logiciels
echo [%date% %time%] Starting software installation... >> C:\Windows\Temp\SetupComplete.log
powershell.exe -ExecutionPolicy Bypass -NoProfile -File "C:\Windows\Setup\Scripts\InstallSoftware.ps1" >> C:\Windows\Temp\SetupComplete.log 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [%date% %time%] Software installation failed with code %ERRORLEVEL% >> C:\Windows\Temp\SetupComplete.log
) else (
    echo [%date% %time%] Software installation completed >> C:\Windows\Temp\SetupComplete.log
)

echo ========================================
echo Renaming computer to UC@MAC format
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
"$ethernetAdapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and ($_.InterfaceDescription -like '*Ethernet*' -or $_.InterfaceDescription -like '*Gigabit*' -or $_.Name -like 'Ethernet*') } | Select-Object -First 1; ^
if ($ethernetAdapter) { ^
    $macAddress = $ethernetAdapter.MacAddress -replace '[:-]', ''; ^
    $newName = \"UC$macAddress\"; ^
    Write-Host \"Renaming computer to: $newName\"; ^
    Rename-Computer -NewName $newName -Force; ^
} else { ^
    Write-Host \"[WARNING] No Ethernet adapter found, using fallback name\"; ^
    $fallbackName = \"UC\" + (Get-Random -Minimum 100000 -Maximum 999999); ^
    Rename-Computer -NewName $fallbackName -Force; ^
}" >> C:\Windows\Temp\post-install.log 2>&1

echo Computer renamed successfully

echo [%date% %time%] SetupComplete.cmd finished >> C:\Windows\Temp\SetupComplete.log
exit 0