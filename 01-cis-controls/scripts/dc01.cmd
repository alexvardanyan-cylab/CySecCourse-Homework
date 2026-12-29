@echo off
rem DC01: CIS v8 controls 4.4, 4.7, 5.2, 7.3 using built-in tools (same settings as dc01.ps1)
ver | find "10.0.17763" >nul || (echo Run this only inside DC01 & exit /b 1)
if /i not "%COMPUTERNAME%"=="%LOGONSERVER:\=%" if not exist %SystemRoot%\NTDS\ntds.dit (echo Not a domain controller & exit /b 1)
set FAIL=0
set AU=HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU

echo --- 4.4 firewall
netsh advfirewall set allprofiles state on || set FAIL=1
netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound || set FAIL=1
netsh advfirewall set allprofiles logging droppedconnections enable || set FAIL=1
netsh advfirewall set allprofiles logging maxfilesize 16384 || set FAIL=1

echo --- 4.7 Guest account
net user Guest /active:no /domain || set FAIL=1

echo --- 5.2 password policy
net accounts /minpwlen:14 /uniquepw:24 /domain || set FAIL=1

echo --- 7.3 automatic updates
reg add %AU% /v NoAutoUpdate /t REG_DWORD /d 0 /f || set FAIL=1
reg add %AU% /v AUOptions /t REG_DWORD /d 4 /f || set FAIL=1
reg add %AU% /v ScheduledInstallDay /t REG_DWORD /d 0 /f || set FAIL=1
reg add %AU% /v ScheduledInstallTime /t REG_DWORD /d 3 /f || set FAIL=1
reg add %AU% /v NoAutoRebootWithLoggedOnUsers /t REG_DWORD /d 1 /f || set FAIL=1
sc config wuauserv start= auto || set FAIL=1

echo --- VERIFY
netsh advfirewall show allprofiles | findstr /c:"Profile Settings" /c:"State" /c:"Firewall Policy" /c:"LogDropped" /c:"MaxFileSize"
net accounts | findstr /c:"password length" /c:"password history"
net user Guest | findstr /c:"Account active"
echo pwdProperties: bit 1 = complexity on, bit 16 = reversible encryption on
dsquery * domainroot -scope base -attr minPwdLength pwdProperties pwdHistoryLength
echo Fine-grained password policies (blank = none):
dsquery * domainroot -filter "(objectClass=msDS-PasswordSettings)" -attr name msDS-MinimumPasswordLength
reg query %AU%
sc qc wuauserv | findstr START_TYPE
echo FAIL=%FAIL%
exit /b %FAIL%
