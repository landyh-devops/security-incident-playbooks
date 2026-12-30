#!/usr/bin/env bash
# Repère les processus qui consomment le plus de CPU et les binaires suspects
# Usage : detect_high_cpu.sh [seuil_cpu_en_pourcent]   (par défaut 50)
set -euo pipefail

THRESHOLD="${1:-50}"

echo "=== Top 10 des processus par CPU ==="
ps -eo pid,user,%cpu,%mem,etime,cmd --sort=-%cpu | head -n 11

echo
echo "=== Processus au-dessus de ${THRESHOLD}% de CPU ==="
ps -eo pid=,user=,%cpu=,cmd= --sort=-%cpu | while read -r pid user cpu cmd; do
    if awk -v c="$cpu" -v t="$THRESHOLD" 'BEGIN {exit !(c >= t)}'; then
        exe=$(readlink -f "/proc/$pid/exe" 2>/dev/null || echo "?")
        echo "PID $pid | utilisateur $user | CPU $cpu% | binaire $exe"
        echo "    commande : $cmd"
    fi
done

echo
echo "=== Exécutables dans /tmp, /var/tmp, /dev/shm et /home (souvent utilisés par les mineurs) ==="
find /tmp /var/tmp /dev/shm /home -xdev -type f -perm -u+x 2>/dev/null \
    | grep -vE '/(\.cache|\.local/bin|\.vscode-server)/' | head -n 50 || true

echo
echo "=== Processus dont le binaire a été supprimé du disque ==="
for p in /proc/[0-9]*; do
    exe=$(readlink "$p/exe" 2>/dev/null || true)
    [[ "$exe" == *"(deleted)"* ]] && echo "PID ${p#/proc/} -> $exe"
done
true
