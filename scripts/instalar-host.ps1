# GTA VI CLOUD BR - instalador unico do host Windows
# Execute no Windows 10/11 x64 em PowerShell como Administrador.
$ErrorActionPreference = "Stop"

function Write-Step($Message) { Write-Host ""; Write-Host "==> $Message" -ForegroundColor Cyan }
function Test-Admin {
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = [Security.Principal.WindowsPrincipal]::new($identity)
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Install-WingetPackage([string]$Id, [string]$Name) {
  Write-Step "Instalando/verificando $Name"
  & winget install --id $Id --exact --silent --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "O winget retornou codigo $LASTEXITCODE para $Name. Verifique a instalacao manualmente."
    return $false
  }
  return $true
}

Clear-Host
Write-Host "GTA VI CLOUD BR - PREPARACAO AUTOMATICA DO HOST" -ForegroundColor Green
Write-Host "Este script configura um Windows existente; ele nao cria uma maquina virtual nem fornece GPU."

if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
  throw "Execute este arquivo em Windows 10 ou 11, nao no Android/Termux."
}
if (-not (Test-Admin)) {
  throw "Abra o PowerShell com Executar como administrador e rode o script novamente."
}
$os = Get-CimInstance Win32_OperatingSystem
if ($os.OSArchitecture -notmatch "64") {
  throw "Este instalador requer Windows de 64 bits."
}

Write-Step "Detectando adaptadores de video"
$gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name })
if ($gpus.Count -eq 0) {
  throw "O Windows nao detectou nenhuma GPU. Instale o driver correto e tente novamente."
}
$gpus | Select-Object Name, DriverVersion, VideoModeDescription | Format-Table -AutoSize
$basic = @($gpus | Where-Object { $_.Name -match "Microsoft Basic Display|Basic Display Adapter" })
if ($basic.Count -gt 0) {
  Write-Warning "Foi detectado um driver basico. Instale o driver oficial da GPU antes de testar o streaming."
}

Write-Step "Verificando o Windows Package Manager"
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
  throw "winget nao foi encontrado. Atualize o App Installer pela Microsoft Store e execute este mesmo script novamente."
}

$sunshineOk = Install-WingetPackage "LizardByte.Sunshine" "Sunshine (servidor de streaming)"
$tailscaleOk = Install-WingetPackage "Tailscale.Tailscale" "Tailscale (rede privada para acesso remoto)"

Write-Step "Abrindo os aplicativos instalados"
$tailscaleExe = Join-Path $env:ProgramFiles "Tailscale\tailscale-ipn.exe"
if (Test-Path $tailscaleExe) {
  Start-Process -FilePath $tailscaleExe
} else {
  Write-Warning "Nao localizei a interface do Tailscale no caminho padrao. Abra Tailscale pelo menu Iniciar."
}
$sunshineExe = Join-Path $env:ProgramFiles "Sunshine\sunshine.exe"
if (Test-Path $sunshineExe) {
  Start-Process -FilePath $sunshineExe
} else {
  Write-Host "Se Sunshine nao abrir automaticamente, procure Sunshine no menu Iniciar."
}

Write-Host ""
Write-Host "ETAPA AUTOMATICA CONCLUIDA" -ForegroundColor Green
Write-Host "GPU(s) detectada(s): $($gpus.Name -join ', ')"
Write-Host "Sunshine instalado: $sunshineOk"
Write-Host "Tailscale instalado: $tailscaleOk"
Write-Host ""
Write-Host "FALTAM DUAS AUTORIZACOES INTERATIVAS:"
Write-Host "1. Entre na sua conta no Tailscale neste Windows e no Android."
Write-Host "2. Abra https://localhost:47990 no proprio Windows, crie a senha do Sunshine e conclua a configuracao."
Write-Host "Depois, no Moonlight do Android, localize o host pela rede Tailscale e faca o pareamento."
Write-Host ""
Write-Host "Nao publique portas do Sunshine/RDP na internet. Nunca coloque senhas ou chaves no GitHub."
Write-Host "O script nao instala drivers proprietarios, nao cria uma VM cloud e nao instala o GTA VI."
