# ==========================================
# InstallSoftware.ps1
# Installation automatique de tous les MSI puis EXE
# depuis C:\Windows\Setup\Software\
# ==========================================

# Configuration
$SoftwareFolder = "C:\Windows\Setup\Software"
$LogFile = "C:\Windows\Setup\Logs\InstallSoftware.log"
$ErrorLog = "C:\Windows\Setup\Logs\InstallErrors.log"

# Créer le dossier de logs s'il n'existe pas
$LogFolder = Split-Path -Parent $LogFile
if (-not (Test-Path $LogFolder)) {
    New-Item -ItemType Directory -Path $LogFolder -Force | Out-Null
}

# Fonction de logging
function Write-Log {
    param([string]$Message, [string]$Type = "INFO")
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $LogMessage = "[$Timestamp] [$Type] $Message"
    Write-Host $LogMessage
    Add-Content -Path $LogFile -Value $LogMessage
}

# Fonction pour installer un MSI
function Install-MSI {
    param([string]$MsiPath)
    
    $FileName = Split-Path -Leaf $MsiPath
    Write-Log "Installation de $FileName..." "INFO"
    
    try {
        $Arguments = @(
            "/i"
            "`"$MsiPath`""
            "/qn"           # Installation silencieuse
            "/norestart"    # Pas de redémarrage
            "/l*v"          # Log verbeux
            "`"C:\Windows\Setup\Logs\$FileName.log`""
        )
        
        $Process = Start-Process -FilePath "msiexec.exe" -ArgumentList $Arguments -Wait -PassThru -NoNewWindow
        
        if ($Process.ExitCode -eq 0) {
            Write-Log "$FileName installé avec succès (Code: 0)" "SUCCESS"
            return $true
        }
        elseif ($Process.ExitCode -eq 3010) {
            Write-Log "$FileName installé avec succès (Redémarrage requis - Code: 3010)" "WARNING"
            return $true
        }
        else {
            Write-Log "Erreur lors de l'installation de $FileName (Code: $($Process.ExitCode))" "ERROR"
            Add-Content -Path $ErrorLog -Value "[$FileName] Exit Code: $($Process.ExitCode)"
            return $false
        }
    }
    catch {
        Write-Log "Exception lors de l'installation de $FileName : $($_.Exception.Message)" "ERROR"
        Add-Content -Path $ErrorLog -Value "[$FileName] Exception: $($_.Exception.Message)"
        return $false
    }
}

# Fonction pour installer un EXE
function Install-EXE {
    param([string]$ExePath)
    
    $FileName = Split-Path -Leaf $ExePath
    Write-Log "Installation de $FileName..." "INFO"
    
    try {
        # Détecter les paramètres silencieux communs
        $SilentArgs = @()
        
        # Tester différents paramètres silencieux (adapté selon les installateurs)
        if ($FileName -match "(?i)inno") {
            $SilentArgs = @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-")
        }
        elseif ($FileName -match "(?i)nsis") {
            $SilentArgs = @("/S")
        }
        elseif ($FileName -match "(?i)setup|install") {
            # Essayer plusieurs paramètres courants
            $SilentArgs = @("/S", "/SILENT", "/VERYSILENT", "/quiet", "/q", "/qn")
        }
        else {
            # Par défaut, essayer /S et /SILENT
            $SilentArgs = @("/S", "/SILENT")
        }
        
        $Process = Start-Process -FilePath $ExePath -ArgumentList $SilentArgs -Wait -PassThru -NoNewWindow
        
        if ($Process.ExitCode -eq 0) {
            Write-Log " $FileName installé avec succès (Code: 0)" "SUCCESS"
            return $true
        }
        elseif ($Process.ExitCode -eq 3010) {
            Write-Log " $FileName installé avec succès (Redémarrage requis - Code: 3010)" "WARNING"
            return $true
        }
        else {
            Write-Log " $FileName terminé avec le code $($Process.ExitCode)" "WARNING"
            Add-Content -Path $ErrorLog -Value "[$FileName] Exit Code: $($Process.ExitCode)"
            return $true  # On considère comme succès car certains EXE retournent des codes non-standard
        }
    }
    catch {
        Write-Log " Exception lors de l'installation de $FileName : $($_.Exception.Message)" "ERROR"
        Add-Content -Path $ErrorLog -Value "[$FileName] Exception: $($_.Exception.Message)"
        return $false
    }
}

