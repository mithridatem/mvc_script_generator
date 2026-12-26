#!/usr/bin/env bash
# Exécuté par scaffold.yml dans le projet MySQL temporaire après les tests User.
set -euo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${DATABASE_NAME:-}" == mvcuserorm ]] || exit 1
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Extraire uniquement les quatre exemples attendus, sans écraser un fichier.
for file in src/Entity/Publisher.php src/Entity/Category.php src/Entity/Book.php relations.php; do
  test ! -e "$file"
  awk -v file="$file" '
    $0 == "#### `" file "`" { heading = 1 }
    heading && /^```php$/ { code = 1; next }
    code && /^```$/ { exit }
    code { print }
  ' "$ROOT/README.md" > "$file"
  test -s "$file"
  php -l "$file"
done

(
export DATABASE_USERNAME=mvc_schema DATABASE_PASSWORD="$SCHEMA_PASSWORD"
php bin/doctrine orm:info
php bin/doctrine orm:schema-tool:update --dump-sql
php bin/doctrine orm:schema-tool:update --force
php bin/doctrine orm:validate-schema
)
unset SCHEMA_PASSWORD
export MYSQL_PWD="$DATABASE_PASSWORD"
php tests/doctrine_test.php
result="$(php relations.php)"
printf '%s\n' "$result"
[[ "$result" == $'Éditions du Canal\nPHP, SQL' ]]

counts="$(mysql -u "$DATABASE_USERNAME" -N -B "$DATABASE_NAME" -e '
  SELECT (SELECT COUNT(*) FROM publisher), (SELECT COUNT(*) FROM book),
         (SELECT COUNT(*) FROM category), (SELECT COUNT(*) FROM book_category);')"
[[ "$counts" == $'1\t2\t2\t3' ]]

query="$(awk '
  /^### 6\. Vérifier les associations dans MySQL/ { section = 1 }
  section && /^```sql$/ { code = 1; next }
  code && /^```$/ { exit }
  code { print }
' "$ROOT/README.md")"
test -n "$query"
rows="$(mysql --default-character-set=utf8mb4 -u "$DATABASE_USERNAME" -N -B "$DATABASE_NAME" -e "$query")"
printf '%s\n' "$rows"
[[ "$rows" == $'Développer en PHP\tÉditions du Canal\tPHP\nPHP et les données\tÉditions du Canal\tPHP\nPHP et les données\tÉditions du Canal\tSQL' ]]
