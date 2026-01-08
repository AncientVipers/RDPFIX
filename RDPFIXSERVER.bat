@echo off
echo === SERVER 2012 R2 RDP FIX ===

REM Zet RDP security layer op RDP (niet TLS)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" ^
/v SecurityLayer /t REG_DWORD /d 0 /f

REM Schakel NLA volledig uit
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" ^
/v UserAuthentication /t REG_DWORD /d 0 /f

REM Force oudere TLS protocollen
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.0\Server" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.0\Server" ^
/v Enabled /t REG_DWORD /d 1 /f

reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.1\Server" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.1\Server" ^
/v Enabled /t REG_DWORD /d 1 /f

REM Herstart RDP service
net stop termservice
net start termservice

echo KLAAR – SERVER HERSTARTEN AANGERADEN
pause
