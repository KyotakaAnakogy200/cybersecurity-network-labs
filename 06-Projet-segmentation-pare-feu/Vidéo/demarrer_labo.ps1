# P08 - Remet le laboratoire en service apres un redemarrage du PC (PowerShell ADMINISTRATEUR)
Set-Alias ssh "$env:SystemRoot\System32\OpenSSH\ssh.exe"     # client SSH de Windows, pas celui de Git
$VB = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"; $Cle = "$env:USERPROFILE\.ssh\p08_admin"
$Opt = @("-i", $Cle, "-o", "BatchMode=yes", "-o", "ConnectTimeout=5", "-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=NUL", "-o", "LogLevel=ERROR")
$on = & $VB list runningvms
foreach ($v in "P08-FW", "P08-DMZ") { if (-not ($on -match $v)) { & $VB startvm $v --type headless | Out-Null; "$v demarree" } else { "$v deja en service" } }
if (-not ($on -match "KALI-LAB01-LOUA")) { & $VB modifyvm "KALI-LAB01-LOUA" --nic1 intnet --intnet1 P08-LAN; & $VB startvm "KALI-LAB01-LOUA" --type gui | Out-Null; "Kali demarree : ouvrir la session puis  sudo bash /root/configurer_client_lan.sh" } else { & $VB controlvm "KALI-LAB01-LOUA" nic1 intnet P08-LAN; "Kali deja en service, raccordee a P08-LAN : lancer  sudo bash /root/configurer_client_lan.sh" }
foreach ($r in "10.10.10.0", "10.10.20.0") { if (-not (route print -4 | Select-String "$r ")) { route add $r mask 255.255.255.0 10.10.99.254 | Out-Null; "route $r ajoutee" } }
foreach ($h in "10.10.99.254", "10.10.20.10") { for ($i = 0; $i -lt 24; $i++) { ssh @Opt "root@$h" true 2>$null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 4 } }
$t = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
foreach ($h in "10.10.99.254", "10.10.20.10") { ssh @Opt "root@$h" "date -u -s @$t >/dev/null; echo `$(hostname) : horloge `$(date -u +%FT%TZ)" }
