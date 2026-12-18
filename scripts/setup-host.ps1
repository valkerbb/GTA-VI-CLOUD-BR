[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$logDir = Join-Path $env:ProgramData "CloudGamingBR"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir ("install-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")
$transcriptStarted = $false
$failures = [System.Collections.Generic.List[string]]::new()

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $line = "[{0}] [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Write-Host $line
}

function Test-WinGetPackage {
    param([string]$Id)
    $output = & winget.exe list --id $Id --exact --accept-source-agreements --disable-interactivity 2>&1 | Out-String
    $code = $LASTEXITCODE
    Write-Log ("Verificação de {0}: exit={1}; saída={2}" -f $Id, $code, ($output.Trim() -replace "\s+", " "))
    return ($code -eq 0 -and $output.IndexOf($Id, [StringComparison]::OrdinalIgnoreCase) -ge 0)
}

try {
    Start-Transcript -Path $log -Force | Out-Null
    $transcriptStarted = $true
    Write-Log "Iniciando preparação CLOUD GAMING BR."

    if (-not [Environment]::Is64BitOperatingSystem) {
        throw "Este instalador exige Windows 64-bit."
    }
    if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        throw "WinGet não foi encontrado. Instale/atualize o App Installer da Microsoft e tente novamente."
    }

    $packages = @(
        @{ Id = "LizardByte.Sunshine"; Name = "Sunshine" },
        @{ Id = "Tailscale.Tailscale"; Name = "Tailscale" },
        @{ Id = "SuperTuxKart.SuperTuxKart"; Name = "SuperTuxKart" },
        @{ Id = "SuperTux.SuperTux"; Name = "SuperTux" }
    )

    foreach ($pkg in $packages) {
        Write-Log ("Processando {0} ({1})" -f $pkg.Name, $pkg.Id)
        try {
            if (Test-WinGetPackage -Id $pkg.Id) {
                Write-Log ("{0} já está instalado; instalação ignorada." -f $pkg.Name) "OK"
                continue
            }

            & winget.exe install --id $pkg.Id --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
            $installCode = $LASTEXITCODE
            if ($installCode -ne 0) {
                Write-Log ("WinGet retornou código {0} para {1}; será feita a verificação final." -f $installCode, $pkg.Name) "WARN"
            }

            Start-Sleep -Seconds 2
            if (Test-WinGetPackage -Id $pkg.Id) {
                Write-Log ("Instalação confirmada: {0}" -f $pkg.Name) "OK"
            } else {
                throw ("O pacote {0} não apareceu na verificação do WinGet." -f $pkg.Id)
            }
        }
        catch {
            $message = "{0}: {1}" -f $pkg.Name, $_.Exception.Message
            $failures.Add($message)
            Write-Log $message "ERRO"
        }
    }

    Write-Log "Verificando sistema e adaptador gráfico."
    Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture | Format-Table -AutoSize
    $gpu = @(Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion)
    $gpu | Format-Table -AutoSize
    if ($gpu.Count -eq 0) {
        $failures.Add("Nenhum adaptador gráfico foi detectado.")
        Write-Log "Nenhum adaptador gráfico foi detectado." "ERRO"
    }

    Write-Log "Log completo: $log"
    Write-Log "Abra https://localhost:47990 para concluir a configuração do Sunshine."
    Write-Log "Entre no Tailscale no Windows e no Android; não exponha as portas do Sunshine diretamente à internet."

    if ($failures.Count -gt 0) {
        Write-Log ("Finalizado com {0} problema(s): {1}" -f $failures.Count, ($failures -join " | ")) "ERRO"
        exit 1
    }

    Write-Log "Todos os quatro pacotes foram encontrados na verificação final." "OK"
}
catch {
    Write-Log $_.Exception.Message "FATAL"
    Write-Log ("Log: {0}" -f $log) "INFO"
    exit 1
}
finally {
    if ($transcriptStarted) {
        try { Stop-Transcript | Out-Null } catch {}
    }
}
