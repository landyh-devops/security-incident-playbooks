# Repérer un upload suspect dans les logs Apache

Chemins par défaut : `/var/log/apache2/access.log` (Debian/Ubuntu) ou `/var/log/httpd/access_log` (CentOS).

```bash
LOG=/var/log/apache2/access.log

# Requêtes POST vers un dossier d'upload
grep '"POST ' "$LOG" | grep -i '/upload'

# Appels à un fichier PHP situé dans un dossier d'upload (signe d'un webshell)
grep -iE '/uploads?/[^ ]*\.(php|phtml|phar)' "$LOG"

# IP les plus actives sur ces URL
grep -iE '/uploads?/' "$LOG" | awk '{print $1}' | sort | uniq -c | sort -rn | head

# Toutes les actions d'une IP suspecte, dans l'ordre
grep '^203.0.113.45 ' "$LOG"

# Fichiers PHP présents dans les dossiers d'upload
find /var/www -path '*upload*' -type f -iname '*.php*'

# Fichiers du site modifiés ces 3 derniers jours
find /var/www -type f -mtime -3 -printf '%TY-%Tm-%Td %TH:%TM %p\n' | sort -r
```
