@echo off
if "%~1"=="run" goto run
title CLEAN Fix
fltmc >nul 2>&1
if not errorlevel 1 goto menu
if "%~1"=="adm" goto semadm
set "SELF=%~f0"
powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -ArgumentList 'adm' -Verb RunAs"
if errorlevel 1 goto semadm
exit /b

:semadm
echo Nao consegui abrir como administrador.
echo Clique com o botao direito no arquivo e escolha "Executar como administrador".
pause
exit /b

:menu
cls
echo ============== CLEAN FIX ==============
echo   0. Criar ponto de restauracao
echo   A. Sistema - 11 correcoes
echo   B. Rede - 8 correcoes
echo   C. Dispositivos - 9 correcoes
echo   D. Aplicativos - 9 correcoes
echo   E. Jogos - 11 correcoes
echo   F. Interface - 7 correcoes
echo   G. Seguranca e conta - 6 correcoes
echo   S. Sair
set "op="
set /p "op=Escolha: "
if /i "%op%"=="S" exit /b
if "%op%"=="0" call :f0 & pause & goto menu
if /i "%op%"=="A" goto cA
if /i "%op%"=="B" goto cB
if /i "%op%"=="C" goto cC
if /i "%op%"=="D" goto cD
if /i "%op%"=="E" goto cE
if /i "%op%"=="F" goto cF
if /i "%op%"=="G" goto cG
goto menu

:cA
cls
echo ---- Sistema ----
echo    1. Arquivos do Windows - DISM + SFC
echo    2. Windows Update
echo    3. Verificar erros no disco
echo    4. Componentes antigos do Windows
echo    5. Servicos essenciais
echo    6. Hora e data
echo    7. Pesquisa do Windows
echo    8. Menu Iniciar
echo    9. Repositorio WMI
echo   10. Arquivos temporarios
echo   11. Instalador MSI
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (1,1,11) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cA
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cA

:cB
cls
echo ---- Rede ----
echo   12. Cache de DNS
echo   13. Renovar IP
echo   14. Winsock e TCP/IP
echo   15. Wi-Fi
echo   16. VPN
echo   17. Rede local e compartilhamento
echo   18. Remover proxy
echo   19. Firewall - restaurar padrao
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (12,1,19) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cB
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cB

:cC
cls
echo ---- Dispositivos ----
echo   20. Bluetooth
echo   21. Audio
echo   22. Permissao do microfone
echo   23. Permissao da camera
echo   24. Impressora
echo   25. USB e dispositivos
echo   26. Reiniciar driver de video
echo   27. Painel NVIDIA
echo   28. Servico AMD
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (20,1,28) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cC
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cC

:cD
cls
echo ---- Aplicativos ----
echo   29. Microsoft Store
echo   30. Apps da Microsoft
echo   31. Ferramenta de Captura
echo   32. AnyDesk
echo   33. Logitech G HUB
echo   34. Cache do Discord
echo   35. Cache do Spotify
echo   36. Reiniciar OneDrive
echo   37. Fontes do winget
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (29,1,37) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cD
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cD

:cE
cls
echo ---- Jogos ----
echo   38. Xbox e Gaming Services
echo   39. Cache da Steam
echo   40. Epic Games
echo   41. Minecraft Launcher
echo   42. GTA e Rockstar Launcher
echo   43. Cache do FiveM
echo   44. Riot Vanguard
echo   45. Valorant - CFG e DEP
echo   46. FACEIT Anti-Cheat
echo   47. Easy Anti-Cheat e BattlEye
echo   48. Cache de shaders
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (38,1,48) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cE
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cE

:cF
cls
echo ---- Interface ----
echo   49. Cache de icones
echo   50. Cache de miniaturas
echo   51. Explorer e barra de tarefas
echo   52. Notificacoes
echo   53. Barra de idiomas
echo   54. Papel de parede e temas bloqueados
echo   55. Tela de bloqueio
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (49,1,55) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cF
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cF

:cG
cls
echo ---- Seguranca e conta ----
echo   56. App Seguranca do Windows
echo   57. Atualizar o Defender
echo   58. PIN e Windows Hello
echo   59. Login da conta Microsoft
echo   60. Gerenciador de Tarefas e Regedit bloqueados
echo   61. Reativar o controle de conta UAC
set "op="
set /p "op=Numero (Enter volta): "
set "ok="
for /l %%i in (56,1,61) do if "%op%"=="%%i" set "ok=1"
if not defined ok goto menu
echo Programas ligados a essa correcao podem ser fechados.
choice /c SN /m "Executar a opcao %op%"
if errorlevel 2 goto cG
call :f%op%
echo.
echo Concluido. Erros acima indicam item nao instalado ou falha.
pause
goto cG

:f0
powershell -NoProfile -Command "Checkpoint-Computer -Description 'CLEAN Fix' -RestorePointType MODIFY_SETTINGS"
exit /b

