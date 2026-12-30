# Protéger un dossier d'upload

Créer le fichier de mots de passe, **hors** du dossier web :

```bash
sudo htpasswd -c /etc/apache2/.htpasswd-uploads admin_uploads
sudo chmod 640 /etc/apache2/.htpasswd-uploads
sudo chown root:www-data /etc/apache2/.htpasswd-uploads
```

Copier `uploads.htaccess` en `.htaccess` dans le dossier d'upload, puis tester :

```bash
curl -I https://www.example.com/uploads/test.php    # doit répondre 401 ou 403
```

Si les fichiers doivent rester publics (images d'un site), garder seulement le bloc 1 qui interdit l'exécution de PHP.
