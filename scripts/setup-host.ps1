$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

Write-Host "=== CLOUD GAMING BR: preparação do host ===" -ForegroundColor Cyan
if (-not [Environment]::Is64BitOperatingSystem) { throw "Este instalador exige Windows 64-bit." }
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
  throw "WinGet não foi encontrado. Instale/atualize App Installer pela Microsoft Store e execute novamente."
}

$logDir = Join-Path $env:ProgramData "CloudGamingBR"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir ("install-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")
Start-Transcript -Path $log -Force | Out-Null

$packages = @(
  @{ Id = "LizardByte.Sunshine"; Name = "Sunshine" },
  @{ Id = "Tailscale.Tailscale"; Name = "Tailscale" },
  @{ Id = "SuperTuxKart.SuperTuxKart"; Name = "SuperTuxKart" },
  @{ Id = "SuperTux.SuperTux"; Name = "SuperTux" }
)

$failed = @()
foreach ($pkg in $packages) {
  Write-Host "`n--- Instalando $($pkg.Name) [$($pkg.Id)] ---" -ForegroundColor Yellow
  & winget install --id $pkg.Id --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "Falha na instalação de $($pkg.Name). Código: $LASTEXITCODE"
    $failed += $pkg.Name
  } else {
    Write-Host "Comando de instalação concluído: $($pkg.Name)" -ForegroundColor Green
  }
}

Write-Host "`n=== Verificação ===" -ForegroundColor Cyan
& winget list --id LizardByte.Sunshine --exact
& winget list --id Tailscale.Tailscale --exact
& winget list --id SuperTuxKart.SuperTuxKart --exact
& winget list --id SuperTux.SuperTux --exact

$gpu = Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion
Write-Host "`nGPU detectada:"
$gpu | Format-Table -AutoSize

Write-Host "`nAbra o Tailscale e faça login. Depois abra https://localhost:47990 para configurar Sunshine."
Write-Host "Log salvo em: $log"
if ($failed.Count -gt 0) {
  Write-Warning ("Instalações que precisam de atenção: " + ($failed -join ", "))
  Stop-Transcript | Out-Null
  exit 1
}
Stop-Transcript | Out-Null
Write-Host "Instalação finalizada sem erros reportados pelo WinGet." -ForegroundColor Green
