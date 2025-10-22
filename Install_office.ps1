# =====================================================================
# Script : Install-Office-Visio.ps1
# Objectif : Installation silencieuse de Microsoft Office + Visio
# =====================================================================

# Activation du mode silencieux et gestion des erreurs
$ErrorActionPreference = "Stop"
Start-Transcript -Path "$env:SystemRoot\Temp\OfficeInstall.log" -Append

# Definition des chemins d installation
$OfficeSetupPath = "C:\Windows\Setup\CustomFiles\office2016\setup.exe"
$VisioSetupPath  = "C:\Windows\Setup\CustomFiles\visio2016\setup.exe"

$OfficeMSP = "C:\Windows\Setup\CustomFiles\office2016\updates\Standard.WW.MSP"
$VisioMSP  = "C:\Windows\Setup\CustomFiles\visio2016\updates\VisPro.WW.MSP"

# Verification des fichiers
if (!(Test-Path $OfficeSetupPath)) { Write-Error "setup.exe Office introuvable a $OfficeSetupPath"; exit 1 }
if (!(Test-Path $OfficeMSP)) { Write-Error "fichier MSP introuvable a $OfficeMSP"; exit 1 }

Write-Host "Installation de Microsoft Office en cours..."
Start-Process -FilePath $OfficeSetupPath -ArgumentList "/adminfile `"$OfficeMSP`"" -Wait -NoNewWindow

if (!(Test-Path $VisioSetupPath)) { Write-Warning "setup.exe Visio introuvable, installation sautee." }
elseif (!(Test-Path $VisioMSP)) { Write-Warning "fichier MSP Visio manquant, installation sautee." }
else {
    Write-Host "Installation de Microsoft Visio en cours..."
    Start-Process -FilePath $VisioSetupPath -ArgumentList "/adminfile `"$VisioMSP`"" -Wait -NoNewWindow
}

Write-Host "Nettoyage..."
Stop-Transcript
Write-Host "Installation OK."
exit 0
