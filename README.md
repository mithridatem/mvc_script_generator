# Générateur MVC PHP

Choisissez un profil, créez votre projet avec `mvc`, puis lancez le serveur PHP depuis le dossier généré.

| Je veux… | Profil | Accès aux données |
|---|---|---|
| Découvrir les routes, les contrôleurs et les vues PHP | [`basic`](#basic) | Aucune base requise |
| Développer un site avec inscription, connexion et sessions | [`advanced`](#advanced) | PDO et requêtes SQL |
| Développer le même site avec des entités et un ORM | [`doctrine`](#créer-un-projet-doctrine-avec-mysql) | Doctrine ORM 3 |
| Créer une API JSON avec authentification par jeton | [`api-jwt`](#api-jwt) | PDO et JWT |

[Sécurité des TP](SECURITY.md) · [Préparation des postes](docs/securite-tp.md)

**Première utilisation ?** Commencez par `basic`. Pour les autres profils, consultez d’abord [la préparation de MySQL](#préparer-mysql-pour-les-trois-autres-profils).

## 1. Installer le générateur

Prévoyez **PHP 8.2 ou supérieur**, **Composer 2** et **Bash**. Sous Windows, installez Git for Windows. Vous pouvez ensuite utiliser PowerShell ou Git Bash. Sous Linux et macOS, ouvrez votre terminal habituel.

```bash
composer global require mithridatem/mvc-script-generator
mvc --help
```

Pour mettre à jour une installation existante, utilisez `composer global update mithridatem/mvc-script-generator`.

Si `mvc` est introuvable, ajoutez au `PATH` le dossier indiqué par `composer global config bin-dir --absolute`. Consultez le [guide d’installation par terminal](docs/installation-composer.md) pour les commandes détaillées.

## 2. Créer et lancer un projet

Ouvrez le dossier qui accueillera le projet et **choisissez un seul exemple**. Exécutez les commandes ligne par ligne pour répondre aux invites. Le générateur crée le sous-dossier, prépare le fichier local `.env` et lance `composer install --no-plugins --no-scripts`. Il refuse d’écraser un dossier existant.

Pour choisir le profil en mode interactif, tapez `mvc` et suivez les invites. Dans ce cas, adaptez les noms de dossier et de base des exemples et renseignez le mot de passe dans `.env`.

### Basic

```bash
mvc --profile basic --name demo_basic
cd demo_basic
php -S 127.0.0.1:8000 -t public
```

Ouvrez [le formulaire de bienvenue](http://127.0.0.1:8000/bonjour) et saisissez votre prénom. Ce profil fonctionne sans MySQL.

### Préparer MySQL pour les trois autres profils

**Avec Laragon sur un poste individuel**, démarrez MySQL et créez une base de TP vide nommée `tp01`. Les commandes ci-dessous utilisent `root` sur `127.0.0.1:3306`. Si votre compte local a un mot de passe, ajoutez `--configure-db` à la commande `mvc`. Sinon, laissez `DATABASE_PASSWORD` vide. Le générateur ne crée ni compte ni base MySQL.

Vérifiez que `php --ri pdo_mysql` affiche le pilote. **Sur un serveur partagé**, utilisez [un compte dédié](docs/securite-tp.md) et ajoutez par exemple `--db-host serveur-tp --db-user mvc_app --configure-db`. Adaptez le nom de la base et les identifiants aux valeurs reçues. Pour travailler sans serveur MySQL, voir [la variante SQLite](#3-personnaliser-la-génération).

### Advanced

```bash
mvc --profile advanced --name demo_web --db-name tp01
cd demo_web
php -S 127.0.0.1:8000 -t public
```

Si la table `user` est absente, importez le fichier `db.sql` du projet dans MySQL avant le premier essai. Ouvrez [l’inscription](http://127.0.0.1:8000/register), créez un compte puis testez [la connexion](http://127.0.0.1:8000/login).

### Créer un projet Doctrine avec MySQL

```bash
mvc --profile doctrine --name demo_orm --db-name tp01
cd demo_orm
php bin/doctrine orm:info
```

La commande `orm:info` doit afficher `App\Entity\User`. Si la table `user` existe, conservez vos comptes. Sur une base vide sous Laragon, lancez `php bin/doctrine orm:schema-tool:create` **avant de démarrer le serveur PHP**. Si les droits sont séparés, suivez [la procédure du compte de schéma](docs/securite-tp.md#4-cas-des-ateliers-doctrine). Ne cumulez pas cette procédure avec l’import de `db.sql`.

Démarrez ensuite le serveur avec `php -S 127.0.0.1:8000 -t public`. Testez [l’inscription](http://127.0.0.1:8000/register) et [la connexion](http://127.0.0.1:8000/login). Pour ajouter des entités, poursuivez avec le [tutoriel ManyToOne et ManyToMany](#relations-doctrine-avec-manytoone-et-manytomany).

### API-JWT

```bash
mvc --profile api-jwt --name demo_api --db-name tp01
cd demo_api
php -S 127.0.0.1:8000 -t public
```

Si la table `user` est absente, importez le fichier `db.sql` du projet dans MySQL. Ouvrez [la route protégée /api/profile](http://127.0.0.1:8000/api/profile). **Sans jeton, la réponse HTTP 401 est attendue.** Le script SQL ne crée aucun compte de démonstration.

Pour réutiliser un compte de test créé avec `advanced`, utilisez la même base de TP sans réimporter `db.sql`. Le compte doit avoir le rôle `ROLE_USER`. Envoyez son adresse et son mot de passe en JSON à `POST /api/login`, puis le jeton reçu à `GET /api/profile`. Voir les [exemples de requêtes](templates/api-jwt/README.md#requêtes).

---

**Pour arrêter le serveur**, appuyez sur `Ctrl+C`. Avant de créer un autre projet dans le même dossier parent, remontez avec `cd ..`. Chaque projet contient un guide dans `docs/guide-utilisation.md`. Gardez `.env` hors de Git, notamment le mot de passe MySQL et le secret JWT généré automatiquement.

## 3. Personnaliser la génération

| Option | Utilisation |
|---|---|
| `--target "Mes projets"` | Choisir un dossier parent existant. |
| `--no-install` | Reporter l’installation des dépendances. Exécuter ensuite `composer install --no-plugins --no-scripts` dans le projet. |
| `--db-driver mysql`, `pgsql` ou `sqlite` | Choisir le moteur. MySQL est utilisé par défaut. |
| `--db-name bibliotheque` | Choisir une base différente du nom du projet, par exemple pour réutiliser les comptes Web dans l’API. |
| `--db-host`, `--db-port`, `--db-user` | Adapter la connexion au serveur. MySQL utilise `root` sur `127.0.0.1`, `localhost` ou `::1`. MySQL distant et PostgreSQL utilisent `mvc_app`. |
| `--configure-db` | Saisir le mot de passe sans l’afficher. Sans cette option, `DATABASE_PASSWORD` reste vide dans `.env`. |

<details>
<summary>Utiliser SQLite ou PostgreSQL</summary>

**SQLite** nécessite `pdo_sqlite`. Avec Doctrine, la commande suivante initialise le fichier `var/database.sqlite` sans serveur SQL.

```bash
mvc --profile doctrine --name demo_sqlite --db-driver sqlite
cd demo_sqlite
php bin/doctrine orm:schema-tool:create
php -S 127.0.0.1:8000 -t public
```

Avec `advanced` et `api-jwt`, importez `database/sqlite.sql` dans le fichier indiqué par `DATABASE_PATH`. Omettez `--configure-db` pour SQLite.

**PostgreSQL** nécessite `pdo_pgsql`. Utilisez `--db-driver pgsql`, créez la base et importez `database/postgresql.sql` pour les comptes. Le port par défaut est 5432. Voir `docs/databases.md` dans le projet généré.

</details>

<details>
<summary>Architecture, sécurité et tests du générateur</summary>

Les profils `advanced`, `doctrine` et `api-jwt` utilisent [le routeur](https://github.com/evaluationWeb/router-librairie), la validation des DTO, [l’injection de dépendances](https://github.com/mithridatem/autowiring-library) et un point d’entrée `public/index.php` qui démarre `App\Kernel\Application`. Le profil `basic` fonctionne sans conteneur. Les profils `advanced` et `doctrine` partagent les templates HTML et la [protection CSRF](templates/advanced/docs/csrf-strategies.md) par session ou jeton signé.

Le serveur intégré de PHP est réservé au développement. Les profils `advanced`, `doctrine` et `api-jwt` utilisent `.env` en développement et `.env.test` pour les tests. En production, configurez `APP_ENV=prod` et les secrets sur le serveur. Voir le [guide des environnements](templates/advanced/docs/environments.md).

Le générateur copie `templates/advanced` puis applique les fichiers de `templates/doctrine` avant de personnaliser le projet. Ce complément reprend [mvc_starter au commit 6f1b090](https://github.com/mithridatem/mvc_starter/tree/6f1b0905966c045ab237338f0cc9ad5df447e3b3). Lors des évolutions Web, vérifier aussi les fichiers communs remplacés par ce profil.

Depuis la racine du dépôt du générateur, dans Bash, exécutez les tests souhaités.

```bash
bash tests/smoke-local-cli.sh
bash tests/smoke-composer-global.sh
bash tests/smoke-basic.sh
bash tests/smoke-advanced.sh
bash tests/smoke-doctrine.sh
# Ajouter --install pour tester les comptes et les deux modes d’initialisation avec pdo_sqlite.
bash tests/smoke-api-jwt.sh
bash tests/smoke-database-drivers.sh
```

Dans un projet Doctrine, `php tests/doctrine_test.php` utilise une base SQLite temporaire. Pour tester la connexion MySQL réelle, utilisez les formulaires du site.

</details>

<details>
<summary>Mise à jour, installation locale et test avant publication</summary>

**Mettre à jour la commande globale** et vérifier la version installée avec [Composer](https://packagist.org/packages/mithridatem/mvc-script-generator).

```bash
composer global update mithridatem/mvc-script-generator
composer global show mithridatem/mvc-script-generator
```

Les projets déjà créés restent inchangés. Si PowerShell lance WSL, consultez le [dépannage Windows](docs/installation-composer.md#powershell-sous-windows). La version `v1.7.0` utilise encore l’ancien lanceur.

**Tester la version du dépôt** sans attendre un nouveau tag. Depuis la racine du clone, lancez par exemple les commandes suivantes. Le projet sera créé à côté du dépôt.

```bash
php bin/mvc --profile basic --name essai_local --target ..
cd ../essai_local
php -S 127.0.0.1:8000 -t public
```

Pour les autres profils, remplacez `mvc` par `php bin/mvc` et ajoutez `--target ..` à la commande de création. Le point d’entrée historique `bash script.sh` reste disponible.

Pour installer un lanceur Bash local, exécutez `bash install-local.sh` depuis le clone, ajoutez `~/.local/bin` au `PATH` et conservez le dépôt à son emplacement. Voir [la migration vers Composer](docs/installation-composer.md#3-migrer-depuis-lancien-installateur-bash) si les deux lanceurs coexistent.

</details>

## Relations Doctrine avec ManyToOne et ManyToMany

Dans cet atelier, deux livres partagent le même éditeur. Les deux appartiennent à la catégorie PHP et l’un appartient aussi à la catégorie SQL. On va enregistrer ces objets, les relire avec Doctrine, puis retrouver **trois associations** dans MySQL.

| Règle métier | Mapping sur `Book` | Stockage dans MySQL |
|---|---|---|
| Un livre a exactement un éditeur. Un éditeur peut publier plusieurs livres. | `ManyToOne` sur `$publisher` | `book.publisher_id` référence `publisher.id` |
| Un livre peut avoir plusieurs catégories. Une catégorie peut regrouper plusieurs livres. | `ManyToMany` sur `$categories` | `book_category` relie `book.id` et `category.id` |

### 1. Préparer un projet d’exercice

Utiliser une **base MySQL dédiée à l’atelier**. Si vous avez déjà un projet Doctrine avec la table `user`, passez à l’étape 2. Sinon, préparez une base vide et générez le projet depuis le dossier parent. Cet exemple reprend la configuration Laragon avec `tp01`.

```bash
mvc --profile doctrine --name atelier_relations --db-name tp01
cd atelier_relations
```

Sous Laragon ou dans un [terminal réservé au compte de schéma](docs/securite-tp.md#4-cas-des-ateliers-doctrine) si les droits sont séparés, exécutez `php bin/doctrine orm:schema-tool:create` sur la base vide. Conservez la table `user` ainsi créée. Tous les chemins suivants sont relatifs à la racine du projet généré.

### 2. Créer les entités Publisher et Category

Créer un fichier par classe. Chaque éditeur et chaque catégorie possèdent un identifiant généré et un nom unique dans leur table.

#### `src/Entity/Publisher.php`

```php
<?php

declare(strict_types=1);

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'publisher')]
class Publisher
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    public function __construct(
        #[ORM\Column(length: 100, unique: true)]
        private string $name
    ) {}

    public function getName(): string
    {
        return $this->name;
    }
}
```

#### `src/Entity/Category.php`

```php
<?php

declare(strict_types=1);

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'category')]
class Category
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    public function __construct(
        #[ORM\Column(length: 100, unique: true)]
        private string $name
    ) {}

    public function getName(): string
    {
        return $this->name;
    }
}
```

### 3. Déclarer les deux relations dans Book

Pour l’éditeur, le constructeur reçoit un objet `Publisher`. Doctrine utilise son identifiant pour remplir `publisher_id`. L’option `nullable: false` rend l’éditeur obligatoire.

Pour les catégories, le constructeur initialise une collection vide. Chaque ajout à cette collection prépare une ligne dans `book_category`. Doctrine crée cette table de liaison à partir du mapping, sans classe `BookCategory` à écrire.

#### `src/Entity/Book.php`

```php
<?php

declare(strict_types=1);

namespace App\Entity;

use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'book')]
class Book
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Publisher::class)]
    #[ORM\JoinColumn(name: 'publisher_id', referencedColumnName: 'id', nullable: false)]
    private Publisher $publisher;

    /** @var Collection<int, Category> */
    #[ORM\ManyToMany(targetEntity: Category::class)]
    #[ORM\JoinTable(name: 'book_category')]
    #[ORM\JoinColumn(name: 'book_id', referencedColumnName: 'id')]
    #[ORM\InverseJoinColumn(name: 'category_id', referencedColumnName: 'id')]
    private Collection $categories;

    public function __construct(
        #[ORM\Column(length: 150)]
        private string $title,
        Publisher $publisher
    ) {
        $this->publisher = $publisher;
        $this->categories = new ArrayCollection();
    }

    public function addCategory(Category $category): void
    {
        if (!$this->categories->contains($category)) {
            $this->categories->add($category);
        }
    }

    public function getPublisher(): Publisher
    {
        return $this->publisher;
    }

    /** @return Collection<int, Category> */
    public function getCategories(): Collection
    {
        return $this->categories;
    }
}
```

**Pourquoi les deux relations sont-elles dans `Book` ?** L’application a besoin de retrouver l’éditeur et les catégories depuis un livre. Ces relations sont unidirectionnelles. Ici, `Book` est le côté propriétaire des deux relations. Doctrine observe donc les modifications de `$publisher` et de `$categories` sur le livre.

Dans la table de liaison, `JoinColumn` désigne la clé du livre et `InverseJoinColumn` celle de la catégorie. Le couple `(book_id, category_id)` forme la clé primaire. La méthode `addCategory()` évite également d’ajouter deux fois le même objet dans la collection PHP.

### 4. Contrôler le SQL et ajouter les tables

Si les droits sont séparés, utilisez le [terminal du compte de schéma](docs/securite-tp.md#4-cas-des-ateliers-doctrine) pour cette étape uniquement.

```bash
php bin/doctrine orm:info
php bin/doctrine orm:schema-tool:update --dump-sql
```

La console doit détecter `User`, `Publisher`, `Category` et `Book`. Chercher dans le SQL les quatre créations de tables (`publisher`, `category`, `book`, `book_category`) et les trois clés étrangères. L’ordre des requêtes peut varier.

**Avant d’appliquer le SQL**, vérifier `DATABASE_NAME` et les modifications proposées. Si Doctrine prévoit de supprimer une table ou de modifier des données à conserver, arrêter ici. Sur la base d’exercice, après vérification, exécuter les commandes suivantes.

```bash
php bin/doctrine orm:schema-tool:update --force
php bin/doctrine orm:validate-schema
```

`create` sert à initialiser une base vide. Ici, la table `user` existe déjà, donc `update` calcule les différences. Pour une base partagée ou en production, préparer une migration revue et versionnée.

### 5. Enregistrer et relire les relations

Si vous avez changé de terminal, revenez à celui du compte applicatif avant d’exécuter le script.

Créer `relations.php` à la racine du projet, à côté de `composer.json` et hors du dossier `public`. Ce script réutilise le conteneur de l’application. Exécuter `persist()` pour chacun des cinq nouveaux objets car les relations ne déclarent pas de persistance en cascade.

#### `relations.php`

```php
<?php

declare(strict_types=1);

use App\Entity\Book;
use App\Entity\Category;
use App\Entity\Publisher;
use App\Kernel\EnvironmentLoader;
use Doctrine\ORM\EntityManagerInterface;
use Mithridatem\Autowiring\Container;

require __DIR__ . '/vendor/autoload.php';

(new EnvironmentLoader())->load(__DIR__);
$container = (new Container())->load(__DIR__ . '/config/service.php');
$em = $container->get(EntityManagerInterface::class);

if ($em->getRepository(Publisher::class)->findOneBy(['name' => 'Éditions du Canal'])) {
    exit("Exemple déjà inséré. Vérifiez les lignes avec la requête SQL du guide.\n");
}

$publisher = new Publisher('Éditions du Canal');
$php = new Category('PHP');
$sql = new Category('SQL');
$web = new Book('Développer en PHP', $publisher);
$data = new Book('PHP et les données', $publisher);

$web->addCategory($php);
$data->addCategory($php);
$data->addCategory($sql);
$data->addCategory($sql); // Le même objet ne doit être ajouté qu'une fois.

foreach ([$publisher, $php, $sql, $web, $data] as $entity) {
    $em->persist($entity);
}
$em->flush();
$em->clear();

$book = $em->getRepository(Book::class)->findOneBy(['title' => 'PHP et les données']);
if ($book === null) {
    throw new RuntimeException('Livre introuvable.');
}
echo $book->getPublisher()->getName(), PHP_EOL;
$names = [];
foreach ($book->getCategories() as $category) {
    $names[] = $category->getName();
}
sort($names);
echo implode(', ', $names), PHP_EOL;
```

```bash
php relations.php
```

Au premier lancement, le terminal doit afficher ces deux lignes.

```text
Éditions du Canal
PHP, SQL
```

`flush()` enregistre les objets et les associations. `clear()` détache ensuite les objets gérés. La recherche par titre oblige Doctrine à relire le livre depuis la base. Le script s’arrête si l’éditeur de démonstration existe déjà.

### 6. Vérifier les associations dans MySQL

Dans la base de l’atelier, exécuter cette requête avec le client MySQL ou phpMyAdmin.

```sql
SELECT b.title AS livre, p.name AS editeur, c.name AS categorie
FROM book AS b
JOIN publisher AS p ON p.id = b.publisher_id
JOIN book_category AS bc ON bc.book_id = b.id
JOIN category AS c ON c.id = bc.category_id
ORDER BY b.title, c.name;
```

| livre | editeur | categorie |
|---|---|---|
| Développer en PHP | Éditions du Canal | PHP |
| PHP et les données | Éditions du Canal | PHP |
| PHP et les données | Éditions du Canal | SQL |

Le second livre apparaît deux fois parce qu’il est lié à deux catégories. Vérifier que la table `book` contient seulement deux lignes et que `book_category` en contient trois.

**Exercice.** Ajouter une troisième catégorie au premier livre en le recherchant avec `findOneBy()`. Appeler `persist()` sur la nouvelle catégorie, puis `addCategory()` sur le livre et `flush()`. La jointure doit maintenant renvoyer quatre lignes, toujours pour deux livres.
