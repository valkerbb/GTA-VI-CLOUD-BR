[CmdletBinding()]
param(
    [string]$PersistRoot = (Join-Path $env:RUNNER_TEMP "cloudgaming-persist")
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$logDir = Join-Path $env:ProgramData "CloudGamingBR"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path $PersistRoot | Out-Null
$log = Join-Path $logDir ("install-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")
$failures = [System.Collections.Generic.List[string]]::new()
$transcriptStarted = $false

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    Write-Host ("[{0}] [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message)
}

function Test-WinGetPackage {
    param([string]$Id)
    $output = & winget.exe list --id $Id --exact --accept-source-agreements --disable-interactivity 2>&1 | Out-String
    $code = $LASTEXITCODE
    Write-Log ("Verificação {0}: exit={1}; {2}" -f $Id, $code, ($output.Trim() -replace "\s+", " "))
    return ($code -eq 0 -and $output.IndexOf($Id, [StringComparison]::OrdinalIgnoreCase) -ge 0)
}

function Restore-GameFolder {
    param([string]$SavedName, [string]$Destination)
    $source = Join-Path (Join-Path $PersistRoot "games") $SavedName
    if (Test-Path $source) {
        New-Item -ItemType Directory -Force -Path $Destination | Out-Null
        Copy-Item -Path (Join-Path $source "*") -Destination $Destination -Recurse -Force
        Write-Log "Dados restaurados: $SavedName -> $Destination" "OK"
    }
}

try {
    Start-Transcript -Path $log -Force | Out-Null
    $transcriptStarted = $true
    Write-Log "Preparando CLOUD GAMING BR."
    Write-Log "Pasta persistente: $PersistRoot"

    if (-not [Environment]::Is64BitOperatingSystem) {
        throw "Este instalador exige Windows 64-bit."
    }
    if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        throw "WinGet não encontrado. O Windows precisa ter o App Installer da Microsoft."
    }

    $packages = @(
        @{ Id = "LizardByte.Sunshine"; Name = "Sunshine" },
        @{ Id = "Tailscale.Tailscale"; Name = "Tailscale" },
        @{ Id = "SuperTuxKart.SuperTuxKart"; Name = "SuperTuxKart" },
        @{ Id = "SuperTux.SuperTux"; Name = "SuperTux" }
    )

    foreach ($pkg in $packages) {
        Write-Log "Processando $($pkg.Name) ($($pkg.Id))"
        try {
            if (Test-WinGetPackage -Id $pkg.Id) {
                Write-Log "$($pkg.Name) já está instalado." "OK"
                continue
            }
            & winget.exe install --id $pkg.Id --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
            $installCode = $LASTEXITCODE
            if ($installCode -ne 0) {
                Write-Log "WinGet retornou $installCode para $($pkg.Name); verificando instalação." "WARN"
            }
            Start-Sleep -Seconds 3
            if (-not (Test-WinGetPackage -Id $pkg.Id)) {
                throw "Não foi possível confirmar a instalação do pacote $($pkg.Id)."
            }
            Write-Log "Instalação confirmada: $($pkg.Name)" "OK"
        } catch {
            $failures.Add("$($pkg.Name): $($_.Exception.Message)")
            Write-Log "$($pkg.Name): $($_.Exception.Message)" "ERRO"
        }
    }

    # Restaura apenas dados de jogos e preferências; não restaura credenciais,
    # chaves privadas ou estado de autenticação do Tailscale.
    $roaming = $env:APPDATA
    $local = $env:LOCALAPPDATA
    $docs = [Environment]::GetFolderPath("MyDocuments")
    Restore-GameFolder "supertuxkart-roaming" (Join-Path $roaming "supertuxkart")
    Restore-GameFolder "SuperTuxKart-roaming" (Join-Path $roaming "SuperTuxKart")
    Restore-GameFolder "supertuxkart-local" (Join-Path $local "supertuxkart")
    Restore-GameFolder "SuperTuxKart-local" (Join-Path $local "SuperTuxKart")
    Restore-GameFolder "SuperTux-roaming" (Join-Path $roaming "SuperTux")
    Restore-GameFolder "SuperTux-local" (Join-Path $local "SuperTux")
    Restore-GameFolder "SuperTuxKart-documents" (Join-Path $docs "SuperTuxKart")

    Write-Log "=== Sistema ==="
    Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture | Format-Table -AutoSize
    $gpu = @(Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion)
    $gpu | Format-Table -AutoSize
    if ($gpu.Count -eq 0) { $failures.Add("Nenhum adaptador gráfico foi detectado.") }

    Write-Log "Sunshine: https://localhost:47990"
    Write-Log "O Tailscale precisa estar autenticado no dispositivo para formar a rede privada."
    if ($failures.Count -gt 0) {
        throw ("Instalação incompleta: " + ($failures -join " | "))
    }
    Write-Log "Todos os quatro pacotes foram verificados. Preparação concluída." "OK"
} catch {
    Write-Log $_.Exception.Message "FATAL"
    throw
} finally {
    if ($transcriptStarted) {
        try { Stop-Transcript | Out-Null } catch {}
    }
}
