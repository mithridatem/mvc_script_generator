# Préparer les postes du TP MVC

## 1. Choisir l’environnement

- **Basic** fonctionne sans base. Pour découvrir le MVC, commencez par ce profil.
- **SQLite** convient aux exercices individuels sans serveur SQL. Gardez le fichier sous `var/`, dans un dossier privé. Ne communiquez pas de mot de passe MySQL au groupe.
- **MySQL** convient aux exercices de gestion des comptes et des droits. L’exemple ci-dessous suppose un serveur MySQL 8.0.18 ou supérieur sur le poste du stagiaire et une base d’exercice neuve.

## 2. Préparer MySQL

**Laragon sur un poste individuel isolé.** Démarrez MySQL et créez une base d’exercice vide avec `CREATE DATABASE tp01 CHARACTER SET utf8mb4;` si elle n’existe pas encore. Le générateur utilise `root` par défaut avec MySQL sur `127.0.0.1`, `localhost` ou `::1`. Passez directement à l’étape 3. Réservez ce réglage aux postes de TP sans données sensibles.

### Variante avec un compte dédié

Sur **un poste individuel**, le formateur crée la base dédiée `tp01` et le compte local `mvc_app`. Utiliser une session SQL d’administration privée. Le mot de passe aléatoire retourné par MySQL doit être transmis uniquement au stagiaire concerné et ne doit pas apparaître dans les supports ou les captures.

```sql
CREATE DATABASE tp01 CHARACTER SET utf8mb4;
CREATE USER 'mvc_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT, INSERT, UPDATE, DELETE ON tp01.* TO 'mvc_app'@'localhost';
SHOW GRANTS FOR 'mvc_app'@'localhost';
```

Le compte ne peut travailler que sur les données de `tp01`. Pour une séance limitée à l’inscription et à la connexion, les droits `SELECT` et `INSERT` suffisent. Ne pas rejouer le bloc si le compte ou la base existe déjà. Vérifier les droits existants avant toute réutilisation.

Sur **un serveur partagé**, prévoir une base et un utilisateur différents par stagiaire, par exemple `tp01` et `mvc01`, puis `tp02` et `mvc02`. Remplacer `localhost` par l’hôte client autorisé, configurer le transport sécurisé avec l’administrateur et adapter `--db-host`, `--db-user` et `--db-name`. Ne pas partager le compte d’administration. Les exemples locaux ne configurent pas TLS pour un serveur distant.

Avec MariaDB ou une autre version de MySQL, créer le compte via l’outil d’administration et son générateur de mot de passe. Conserver le même périmètre de droits.

## 3. Créer le projet côté stagiaire

Depuis un dossier personnel, choisir une seule commande du [README](../README.md#2-créer-et-lancer-un-projet). Sous Laragon, utiliser `--db-name tp01` et ajouter `--configure-db` si le compte local a un mot de passe. Pour la variante avec un compte dédié, utiliser `--db-name tp01 --db-user mvc_app --configure-db` et saisir le mot de passe applicatif. Le générateur écrit la configuration dans `.env`. Il ne crée ni la base ni les utilisateurs MySQL.

Si le TP utilise le schéma historique, le formateur initialise la table `user` depuis **le modèle de confiance du générateur**, avec un compte habilité. Vérifier que la base sélectionnée est bien `tp01`. Le script `db.sql` généré contient les instructions de création et de sélection de la base. Ne jamais exécuter sous un compte privilégié un script remis par un stagiaire. Pour les comptes Web et API, le formateur peut aussi exécuter uniquement le bloc `CREATE TABLE` du modèle vérifié dans la base dédiée.

## 4. Cas des ateliers Doctrine

Pour le premier lancement, utiliser le schéma historique ou créer la table avec Doctrine sur une base vide. Choisir une seule méthode.

**Sous Laragon avec `root` en local**, vérifiez la base ciblée dans `.env`. Sur une base vide, examinez `php bin/doctrine orm:schema-tool:create --dump-sql`, puis lancez `php bin/doctrine orm:schema-tool:create` dans le même terminal. Passez ensuite à l’étape 5.

### Variante avec des droits séparés

Pour permettre aux stagiaires de manipuler le schéma dans une base **jetable** sans changer le compte de l’application, le formateur peut créer ce second utilisateur. Ces droits sont propres à l’atelier de création de tables et de relations.

```sql
CREATE USER 'mvc_schema'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT, CREATE, ALTER, INDEX, REFERENCES ON tp01.* TO 'mvc_schema'@'localhost';
```

Ouvrir un terminal distinct dans le projet pour les commandes de schéma. Les variables de processus priment sur `.env`. Saisir le mot de passe du compte de schéma à l’invite. Ne pas lancer le serveur Web dans ce terminal.

**Git Bash, Linux ou macOS**

```bash
export DATABASE_USERNAME=mvc_schema
IFS= read -rs -p "Mot de passe du compte de schéma : " DATABASE_PASSWORD
printf '\n'
export DATABASE_PASSWORD
php bin/doctrine orm:info
```

**PowerShell**

```powershell
$env:DATABASE_USERNAME = 'mvc_schema'
$credential = Get-Credential -UserName mvc_schema -Message 'Compte de schéma du TP'
$env:DATABASE_PASSWORD = $credential.GetNetworkCredential().Password
php bin/doctrine orm:info
```

Sur une base vide, afficher `php bin/doctrine orm:schema-tool:create --dump-sql`, puis appliquer avec `php bin/doctrine orm:schema-tool:create` après contrôle. Pour ajouter les relations sur la base de TP, examiner le SQL de mise à jour avant exécution. Ne pas accorder de droits globaux ou de suppression de tables pour contourner un échec.

Fermer ce terminal après les opérations de schéma. Utiliser le terminal habituel pour les tests applicatifs et `php -S 127.0.0.1:8000 -t public`. En fin de séance, le formateur peut verrouiller le compte de schéma dédié avec `ALTER USER 'mvc_schema'@'localhost' ACCOUNT LOCK;` après fermeture des connexions.

## 5. Contrôler les projets avant remise

- Vérifier les dépendances dans le projet avec `composer audit --locked` et `composer check-platform-reqs`. Conserver le verrou de versions de l’application.
- Lors d’une reprise de projet, examiner `composer.json` et `composer.lock`, puis installer sans privilèges avec `composer install --no-scripts --no-plugins`. Pour les travaux non vérifiés, utiliser un environnement isolé sans secrets du centre.
- Vérifier que `git check-ignore .env` renvoie `.env`, puis que `git ls-files -- .env` ne renvoie rien. Une archive ZIP manuelle peut inclure des fichiers ignorés par Git.
- Pour un projet existant, adapter si nécessaire les paramètres de connexion locaux. La mise à jour du générateur ne change pas les projets précédents.

Références : [OWASP — sécurité des bases](https://cheatsheetseries.owasp.org/cheatsheets/Database_Security_Cheat_Sheet.html), [comptes MySQL](https://dev.mysql.com/doc/refman/8.4/en/create-user.html), [Composer et privilèges](https://getcomposer.org/doc/faqs/how-to-install-untrusted-packages-safely.md).
