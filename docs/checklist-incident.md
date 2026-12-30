# Checklist de réponse à incident

## 1. Constater
- [ ] Noter l'heure, le symptôme et qui a signalé le problème.
- [ ] Prendre une copie des informations avant de modifier quoi que ce soit : processus (`ps auxf`), connexions (`ss -tunap`), logs.

## 2. Contenir
- [ ] Isoler si nécessaire : bloquer l'IP de l'attaquant, couper le service exposé.
- [ ] Arrêter le processus malveillant (`kill -9 <PID>`) après avoir noté son binaire.
- [ ] Désactiver le compte compromis (`usermod -L <user>`).

## 3. Éradiquer
- [ ] Supprimer les fichiers malveillants et les tâches planifiées ajoutées (`crontab -l -u <user>`, `/etc/cron.*`).
- [ ] Vérifier les clés SSH autorisées et les comptes sudo (`scripts/audit_users.sh`).
- [ ] Corriger la faille d'origine (mise à jour, droits, dossier d'upload).

## 4. Rétablir
- [ ] Changer les mots de passe et clés concernés.
- [ ] Remettre le service en ligne et surveiller (`scripts/file_watcher.sh`, Fail2ban).

## 5. Tirer les leçons
- [ ] Rédiger un court rapport : chronologie, cause, actions, mesures pour éviter la récidive.
