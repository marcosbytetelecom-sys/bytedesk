@echo off
title Instalar ByteDesk
if not exist "%~dp0ByteDesk.exe" goto falta
if not exist "%~dp0instalar-bytedesk.ps1" goto falta
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo O Windows vai pedir permissao de administrador. Clique em Sim.
  powershell -NoProfile -Command "Start-Process -FilePath $env:ComSpec -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar-bytedesk.ps1"
pause
exit /b
:falta
echo Extraia todos os arquivos do ZIP para uma pasta e abra este arquivo de la.
pause
exit /b 1
