# Profil Web avec Doctrine ORM

Les comptes et les sessions gardent leur fonctionnement initial. L’exemple `Note` utilise Doctrine ORM 3 sans Symfony Framework. Le conteneur crée l’EntityManager à la demande.

## Essayer Doctrine sans modifier sa base

Avec PHP 8.2 ou supérieur, Composer et pdo_sqlite, exécuter à la racine du dépôt

```bash
composer install
php tests/doctrine_test.php
```

Le test utilise un fichier SQLite temporaire et le supprime à la fin. Il crée une note, la relit, change son titre et la supprime. Les appels à `clear()` permettent de vérifier les valeurs réellement enregistrées.

## Explorer le mapping

Pour travailler sur une base SQLite **neuve et dédiée**, créer le dossier `var` si nécessaire et renseigner ces deux lignes dans le fichier local `.env` en environnement de développement.

```dotenv
DATABASE_DRIVER=sqlite
DATABASE_PATH=var/database.sqlite
```

```bash
php bin/doctrine orm:info
php bin/doctrine orm:schema-tool:create --dump-sql
php bin/doctrine orm:schema-tool:create
php bin/doctrine orm:validate-schema
```

La création du schéma se fait une seule fois sur la base de démonstration. Seule la table `demo_note` est mappée. Pour les comptes Web, exécuter aussi `sqlite3 var/database.sqlite < database/sqlite.sql` si le client SQLite est installé. Voir [le guide Web](README.md) pour les autres moteurs. Éviter les commandes de suppression ou de synchronisation globale sur une base partagée.

Comparer [les attributs de Note](src/Entity/Note.php) avec le SQL affiché. Injecter ensuite [NoteRepository](src/Repository/NoteRepository.php) dans un service. Le [conteneur](config/service.php) fournit `EntityManagerInterface` via [DoctrineFactory](src/Database/DoctrineFactory.php). PDO et Doctrine utilisent les mêmes variables DATABASE_* et deux connexions distinctes. Leurs transactions sont indépendantes.

La configuration prévoit aussi MySQL et PostgreSQL. Adapter le port et installer le pilote PDO correspondant. Pour un déploiement avec proxies classiques, générer les proxies avec `php bin/doctrine orm:generate-proxies` dans un dossier accessible en écriture. Cette démonstration ne configure pas Doctrine Migrations.

