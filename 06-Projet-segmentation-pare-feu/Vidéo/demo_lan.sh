#!/usr/bin/env bash
# P08 - Demonstration video, partie LAN (Kali, root). Touche Entree pour passer a l'etape suivante.
etape() { echo; printf '\e[1;36m=== %s\e[0m\n' "$1"; [ -n "${SANS_PAUSE:-}" ] || read -rp "(Entree pour lancer) "; }
clear
etape "1. Je suis un poste utilisateur du LAN";          ip -br address show eth0; ip route | head -1
etape "2. Acces Web vers la DMZ : PERMIS (flux F01)";     curl -s -i http://10.10.20.10/ | grep -E "HTTP/|<h1>"
etape "3. SSH vers le serveur DMZ : REFUSE (flux F02)";   ssh -o ConnectTimeout=5 -o BatchMode=yes root@10.10.20.10; echo "code retour : $?"
etape "4. SSH vers le pare-feu : REFUSE (flux F03)";      ssh -o ConnectTimeout=5 -o BatchMode=yes root@10.10.10.1;  echo "code retour : $?"
etape "5. Vue d'un attaquant : Nmap";                     nmap -n -Pn -sT -p 22,80,443 10.10.20.10 | grep -E "^PORT|tcp"
etape "6. Tous les tests LAN";                            cd /root && ./tests_p08.sh lan /tmp/demo_lan.csv
