# Comptes utilisateurs avec Doctrine ORM

L’entité [User](src/Entity/User.php) correspond à la table `user`. [UserRepository](src/Repository/UserRepository.php) reçoit `EntityManagerInterface` par injection. Les formulaires d’inscription et de connexion utilisent ce repository. Les rôles, la session et la validation restent gérés par le profil Web.

## MySQL

Installer `pdo_mysql` et vérifier les variables `DATABASE_*` du fichier `.env`. Sous Laragon, le compte MySQL local par défaut est `root`. Sur un serveur partagé, utiliser un compte applicatif dédié et réserver les opérations de schéma à un autre compte, dans un [terminal séparé](https://github.com/mithridatem/mvc_script_generator/blob/main/docs/securite-tp.md#4-cas-des-ateliers-doctrine).

- **Table user existante** — Conserver les lignes et les identifiants. Tester la connexion avec un compte existant. Ne pas relancer la création du schéma.
- **Nouvelle installation avec le script SQL** — Importer `db.sql` avec un compte autorisé à créer la base. La table est prête pour Doctrine.
- **Base vide déjà créée** — Pour découvrir le SQL de Doctrine, utiliser les deux commandes suivantes à la place de l’import.

```bash
php bin/doctrine orm:schema-tool:create --dump-sql
php bin/doctrine orm:schema-tool:create
```

Après initialisation, exécuter `php bin/doctrine orm:info` et vérifier que `App\Entity\User` est détectée.

Le mapping conserve `id_user`, `hash_password`, `img_profil`, `grant`, `created_at` et `updated_at`. La liste publique des utilisateurs exclut le mot de passe haché et les droits.

## Ancienne démonstration

Le profil ne crée plus de notes. Une mise à jour du générateur laisse les projets et les bases déjà créés intacts. Pour retirer l’ancienne table dans une base MySQL existante, contrôler la base sélectionnée et le contenu avant toute suppression.

```sql
SELECT DATABASE();
SELECT COUNT(*) FROM demo_note;
```

Seulement si les notes peuvent être supprimées ou après sauvegarde, exécuter manuellement `DROP TABLE IF EXISTS demo_note;`. Cette commande ne cible que l’ancienne table de démonstration.

## Vérification locale

```bash
php tests/doctrine_test.php
php tests/database_connection_test.php
```

Avec `pdo_sqlite`, ces tests utilisent des fichiers temporaires indépendants de la base configurée. Ils vérifient le schéma ORM et le schéma SQL historique, l’inscription, les doublons, la connexion, la modification et la suppression du compte de test.

## Aller plus loin

Le [tutoriel ManyToOne et ManyToMany](https://github.com/mithridatem/mvc_script_generator/blob/main/README.md#relations-doctrine-avec-manytoone-et-manytomany) propose de relier des livres à leur éditeur et à leurs catégories sur une base d’exercice MySQL.
