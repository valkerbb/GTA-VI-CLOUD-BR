# GTA VI CLOUD BR - INICIAR HOST
# Execute no Windows 10/11 x64 como Administrador.
# Inicia os servicos/aplicativos do host ja existente. Nao cria VM na nuvem.
$ErrorActionPreference = "Continue"

function Step([string]$s) {
  Write-Host ""
  Write-Host "==> $s" -ForegroundColor Cyan
}
function Is-Admin {
  $id = [Security.Principal.WindowsIdentity]::GetCurrent()
  $p = [Security.Principal.WindowsPrincipal]::new($id)
  return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

Clear-Host
Write-Host "GTA VI CLOUD BR - INICIAR HOST" -ForegroundColor Green
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
  Write-Host "ERRO: este iniciador precisa rodar no Windows, nao no Android." -ForegroundColor Red
  Read-Host "Pressione Enter para sair"
  exit 1
}
if (-not (Is-Admin)) {
  Write-Host "Abra este arquivo como Administrador." -ForegroundColor Red
  Read-Host "Pressione Enter para sair"
  exit 1
}

Step "Verificando GPU detectada"
$gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object Name)
if ($gpus.Count) {
  $gpus | Select-Object Name, DriverVersion, Status | Format-Table -AutoSize
} else {
  Write-Warning "Nenhum adaptador grafico foi detectado pelo Windows."
}

Step "Iniciando servicos do Tailscale e Sunshine, se instalados"
$services = @(Get-Service -ErrorAction SilentlyContinue | Where-Object {
  $_.Name -match "Tailscale|Sunshine" -or $_.DisplayName -match "Tailscale|Sunshine"
})
foreach ($svc in $services) {
  try {
    if ($svc.Status -ne "Running") {
      Start-Service -Name $svc.Name -ErrorAction Stop
    }
    Write-Host "$($svc.DisplayName): $( (Get-Service -Name $svc.Name).Status )" -ForegroundColor Green
  } catch {
    Write-Warning "Nao foi possivel iniciar $($svc.DisplayName): $($_.Exception.Message)"
  }
}

Step "Abrindo aplicativos instalados"
$paths = @(
  "$env:ProgramFiles\Tailscale\tailscale-ipn.exe",
  "$env:ProgramFiles\Sunshine\sunshine.exe",
  "$env:ProgramFiles\LizardByte\Sunshine\sunshine.exe"
)
foreach ($path in $paths) {
  if (Test-Path $path) {
    $processName = [IO.Path]::GetFileNameWithoutExtension($path)
    if (-not (Get-Process -Name $processName -ErrorAction SilentlyContinue)) {
      try { Start-Process -FilePath $path; Write-Host "Iniciado: $path" -ForegroundColor Green }
      catch { Write-Warning "Falha ao abrir $path : $($_.Exception.Message)" }
    } else {
      Write-Host "Ja estava aberto: $processName"
    }
  }
}

Step "Verificando rede Tailscale"
$tailscale = Get-Command tailscale.exe -ErrorAction SilentlyContinue
if ($tailscale) {
  & $tailscale.Source status
  & $tailscale.Source ip -4
} else {
  Write-Warning "Comando tailscale nao encontrado. Abra o Tailscale e entre na sua conta."
}

Step "Verificando Sunshine"
$web = Test-NetConnection -ComputerName 127.0.0.1 -Port 47990 -WarningAction SilentlyContinue
if ($web.TcpTestSucceeded) {
  Write-Host "Painel Sunshine respondeu em https://localhost:47990" -ForegroundColor Green
} else {
  Write-Warning "Painel Sunshine ainda nao respondeu na porta local 47990. Confira se o Sunshine esta instalado e iniciado."
}

Write-Host ""
Write-Host "INICIACAO DO HOST CONCLUIDA." -ForegroundColor Green
Write-Host "No Android, abra Tailscale e Moonlight. Os dois dispositivos precisam estar na mesma conta/rede Tailscale."
Write-Host "Este arquivo inicia um host Windows existente; nao liga nem provisiona uma VM cloud."
Read-Host "Pressione Enter para fechar"