:f1
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
exit /b

:f2
for %%s in (wuauserv bits cryptsvc) do net stop %%s /y
ren "%SystemRoot%\SoftwareDistribution" SoftwareDistribution.old%random%
ren "%SystemRoot%\System32\catroot2" catroot2.old%random%
for %%s in (cryptsvc bits wuauserv) do net start %%s
exit /b

:f3
chkdsk %SystemDrive% /scan
exit /b

:f4
DISM /Online /Cleanup-Image /StartComponentCleanup
exit /b

:f5
sc config "wuauserv" start= demand
sc config "bits" start= demand
sc config "msiserver" start= demand
for %%s in (cryptsvc Audiosrv Spooler Winmgmt EventLog) do sc config %%s start= auto & net start %%s
exit /b

:f6
sc config w32time start= demand
net start w32time
w32tm /resync /force
exit /b

:f7
sc config WSearch start= delayed-auto
net stop "WSearch" /y
net start "WSearch"
exit /b

:f8
call :appx Microsoft.Windows.StartMenuExperienceHost
exit /b

:f9
winmgmt /verifyrepository
winmgmt /salvagerepository
exit /b

:f10
del /f /s /q "%TEMP%\*" >nul 2>&1
exit /b

:f11
msiexec /unregister
msiexec /regserver
net start msiserver
exit /b

:f12
ipconfig /flushdns
exit /b

:f13
ipconfig /release
ipconfig /renew
exit /b

:f14
netsh winsock reset
netsh int ip reset
exit /b

:f15
net stop "WlanSvc" /y
net start "WlanSvc"
exit /b

:f16
sc config RasMan start= auto
net stop "RasMan" /y
net start "RasMan"
exit /b

:f17
for %%s in (fdPHost FDResPub LanmanServer LanmanWorkstation) do net start %%s
netsh advfirewall firewall set rule group="@FirewallAPI.dll,-32752" new enable=Yes
netsh advfirewall firewall set rule group="@FirewallAPI.dll,-28502" new enable=Yes
exit /b

:f18
netsh winhttp reset proxy
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 0 /f
exit /b

:f19
set "bkp=%USERPROFILE%\firewall-%random%.wfw"
netsh advfirewall export "%bkp%"
if errorlevel 1 echo Backup falhou, nada foi alterado. & exit /b
netsh advfirewall reset
exit /b

:f20
sc config bthserv start= demand
net stop "bthserv" /y
net start "bthserv"
exit /b

:f21
net stop "AudioEndpointBuilder" /y
net start "AudioEndpointBuilder"
net start Audiosrv
exit /b

:f22
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" /v Value /t REG_SZ /d Allow /f
exit /b

:f23
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" /v Value /t REG_SZ /d Allow /f
exit /b

:f24
net stop spooler /y
del /q /f "%SystemRoot%\System32\spool\PRINTERS\*.*"
net start spooler
exit /b

:f25
pnputil /scan-devices
exit /b

:f26
powershell -NoProfile -Command "Get-PnpDevice -Class Display -Status OK | ForEach-Object { pnputil /restart-device $_.InstanceId }"
exit /b

:f27
net stop "NVDisplay.ContainerLocalSystem" /y
net start "NVDisplay.ContainerLocalSystem"
exit /b

:f28
net stop "AMD External Events Utility" /y
net start "AMD External Events Utility"
exit /b

:f29
call :appx Microsoft.WindowsStore
start wsreset.exe
exit /b

:f30
call :appx Microsoft.Windows.Photos
call :appx Microsoft.WindowsCalculator
call :appx Microsoft.Paint
call :appx Microsoft.WindowsNotepad
exit /b

:f31
call :appx Microsoft.ScreenSketch
exit /b

:f32
net stop "AnyDesk" /y
net start "AnyDesk"
exit /b

:f33
taskkill /f /im "lghub.exe" >nul 2>&1
taskkill /f /im "lghub_agent.exe" >nul 2>&1
net stop "LGHUBUpdaterService" /y
net start "LGHUBUpdaterService"
exit /b

:f34
taskkill /f /im "Discord.exe" >nul 2>&1
if exist "%APPDATA%\discord\Cache" rd /s /q "%APPDATA%\discord\Cache"
if exist "%APPDATA%\discord\Code Cache" rd /s /q "%APPDATA%\discord\Code Cache"
if exist "%APPDATA%\discord\GPUCache" rd /s /q "%APPDATA%\discord\GPUCache"
exit /b

:f35
taskkill /f /im "Spotify.exe" >nul 2>&1
if exist "%LOCALAPPDATA%\Spotify\Data" rd /s /q "%LOCALAPPDATA%\Spotify\Data"
if exist "%LOCALAPPDATA%\Spotify\Browser\Cache" rd /s /q "%LOCALAPPDATA%\Spotify\Browser\Cache"
exit /b

