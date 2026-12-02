@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Cat's Nmap 1.x - Embedded TCP Scanner - CatSDK
color 0B
rem Self-contained batch + built-in Windows PowerShell. No nmap.exe required.
rem TCP connect scanning only; this is not the Nmap engine.
:menu
cls
echo ==================================================
echo             CAT'S NMAP 1.x - EMBEDDED
echo                  CatSDK Toolkit
echo ==================================================
echo [1] Localhost common ports
echo [2] Target common ports
echo [3] Target web ports
echo [4] Target custom TCP ports
echo [5] Resolve hostname / ping
echo [6] About / capabilities
echo [0] Exit
echo ==================================================
choice /C 1234560 /N /M "Select option: "
if errorlevel 7 exit /b 0
if errorlevel 6 goto about
if errorlevel 5 goto discovery
if errorlevel 4 goto custom
if errorlevel 3 goto web
if errorlevel 2 goto standard
if errorlevel 1 goto localhost
goto menu
:localhost
set "TARGET=127.0.0.1"
set "PORTS=21,22,23,25,53,80,110,135,139,143,443,445,587,993,995,1433,3306,3389,5432,5900,6379,8000,8080,8443"
goto scan
:standard
call :gettarget
if not defined TARGET goto menu
set "PORTS=21,22,23,25,53,80,110,135,139,143,443,445,587,993,995,1433,3306,3389,5432,5900,6379,8000,8080,8443"
goto scan
:web
call :gettarget
if not defined TARGET goto menu
set "PORTS=80,443,8000,8008,8080,8081,8443,8888,9000"
goto scan
:custom
call :gettarget
if not defined TARGET goto menu
set "PORTS="
set /p "PORTS=TCP ports (e.g. 22,80,443 or 8000-8010): "
if not defined PORTS goto menu
rem Validate port syntax using PowerShell before scanning.
powershell.exe -NoProfile -Command "$p=$env:PORTS; if($p -notmatch '^[0-9,-]+$'){exit 1}; $a=@(); foreach($s in $p.Split(',')){if($s -match '^(\d+)-(\d+)$'){$lo=[int]$Matches[1];$hi=[int]$Matches[2];if($lo -lt 1 -or $hi -gt 65535 -or $hi -lt $lo -or ($hi-$lo) -gt 255){exit 1};$a+=($lo..$hi)}elseif($s -match '^\d+$'){ $v=[int]$s;if($v -lt 1 -or $v -gt 65535){exit 1};$a+=$v }else{exit 1}};if($a.Count -gt 256){exit 1}"
if errorlevel 1 (
 echo Invalid port list. Maximum 256 ports; each range at most 256.
 goto done
)
goto scan
:scan
echo.
echo Target: %TARGET%
echo TCP connect scan. Closed/filtered ports may both appear as no response.
echo.
powershell.exe -NoProfile -Command "$target=$env:TARGET;$parts=$env:PORTS.Split(',');$ports=foreach($s in $parts){if($s -match '^(\d+)-(\d+)$'){[int]$Matches[1]..[int]$Matches[2]}else{[int]$s}};$ports=$ports|Sort-Object -Unique;foreach($port in $ports){$c=New-Object Net.Sockets.TcpClient;try{$a=$c.BeginConnect($target,$port,$null,$null);$ok=$a.AsyncWaitHandle.WaitOne(350);if($ok){try{$c.EndConnect($a);Write-Host ('{0,5}/tcp OPEN' -f $port) -ForegroundColor Green}catch{}}}catch{Write-Host ('Error checking port '+$port+': '+$_.Exception.Message)}finally{$c.Close()}}"
goto done
:discovery
call :gettarget
if not defined TARGET goto menu
echo.
powershell.exe -NoProfile -Command "try{$addresses=[Net.Dns]::GetHostAddresses($env:TARGET);$addresses|ForEach-Object{Write-Host ('Resolved: '+$_.IPAddressToString)}}catch{Write-Host ('DNS resolution failed: '+$_.Exception.Message)};try{$p=New-Object Net.NetworkInformation.Ping;$r=$p.Send($env:TARGET,1000);Write-Host ('Ping: '+$r.Status)}catch{Write-Host ('Ping unavailable: '+$_.Exception.Message)}"
goto done
:gettarget
set "TARGET="
echo Only scan hosts you own or are authorized to assess.
set /p "TARGET=Single IPv4 address or hostname (blank to cancel): "
if not defined TARGET exit /b
powershell.exe -NoProfile -Command "if($env:TARGET -notmatch '^[a-zA-Z0-9][a-zA-Z0-9.-]{0,252}$'){exit 1}"
if errorlevel 1 (
 echo Invalid target.
 set "TARGET="
)
exit /b
:about
echo.
echo Cat's Nmap 1.x Embedded - no nmap.exe needed.
echo Uses Windows PowerShell and .NET TCP connections.
echo Does NOT implement Nmap's SYN/UDP/OS/service fingerprinting.
echo Copyright (c) AC Kondo 1999-2026
goto done
:done
echo.
pause
goto menu
