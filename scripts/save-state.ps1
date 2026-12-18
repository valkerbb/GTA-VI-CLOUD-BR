[CmdletBinding()]
param(
    [string]$PersistRoot = (Join-Path $env:RUNNER_TEMP "cloudgaming-persist")
)

$ErrorActionPreference = "Continue"
$gamesRoot = Join-Path $PersistRoot "games"
$logsRoot = Join-Path $PersistRoot "logs"
New-Item -ItemType Directory -Force -Path $gamesRoot, $logsRoot | Out-Null

function Save-Folder {
    param([string]$Source, [string]$Name)
    if (-not (Test-Path $Source)) {
        Write-Host "Sem dados para salvar: $Source"
        return
    }
    $destination = Join-Path $gamesRoot $Name
    New-Item -ItemType Directory -Force -Path $destination | Out-Null
    Copy-Item -Path (Join-Path $Source "*") -Destination $destination -Recurse -Force
    Write-Host "Salvo: $Name"
}

$roaming = $env:APPDATA
$local = $env:LOCALAPPDATA
$docs = [Environment]::GetFolderPath("MyDocuments")

Save-Folder (Join-Path $roaming "supertuxkart") "supertuxkart-roaming"
Save-Folder (Join-Path $roaming "SuperTuxKart") "SuperTuxKart-roaming"
Save-Folder (Join-Path $local "supertuxkart") "supertuxkart-local"
Save-Folder (Join-Path $local "SuperTuxKart") "SuperTuxKart-local"
Save-Folder (Join-Path $roaming "SuperTux") "SuperTux-roaming"
Save-Folder (Join-Path $local "SuperTux") "SuperTux-local"
Save-Folder (Join-Path $docs "SuperTuxKart") "SuperTuxKart-documents"

$logDir = Join-Path $env:ProgramData "CloudGamingBR"
if (Test-Path $logDir) {
    Get-ChildItem $logDir -File -Filter "*.log" -ErrorAction SilentlyContinue |
        ForEach-Object { Copy-Item $_.FullName -Destination $logsRoot -Force }
}

$diagnostics = Join-Path $PersistRoot "session-summary.txt"
@(
    "CLOUD GAMING BR - resumo da sessão"
    "Data: $(Get-Date -Format o)"
    "Computador: $env:COMPUTERNAME"
    "Windows: $((Get-CimInstance Win32_OperatingSystem).Caption)"
    "GPU:"
    (Get-CimInstance Win32_VideoController | ForEach-Object { " - $($_.Name) | $($_.DriverVersion)" })
    ""
    "Dados persistidos: perfis e arquivos de usuário dos jogos, logs e resumo."
    "Credenciais e estado privado do Tailscale não são copiados."
) | Set-Content -Path $diagnostics -Encoding UTF8

Write-Host "Salvamento concluído em: $PersistRoot"
Get-ChildItem $PersistRoot -Recurse -File -ErrorAction SilentlyContinue |
    Measure-Object -Property Length -Sum |
    ForEach-Object { Write-Host ("Arquivos: {0}; tamanho: {1:N0} bytes" -f $_.Count, $_.Sum) }
