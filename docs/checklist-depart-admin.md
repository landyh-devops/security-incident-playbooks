# Checklist de départ d'un administrateur

- [ ] Lister ses comptes sur tous les serveurs (`scripts/audit_users.sh`).
- [ ] Désactiver puis supprimer ses comptes : `usermod -L <user>`, puis `userdel -r <user>` après vérification de ses fichiers.
- [ ] Retirer ses clés SSH de **tous** les `authorized_keys`, y compris ceux de root et des comptes de service.
- [ ] Le retirer des groupes sudo et des règles `/etc/sudoers.d/`.
- [ ] Vérifier ses tâches cron et ses processus encore actifs.
- [ ] Changer les mots de passe partagés qu'il connaissait (root, bases de données, panneaux d'administration, équipements réseau).
- [ ] Faire tourner les clés et tokens d'API (cloud, sauvegardes, supervision).
- [ ] Révoquer ses accès VPN et aux consoles externes (hébergeur, DNS, registrar).
- [ ] Garder une trace écrite des actions et de la date.
