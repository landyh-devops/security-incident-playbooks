#!/usr/bin/env bash
# IDS simple : alerte quand un fichier est créé ou modifié dans un dossier surveillé
# Usage : file_watcher.sh <dossier> [email]
# Prérequis : inotify-tools (inotifywait), et la commande mail pour les alertes
set -euo pipefail

DIR="${1:?Usage : $0 <dossier> [email]}"
EMAIL="${2:-}"
LOG="/var/log/file_watcher.log"

command -v inotifywait >/dev/null || { echo "Installer inotify-tools" >&2; exit 1; }

echo "Surveillance de $DIR (log : $LOG)"
inotifywait -m -r -e create,modify,moved_to --format '%T %e %w%f' --timefmt '%F %T' "$DIR" \
| while read -r date time event file; do
    msg="$date $time $event $file"
    echo "$msg" | tee -a "$LOG"
    # Un fichier PHP dans un dossier d'upload est très suspect
    if [[ "$file" =~ \.(php|phtml|phar)$ ]]; then
        msg="ALERTE : fichier exécutable déposé -> $msg"
    fi
    if [[ -n "$EMAIL" ]] && command -v mail >/dev/null; then
        echo "$msg" | mail -s "[IDS] Changement dans $DIR sur $(hostname)" "$EMAIL"
    fi
done
