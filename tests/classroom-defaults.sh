#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
for profile in basic advanced doctrine api-jwt; do
  name="test_${profile//-/_}"
  bash "$ROOT/script.sh" --name "$name" --profile "$profile" --target "$TMP" --no-install
  dir="$TMP/$name"
  if [[ "$profile" != basic ]]; then
    grep -Fxq 'DATABASE_USERNAME=mvc_app' "$dir/.env"
  fi
  test ! -e "$dir/vendor"
  test "$(stat -c '%a' "$dir/.env")" = 600
  test "$(stat -c '%a' "$dir")" = 700
  test ! -e "$dir/.env.bak"
  git -C "$dir" init -q
  for private in .env .env.local .env.test var/database.sqlite; do
    git -C "$dir" check-ignore -q "$private"
  done
  if git -C "$dir" check-ignore -q .env.example; then exit 1; fi
done

# L'installation automatique doit aussi fonctionner avec les plugins et scripts désactivés.
bash "$ROOT/script.sh" --name test_auto --profile basic --target "$TMP"
test -f "$TMP/test_auto/composer.lock"
test -f "$TMP/test_auto/vendor/autoload.php"

# Vérifier l'écriture et la relecture d'un secret éphémère avec des caractères spéciaux.
cd "$TMP/test_advanced"
composer install --no-plugins --no-scripts --no-interaction --prefer-dist
sample="$(php -r 'echo bin2hex(random_bytes(16)), chr(36), chr(123), "HOME}", chr(34), chr(92), " # ";')"
printf '%s' "$sample" | php "$ROOT/bin/write-secrets.php" "$PWD/.env" advanced yes
printf '%s' "$sample" | php -r '
    require "vendor/autoload.php";
    $env = Dotenv\Dotenv::parse(file_get_contents(".env"));
    exit(hash_equals(stream_get_contents(STDIN), $env["DATABASE_PASSWORD"]) ? 0 : 1);
'
echo 'Classroom defaults OK'