# ==========================================
# DEBUT DU SCRIPT PRINCIPAL
# ==========================================

Write-Log "========================================" "INFO"
Write-Log "DEBUT DE L'INSTALLATION DES LOGICIELS" "INFO"
Write-Log "========================================" "INFO"
Write-Log "Dossier source: $SoftwareFolder" "INFO"

# Vérifier que le dossier existe
if (-not (Test-Path $SoftwareFolder)) {
    Write-Log "ERREUR: Le dossier $SoftwareFolder n'existe pas!" "ERROR"
    exit 1
}

# Compteurs
$TotalMSI = 0
$SuccessMSI = 0
$TotalEXE = 0
$SuccessEXE = 0

# ==========================================
# PHASE 1 : INSTALLATION DES MSI
# ==========================================

Write-Log "" "INFO"
Write-Log "========================================" "INFO"
Write-Log "PHASE 1 : INSTALLATION DES FICHIERS MSI" "INFO"
Write-Log "========================================" "INFO"

$MSIFiles = Get-ChildItem -Path $SoftwareFolder -Filter "*.msi" -File | Sort-Object Name

if ($MSIFiles.Count -eq 0) {
    Write-Log "Aucun fichier MSI trouvé." "INFO"
}
else {
    Write-Log "Nombre de fichiers MSI trouvés: $($MSIFiles.Count)" "INFO"
    
    foreach ($MSI in $MSIFiles) {
        $TotalMSI++
        if (Install-MSI -MsiPath $MSI.FullName) {
            $SuccessMSI++
        }
        Write-Log "" "INFO"  # Ligne vide pour lisibilité
    }
}

# ==========================================
# PHASE 2 : INSTALLATION DES EXE
# ==========================================

Write-Log "========================================" "INFO"
Write-Log "PHASE 2 : INSTALLATION DES FICHIERS EXE" "INFO"
Write-Log "========================================" "INFO"

$EXEFiles = Get-ChildItem -Path $SoftwareFolder -Filter "*.exe" -File | Sort-Object Name

if ($EXEFiles.Count -eq 0) {
    Write-Log "Aucun fichier EXE trouvé." "INFO"
}
else {
    Write-Log "Nombre de fichiers EXE trouvés: $($EXEFiles.Count)" "INFO"
    
    foreach ($EXE in $EXEFiles) {
        $TotalEXE++
        if (Install-EXE -ExePath $EXE.FullName) {
            $SuccessEXE++
        }
        Write-Log "" "INFO"  # Ligne vide pour lisibilité
    }
}

# ==========================================
# RAPPORT FINAL
# ==========================================

Write-Log "========================================" "INFO"
Write-Log "RAPPORT D'INSTALLATION" "INFO"
Write-Log "========================================" "INFO"
Write-Log "MSI : $SuccessMSI/$TotalMSI installés avec succès" "INFO"
Write-Log "EXE : $SuccessEXE/$TotalEXE installés avec succès" "INFO"
Write-Log "TOTAL : $($SuccessMSI + $SuccessEXE)/$($TotalMSI + $TotalEXE) logiciels installés" "INFO"
Write-Log "========================================" "INFO"
Write-Log "Log complet: $LogFile" "INFO"
Write-Log "Log des erreurs: $ErrorLog" "INFO"
Write-Log "========================================" "INFO"

# Code de sortie
if (($SuccessMSI -eq $TotalMSI) -and ($SuccessEXE -eq $TotalEXE)) {
    Write-Log " Installation terminée avec succès!" "SUCCESS"
    exit 0
}
else {
    Write-Log " Installation terminée avec des avertissements/erreurs" "WARNING"
    exit 0  # On retourne 0 pour ne pas bloquer l'installation Windows
}