#!/usr/bin/env bash
# Runner GitHub jetable uniquement. Les projets générés ne reçoivent pas ce script.
set -euo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${DATABASE_NAME:-}" == mvcuserorm ]] || exit 1
bash script.sh --name ci_doctrine --profile doctrine --db-driver mysql --no-install
cd ci_doctrine
composer install --no-interaction --prefer-dist --no-scripts --no-plugins
sudo systemctl start mysql
app_secret="$(php -r 'echo bin2hex(random_bytes(24));')"
schema_secret="$(php -r 'echo bin2hex(random_bytes(24));')"
echo "::add-mask::$app_secret"
echo "::add-mask::$schema_secret"

# L'administration est limitée à l'initialisation des deux bases sur ce runner.
MYSQL_PWD=root mysql -u root <<SQL
CREATE DATABASE mvcuserorm CHARACTER SET utf8mb4;
CREATE DATABASE mvcuserlegacy CHARACTER SET utf8mb4;
CREATE USER 'mvc_app'@'localhost' IDENTIFIED BY '$app_secret';
CREATE USER 'mvc_schema'@'localhost' IDENTIFIED BY '$schema_secret';
GRANT SELECT, INSERT, UPDATE, DELETE ON mvcuserorm.* TO 'mvc_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON mvcuserlegacy.* TO 'mvc_app'@'localhost';
GRANT SELECT, CREATE, ALTER, INDEX, REFERENCES ON mvcuserorm.* TO 'mvc_schema'@'localhost';
GRANT SELECT, CREATE, ALTER, INDEX, REFERENCES ON mvcuserlegacy.* TO 'mvc_schema'@'localhost';
SQL

export DATABASE_USERNAME=mvc_schema DATABASE_PASSWORD="$schema_secret"
php bin/doctrine orm:schema-tool:create
php bin/doctrine orm:validate-schema
sed -n '/^CREATE TABLE/,$p' db.sql | MYSQL_PWD="$schema_secret" mysql -u mvc_schema mvcuserlegacy
export DATABASE_USERNAME=mvc_app DATABASE_PASSWORD="$app_secret"
php tests/doctrine_test.php --mysql
php tests/doctrine_test.php --mysql --legacy
# Seules les commandes de schéma du tutoriel nécessitent le compte DDL.
SCHEMA_PASSWORD="$schema_secret" bash ../tests/readme-relations.sh
