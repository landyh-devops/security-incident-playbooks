# security-incident-playbooks

> **FR** : Scripts et procédures tirés de deux incidents réels (un cryptominer et un site piraté par upload) : audit des comptes, détection, IDS simple, protection et checklists.
> **EN**: Scripts and runbooks based on two real incidents (a cryptominer and a website hacked through an upload): account audit, detection, a simple IDS, hardening and checklists.

## Contexte et problème

**Incident 1 : cryptominer.** Un serveur était surchargé. Avec `top` et `htop`, j’ai vu que la charge venait d’un processus lancé par le compte d’un ancien administrateur. J’ai trouvé le dossier du mineur, supprimé ce dossier et le compte, puis audité tous les autres comptes du serveur.

**Incident 2 : ancien site Symfony 2 piraté.** Un fichier PHP avait été envoyé par le dossier d’upload. Je l’ai repéré dans les logs Apache, j’ai protégé le dossier avec `.htpasswd`, et j’ai mis en place une surveillance qui alerte dès qu’un fichier y est créé ou modifié.

Ces deux incidents ont montré qu’il fallait des outils prêts à l’emploi pour réagir vite, et des procédures pour éviter qu’ils se reproduisent.

## Contenu

| Élément | Rôle |
|---|---|
| `scripts/audit_users.sh` | Comptes avec shell, UID 0, sudo, mots de passe vides, clés SSH, dernières connexions, processus par utilisateur |
| `scripts/detect_high_cpu.sh` | Processus les plus gourmands, binaire réel, exécutables suspects dans `/tmp` et `/home`, binaires supprimés |
| `scripts/file_watcher.sh` | IDS simple avec `inotifywait` : alerte mail à chaque création ou modification |
| `apache/uploads.htaccess` | Interdit l’exécution de PHP dans un dossier d’upload et le protège par mot de passe |
| `fail2ban/jail.local` | Bannit les IP après des échecs répétés (SSH, authentification Apache, scans) |
| `docs/analyse-logs.md` | Commandes `grep` / `awk` pour retrouver un upload suspect |
| `docs/checklist-incident.md` | Réponse à incident en 5 étapes |
| `docs/checklist-depart-admin.md` | Ce qu’il faut faire quand un administrateur quitte l’équipe |

## Architecture de la détection

```mermaid
flowchart LR
    A[Attaquant] -->|upload PHP| U[/Dossier uploads/]
    U -->|inotify| W[file_watcher.sh]
    W -->|mail| ADM[Administrateur]
    L[Logs Apache] --> F[Fail2ban]
    F -->|bannit l'IP| FW[Pare-feu]
    H[.htaccess] -. bloque l'exécution PHP .-> U
```

## Prérequis

- Debian/Ubuntu ou CentOS, accès sudo
- `inotify-tools` pour `file_watcher.sh`, `fail2ban`, Apache avec `AllowOverride` activé

## Utilisation

```bash
git clone https://github.com/landyh-devops/security-incident-playbooks.git
cd security-incident-playbooks
sudo ./scripts/audit_users.sh
./scripts/detect_high_cpu.sh 50
sudo ./scripts/file_watcher.sh /var/www/site/web/uploads admin@example.com
```

Pour lancer la surveillance en permanence : copier `file-watcher.service` dans `/etc/systemd/system/`, puis `sudo systemctl enable --now file-watcher`.

## Résultat et ce que j’ai appris

- Les comptes des anciens administrateurs doivent être supprimés le jour de leur départ : un compte oublié est une porte ouverte.
- Un dossier d’upload ne doit jamais pouvoir exécuter de code.
- Les logs Apache permettent de retrouver comment l’attaquant est entré, à condition de les conserver.

## Pistes d’amélioration

- Remplacer l’IDS maison par un outil dédié (AIDE, Wazuh).
- Centraliser les logs pour les garder même si un serveur est compromis.
