#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir "$TMP/work dir"
cd "$TMP/work dir"
bash "$ROOT/bin/mvc" --profile doctrine --name DemoOrm --db-driver sqlite --no-install
bash "$ROOT/bin/mvc" --profile advanced --name DemoWeb --no-install
test ! -e DemoWeb/bin/doctrine
if grep -q 'doctrine/orm' DemoWeb/composer.json; then exit 1; fi
cd DemoOrm
test ! -d vendor
test -s src/Controller/LoginController.php
test -s src/Database/DoctrineFactory.php
test -s bin/doctrine
test -s DOCTRINE.md
test -s src/Entity/User.php
test ! -e src/Entity/Note.php
test ! -e src/Repository/NoteRepository.php
grep -Fq 'EntityManagerInterface' src/Repository/UserRepository.php
grep -Fq 'PDO $connect' ../DemoWeb/src/Repository/UserRepository.php
grep -Fqx 'DATABASE_DRIVER=sqlite' .env
grep -Fqx 'DATABASE_NAME=DemoOrm' .env
grep -Fqx '/var/doctrine/' .gitignore
grep -Fq 'training/demoorm' composer.json
grep -Fq 'doctrine/orm' composer.json
php -l bin/doctrine
if [[ "${1:-}" == "--install" ]]; then
  composer install --no-interaction --prefer-dist
  for test in tests/*_test.php; do php "$test"; done
  php tests/security/reproduce_repository_leak.php
  php bin/doctrine orm:schema-tool:create
  php bin/doctrine orm:validate-schema
fi
echo 'Profil Doctrine OK'