:f36
"%LOCALAPPDATA%\Microsoft\OneDrive\onedrive.exe" /reset
exit /b

:f37
winget source reset --force
exit /b

:f38
for %%s in (XblAuthManager XblGameSave XboxNetApiSvc) do sc config %%s start= demand & net start %%s
call :appx Microsoft.XboxIdentityProvider
call :appx Microsoft.GamingServices
curl.exe -fL -o "%TEMP%\GamingRepairTool.exe" https://dlassets-ssl.xboxlive.com/public/content/XboxInstaller/GamingRepairTool.exe
if errorlevel 1 echo Download falhou. & exit /b
powershell -NoProfile -Command "$f = Join-Path $env:TEMP 'GamingRepairTool.exe'; $s = Get-AuthenticodeSignature $f; if ($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -like '*O=Microsoft Corporation*') { Start-Process $f -Wait } else { Write-Host 'Assinatura invalida, arquivo nao executado.' }"
exit /b

:f39
taskkill /f /im "steam.exe" >nul 2>&1
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul') do if exist "%%b\appcache\httpcache" rd /s /q "%%b\appcache\httpcache"
exit /b

:f40
taskkill /f /im "EpicGamesLauncher.exe" >nul 2>&1
for /d %%d in ("%LOCALAPPDATA%\EpicGamesLauncher\Saved\webcache*") do rd /s /q "%%d"
exit /b

:f41
call :appx Microsoft.4297127D64EC6
if exist "%APPDATA%\.minecraft\webcache2" rd /s /q "%APPDATA%\.minecraft\webcache2"
exit /b

:f42
net stop "Rockstar Service" /y
net start "Rockstar Service"
exit /b

:f43
taskkill /f /im "FiveM.exe" >nul 2>&1
if exist "%LOCALAPPDATA%\FiveM\FiveM.app\data\cache" rd /s /q "%LOCALAPPDATA%\FiveM\FiveM.app\data\cache"
if exist "%LOCALAPPDATA%\FiveM\FiveM.app\data\server-cache" rd /s /q "%LOCALAPPDATA%\FiveM\FiveM.app\data\server-cache"
if exist "%LOCALAPPDATA%\FiveM\FiveM.app\data\server-cache-priv" rd /s /q "%LOCALAPPDATA%\FiveM\FiveM.app\data\server-cache-priv"
exit /b

:f44
sc config vgc start= demand
sc config vgk start= system
exit /b

:f45
powershell -NoProfile -Command "Set-ProcessMitigation -Name vgc.exe -Enable CFG; Set-ProcessMitigation -Name VALORANT-Win64-Shipping.exe -Enable CFG"
bcdedit /set nx OptIn
exit /b

:f46
sc config "FACEITService" start= demand
net start FACEITService
exit /b

:f47
sc config "EasyAntiCheat_EOS" start= demand
sc config "BEService" start= demand
exit /b

:f48
if exist "%LOCALAPPDATA%\D3DSCache" rd /s /q "%LOCALAPPDATA%\D3DSCache"
if exist "%LOCALAPPDATA%\NVIDIA\DXCache" rd /s /q "%LOCALAPPDATA%\NVIDIA\DXCache"
if exist "%LOCALAPPDATA%\AMD\DxCache" rd /s /q "%LOCALAPPDATA%\AMD\DxCache"
exit /b

:f49
taskkill /f /im "explorer.exe" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache*"
start "" explorer.exe
exit /b

:f50
taskkill /f /im "explorer.exe" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache*"
start "" explorer.exe
exit /b

:f51
taskkill /f /im "explorer.exe" >nul 2>&1
ping -n 3 127.0.0.1 >nul
start "" explorer.exe
exit /b

:f52
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v ToastEnabled /t REG_DWORD /d 1 /f
exit /b

:f53
start ctfmon.exe
exit /b

:f54
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" /v NoChangingWallPaper /f
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoThemesTab /f
exit /b

:f55
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Personalization" /v NoLockScreen /f
exit /b

:f56
call :appx Microsoft.SecHealthUI
exit /b

:f57
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -SignatureUpdate
exit /b

:f58
sc config "NgcSvc" start= demand
sc config "NgcCtnrSvc" start= demand
net start NgcSvc
exit /b

:f59
call :appx Microsoft.AAD.BrokerPlugin
exit /b

:f60
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /f
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /f
exit /b

:f61
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 1 /f
exit /b

:appx
powershell -NoProfile -Command "Get-AppxPackage -AllUsers %~1 | ForEach-Object { Add-AppxPackage -DisableDevelopmentMode -Register ($_.InstallLocation + '\AppXManifest.xml') }"
exit /b

:run
chcp 65001 >nul
call :f%~2
exit /b
