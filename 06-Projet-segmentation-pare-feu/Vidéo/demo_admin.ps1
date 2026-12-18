# P08 - Demonstration video, partie ADMIN (PowerShell, PC hote). Entree pour passer a l'etape suivante.
# powershell -ExecutionPolicy Bypass -File demo_admin.ps1
param([switch]$SansPause)
Set-Alias ssh "$env:SystemRoot\System32\OpenSSH\ssh.exe"     # client SSH de Windows, pas celui de Git
$Cle = "$env:USERPROFILE\.ssh\p08_admin"
$Opt = @("-i", $Cle, "-o", "BatchMode=yes", "-o", "ConnectTimeout=6", "-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=NUL", "-o", "LogLevel=ERROR")
function Etape($t) { Write-Host "`n=== $t" -ForegroundColor Cyan; if (-not $SansPause) { Read-Host "(Entree pour lancer)" | Out-Null } }
if (-not (Test-Path $Cle)) { Write-Host "Cle introuvable : $Cle" -ForegroundColor Red; exit 1 }
Etape "1. Acces administratif au pare-feu : PERMIS (flux F07)"
ssh @Opt root@10.10.99.254 "hostname; ip -br address | grep -v ^lo"
Etape "2. SSH du pare-feu : en ecoute seulement sur l'interface ADMIN"
ssh @Opt root@10.10.99.254 "ss -lnt | grep :22"
Etape "3. Acces administratif au serveur DMZ : PERMIS (flux F08)"
ssh @Opt root@10.10.20.10 "hostname; systemctl is-active apache2"
Etape "4. Les regles : refus par defaut"
ssh @Opt root@10.10.99.254 "nft list ruleset | grep -E 'chain|policy'"
Etape "5. Les journaux : derniers flux permis et refuses"
ssh @Opt root@10.10.99.254 "journalctl -k -o short-iso --no-pager | grep -E 'P08 F0[1-8]' | tail -8 | sed -E 's/ MAC=[^ ]+//; s/ LEN=.*(PROTO=[A-Z]+)/ \1/; s/ (SPT|WINDOW|TYPE)=.*(DPT=[0-9]+).*/ \2/'"
