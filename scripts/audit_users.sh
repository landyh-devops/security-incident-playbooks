#!/usr/bin/env bash
# Audit rapide des comptes d'un serveur Linux (à lancer avec sudo)
set -euo pipefail

title() { printf '\n=== %s ===\n' "$1"; }

title "Comptes avec un shell de connexion"
awk -F: '$7 !~ /(nologin|false|sync|halt|shutdown)$/ {printf "%-15s UID=%-6s %s\n", $1, $3, $7}' /etc/passwd

title "Comptes avec UID 0 (doit être seulement root)"
awk -F: '$3 == 0 {print $1}' /etc/passwd

title "Membres des groupes sudo / wheel / admin"
for g in sudo wheel admin; do
    members=$(getent group "$g" | cut -d: -f4 || true)
    [[ -n "$members" ]] && echo "$g : $members"
done
echo "Règles sudoers supplémentaires :"
grep -rhvE '^\s*(#|$|Defaults)' /etc/sudoers /etc/sudoers.d/ 2>/dev/null || true

title "Comptes sans mot de passe (champ vide)"
awk -F: '$2 == "" {print $1}' /etc/shadow 2>/dev/null || echo "(lancer avec sudo pour lire /etc/shadow)"

title "Clés SSH autorisées par utilisateur"
while IFS=: read -r user _ _ _ _ home _; do
    f="$home/.ssh/authorized_keys"
    if [[ -f "$f" ]]; then
        printf '%-15s %s clé(s) dans %s\n' "$user" "$(grep -cvE '^\s*(#|$)' "$f" || true)" "$f"
    fi
done < /etc/passwd

title "Dernières connexions"
if command -v lastlog >/dev/null 2>&1; then
    lastlog | grep -v 'Never logged in' || true
else
    last -n 20 2>/dev/null || echo "(historique indisponible)"
fi

title "Processus par utilisateur"
ps -eo user= | sort | uniq -c | sort -rn
