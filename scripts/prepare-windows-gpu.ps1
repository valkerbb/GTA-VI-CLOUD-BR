# GTA VI CLOUD BR - Windows GPU host preparation
$ErrorActionPreference = "Stop"

Write-Host "=== GTA VI CLOUD BR: Windows GPU host check ===" -ForegroundColor Cyan
if (-not [Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT) {
  throw "Este script precisa ser executado no Windows."
}

$gpu = Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion, AdapterRAM
if (-not $gpu) { throw "Nenhum adaptador de vídeo foi detectado." }
$gpu | Format-Table -AutoSize

$encoder = Get-Command winget -ErrorAction SilentlyContinue
if (-not $encoder) {
  throw "winget não encontrado. Atualize/instale o App Installer da Microsoft e execute novamente."
}

$installed = winget list --id LizardByte.Sunshine --exact 2>$null
if ($LASTEXITCODE -ne 0 -or ($installed -notmatch "Sunshine")) {
  Write-Host "Instalando Sunshine..." -ForegroundColor Yellow
  winget install --id LizardByte.Sunshine --exact --silent --accept-package-agreements --accept-source-agreements
} else {
  Write-Host "Sunshine já está instalado."
}

Write-Host ""
Write-Host "Verificação concluída. Abra Sunshine localmente, defina uma senha de administrador forte e pareie o Moonlight." -ForegroundColor Green
Write-Host "Não exponha a interface administrativa nem portas de acesso remoto diretamente à internet."
Write-Host "Use uma VPN privada e confirme que o driver da GPU oferece codificação de vídeo por hardware."
