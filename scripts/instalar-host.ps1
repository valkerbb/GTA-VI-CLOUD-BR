# GTA VI CLOUD BR - instalador unico do host Windows
# Execute no Windows 10/11 x64 em PowerShell como Administrador.
# Este script configura um Windows EXISTENTE; nao provisiona VM nem fornece GPU.
$ErrorActionPreference = "Stop"
$LogDir = Join-Path $env:ProgramData "GTA-VI-CLOUD-BR"
$LogFile = Join-Path $LogDir "instalacao.log"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
Start-Transcript -Path $LogFile -Append | Out-Null

function Write-Step([string]$Message) {
  Write-Host ""
  Write-Host "==> $Message" -ForegroundColor Cyan
}
function Test-Admin {
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = [Security.Principal.WindowsPrincipal]::new($identity)
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Install-WingetPackage([string]$Id, [string]$Name) {
  Write-Step "Instalando/verificando $Name"
  & winget install --id $Id --exact --silent --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "winget retornou codigo $LASTEXITCODE para $Name. Confira a instalacao manualmente."
    return $false
  }
  return $true
}

try {
  Clear-Host
  Write-Host "GTA VI CLOUD BR - PREPARACAO AUTOMATICA DO HOST" -ForegroundColor Green
  Write-Host "Configura um Windows existente. Nao cria VM, nao aluga GPU e nao instala o jogo."

  if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw "Execute em Windows 10/11, nao no Android/Termux."
  }
  if (-not (Test-Admin)) {
    throw "Abra o PowerShell como Administrador e execute novamente."
  }
  $os = Get-CimInstance Win32_OperatingSystem
  if ($os.OSArchitecture -notmatch "64") {
    throw "Este instalador requer Windows de 64 bits."
  }
  Write-Host "Sistema: $($os.Caption) | versao $($os.Version) | $($os.OSArchitecture)"

  Write-Step "Detectando adaptadores graficos"
  $gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name })
  if ($gpus.Count -eq 0) {
    throw "Nenhum adaptador grafico foi listado pelo Windows."
  }
  $gpus | Select-Object Name, Status, DriverVersion, VideoModeDescription,
    @{Name="VRAM_Reportada_GB";Expression={ if ($_.AdapterRAM) { [math]::Round($_.AdapterRAM / 1GB, 2) } else { "Nao informada" } }},
    PNPDeviceID | Format-List

  $basic = @($gpus | Where-Object { $_.Name -match "Microsoft Basic Display|Basic Display Adapter" })
  $virtual = @($gpus | Where-Object { $_.Name -match "Virtual|Remote|Indirect|Basic Render|DisplayLink" })
  if ($basic.Count -gt 0) {
    Write-Warning "Ha adaptador com driver basico. Instale o driver oficial antes de avaliar desempenho."
  }
  if ($virtual.Count -gt 0) {
    Write-Warning "Algum adaptador parece virtual/remoto. A presenca dele nao comprova GPU fisica ou aceleracao 3D."
  }
  Write-Host "IMPORTANTE: nome detectado e VRAM reportada nao comprovam desempenho para jogos."
  Write-Host "Para confirmar aceleracao real, e necessario validar o driver, DirectX e encoder no host."

  Write-Step "Verificando Windows Package Manager"
  if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw "winget nao encontrado. Atualize o App Installer e rode este script novamente."
  }

  $sunshineOk = Install-WingetPackage "LizardByte.Sunshine" "Sunshine (streaming)"
  $tailscaleOk = Install-WingetPackage "Tailscale.Tailscale" "Tailscale (rede privada)"

  Write-Step "Abrindo aplicativos"
  $tailscaleExe = Join-Path $env:ProgramFiles "Tailscale\tailscale-ipn.exe"
  if (Test-Path $tailscaleExe) { Start-Process -FilePath $tailscaleExe }
  else { Write-Warning "Abra Tailscale pelo menu Iniciar e entre na sua conta." }

  $sunshineCandidates = @(
    (Join-Path $env:ProgramFiles "Sunshine\sunshine.exe"),
    (Join-Path $env:ProgramFiles "LizardByte\Sunshine\sunshine.exe")
  )
  $sunshineExe = $sunshineCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($sunshineExe) { Start-Process -FilePath $sunshineExe }
  else { Write-Warning "Sunshine nao foi localizado. Confira o resultado do winget e abra pelo menu Iniciar." }

  Write-Host ""
  Write-Host "INSTALACAO FINALIZADA" -ForegroundColor Green
  Write-Host "GPU(s) listada(s): $($gpus.Name -join ', ')"
  Write-Host "Sunshine instalado pelo winget: $sunshineOk"
  Write-Host "Tailscale instalado pelo winget: $tailscaleOk"
  Write-Host "Log completo: $LogFile"
  Write-Host ""
  Write-Host "AUTORIZACOES NECESSARIAS:"
  Write-Host "1. Entre na mesma conta Tailscale no host Windows e no Android."
  Write-Host "2. Abra https://localhost:47990 no Windows e conclua a configuracao do Sunshine."
  Write-Host "3. No Moonlight do Android, conecte ao host pela rede Tailscale e faca o pareamento."
  Write-Host "Nao exponha portas do Sunshine/RDP publicamente. Nao coloque senhas ou chaves no GitHub."
}
finally {
  Stop-Transcript | Out-Null
}
