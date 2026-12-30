# Instala o ByteDesk e cria uma senha fixa DIFERENTE para esta maquina.
# Uso: deixe este arquivo na mesma pasta do ByteDesk.exe, abra o PowerShell como administrador e rode:
#   powershell -ExecutionPolicy Bypass -File .\instalar-bytedesk.ps1
$ErrorActionPreference = 'Stop'
$adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $adm) { Write-Host 'Abra o PowerShell como administrador e rode de novo.' -ForegroundColor Red; exit 1 }
$instalador = Join-Path $PSScriptRoot 'ByteDesk.exe'
$app = Join-Path $env:ProgramFiles 'ByteDesk\ByteDesk.exe'
if (-not (Test-Path $instalador)) { Write-Host "Nao achei $instalador" -ForegroundColor Red; exit 1 }
Write-Host 'Instalando o ByteDesk...'
Start-Process $instalador -ArgumentList '--silent-install'
$fim = (Get-Date).AddMinutes(3)
do { Start-Sleep 3; $svc = Get-Service -Name 'ByteDesk' -ErrorAction SilentlyContinue } until (((Test-Path $app) -and $svc.Status -eq 'Running') -or (Get-Date) -gt $fim)
if (-not (Test-Path $app) -or $svc.Status -ne 'Running') { Write-Host 'A instalacao nao terminou. Verifique o antivirus.' -ForegroundColor Red; exit 1 }
Start-Sleep 5
# 20 caracteres sem os que se confundem (0 O 1 l I)
$letras = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$b = New-Object byte[] 1; $senha = ''
while ($senha.Length -lt 20) { $rng.GetBytes($b); if ($b[0] -lt 228) { $senha += $letras[$b[0] % 57] } }
$r = (& $app --password $senha | Out-String).Trim()
if ($r -notmatch 'Done') { Write-Host "A senha NAO foi definida: $r" -ForegroundColor Red; exit 1 }
$id = (& $app --get-id | Out-String).Trim()
Write-Host ''
Write-Host "Maquina: $env:COMPUTERNAME"
Write-Host "ID:      $id"
Write-Host "Senha:   $senha"
Write-Host ''
Write-Host 'Salve agora no Cofre TI. A senha nao sera mostrada de novo.' -ForegroundColor Yellow
Read-Host 'Aperte Enter depois de salvar'
Clear-Host
