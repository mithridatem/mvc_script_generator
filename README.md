# Générateur MVC PHP — Basic / Advanced Web / Doctrine / API JWT

Générateur pédagogique avec [mithridatem/router](https://github.com/evaluationWeb/router-librairie), la librairie de validation et [mithridatem/autowiring](https://github.com/mithridatem/autowiring-library).

| Profil | Objectif | Authentification |
|---|---|---|
| `basic` | MVC minimal, routing | Aucune |
| `advanced` | MVC Web avancé, DTO, services, repositories, middleware CSRF et RouteGroup | Session PHP + grants |
| `doctrine` | Web avancé avec Doctrine ORM 3, console et comptes User | Session PHP + grants |
| `api-jwt` | API REST JSON, JWT Firebase, middleware d'authentification et RouteGroup | Bearer JWT + grants |

Le profil `advanced` reprend [project_exemple/main](https://github.com/evaluationWeb/project_exemple/tree/main). Le profil `api-jwt` reprend [project_exemple/variant/api-jwt](https://github.com/evaluationWeb/project_exemple/tree/variant/api-jwt). Les adaptations propres au générateur sont conservées.

[Créer un projet Doctrine avec MySQL](#créer-un-projet-doctrine-avec-mysql) · [Tutoriel ManyToOne et ManyToMany](#relations-doctrine-avec-manytoone-et-manytomany)

## Prérequis

PHP 8.2+, Composer 2 et Bash. Sous Windows, installer Git for Windows et utiliser PowerShell ou Git Bash. Pour les fonctionnalités SQL, installer l'extension PDO du moteur choisi : `pdo_mysql`, `pdo_pgsql` ou `pdo_sqlite`. Le profil `basic` fonctionne sans base de données.

## Installation globale avec Composer (recommandée)

Le générateur est publié sur **[Packagist](https://packagist.org/packages/mithridatem/mvc-script-generator)**. Composer installe la commande `mvc`. Son lanceur PHP transmet les arguments au moteur Bash.

### Windows avec PowerShell

Installer **Git for Windows** avec PHP 8.2+ et Composer 2. Le lanceur PHP de `mvc` démarre directement le Bash fourni par Git. Vous pouvez rester dans Windows PowerShell 5.1 ou PowerShell 7 sans installer WSL.

```powershell
composer global require mithridatem/mvc-script-generator
$bin = composer global config bin-dir --absolute
$env:Path = "$bin;$env:Path"
Get-Command mvc
mvc --help
mvc --profile doctrine --name atelier_orm --db-driver mysql --configure-db
```

L’ajout au `Path` vaut pour le terminal courant. Pour le conserver, ajouter le dossier affiché par `composer global config bin-dir --absolute` au **Path utilisateur** de Windows et rouvrir PowerShell. Le fichier `mvc.bat` est créé par Composer.

Pour un dossier parent existant dont le chemin contient des espaces, utiliser par exemple `--target "C:\Mes projets"`. Si Git est installé dans un dossier personnalisé, consulter [le dépannage PowerShell](docs/installation-composer.md#powershell-sous-windows).

### Bash et Git Bash

```bash
composer global require mithridatem/mvc-script-generator
mvc --help
```

**Si `mvc` n'est pas reconnu**, ajouter le répertoire global `vendor/bin` de Composer au `PATH` de votre shell :

```bash
composer global config bin-dir --absolute
```

Sous **Windows avec Git Bash**, ouvrir `~/.bashrc` avec `nano ~/.bashrc` et ajouter **une seule fois** :

```bash
# Binaires Composer globaux — Git Bash Windows
COMPOSER_GLOBAL_BIN="$(composer global config bin-dir --absolute 2>/dev/null | tail -n 1)"
if [ -n "$COMPOSER_GLOBAL_BIN" ]; then
  COMPOSER_GLOBAL_BIN="$(cygpath -u "$COMPOSER_GLOBAL_BIN")"
  export PATH="$COMPOSER_GLOBAL_BIN:$PATH"
fi
```

Puis lancer :

```bash
source ~/.bashrc
hash -r
type -a mvc
mvc --help
```

Cela fonctionne également lorsque Composer est installé sous `AppData/Roaming/Composer` ; inutile d'inscrire un nom d'utilisateur Windows en dur. Pour Linux, macOS, les shells qui ne chargent pas `~/.bashrc` et la migration depuis l'ancienne installation locale, voir **[le guide complet d'installation et de configuration du PATH](docs/installation-composer.md)**.

```bash
# Créer un projet depuis le dossier courant
mvc --profile basic --name demo_basic
mvc --profile advanced --name demo_web
mvc --profile doctrine --name demo_orm --db-driver mysql --configure-db
mvc --profile api-jwt --name demo_api

# Mise à jour et désinstallation du générateur
composer global update mithridatem/mvc-script-generator
composer global remove mithridatem/mvc-script-generator
```

**Migration depuis `install-local.sh` :** vérifier `type -a mvc` ; l'ancien lanceur `~/.local/bin/mvc` peut prendre la priorité sur celui de Composer. Le retirer avec `rm ~/.local/bin/mvc` uniquement si vous avez décidé de ne plus utiliser l'installation locale. Ne pas supprimer le dossier `~/.local/bin` lui-même.

## Installation locale : commande `mvc` (sans Packagist)

Cloner le générateur **une seule fois** dans un dossier permanent :

```bash
git clone https://github.com/mithridatem/mvc_script_generator.git ~/tools/mvc_script_generator
cd ~/tools/mvc_script_generator
bash install-local.sh
```

Le script installe un petit lanceur dans `~/.local/bin/mvc`, pointant vers ce dépôt. **Conserver le dépôt à cet emplacement** : le lanceur utilise ses templates et le script de génération. Pour recevoir les évolutions, effectuer `git pull` dans ce dépôt (réinstaller seulement si tu le déplaces).

Si `mvc` n'est pas reconnu, ajouter ce dossier au `PATH` de Git Bash, Bash ou Zsh :

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Pour rendre le `PATH` permanent sous Linux/Bash, ajouter cette ligne dans `~/.bashrc` ; sous Zsh, l'ajouter à `~/.zshrc`. Sous Windows, utiliser **Git Bash** pour les commandes proposées.

### Git Bash sous Windows : conserver `mvc` après redémarrage

L'instruction `export PATH=...` ne s'applique qu'au terminal en cours. Pour retrouver la commande `mvc` dans chaque nouveau terminal Git Bash :

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

which mvc
mvc --help
```

Si `mvc` fonctionne après `source ~/.bashrc`, mais reste introuvable à l'ouverture d'un nouveau terminal, vérifier les fichiers de démarrage :

```bash
ls -la ~/.bashrc ~/.bash_profile
```

Git Bash peut être lancé comme un *login shell* et charger `~/.bash_profile`. Si ce fichier existe mais ne charge pas déjà `~/.bashrc`, ajouter **une seule fois** :

```bash
echo '[ -f ~/.bashrc ] && source ~/.bashrc' >> ~/.bash_profile
```

Fermer et rouvrir Git Bash, puis tester `mvc --help`. Avant d'ajouter des lignes, vérifier qu'elles ne sont pas déjà présentes pour éviter les doublons.

Pour distinguer un problème de `PATH` d'une installation incomplète :

```bash
ls -l ~/.local/bin/mvc
bash ~/.local/bin/mvc --help
```

Si ce dernier appel fonctionne mais pas `mvc --help`, le lanceur est installé ; il reste à rendre `~/.local/bin` accessible dans le `PATH` du nouveau terminal.

Depuis **n'importe quel dossier**, créer un projet dans le répertoire courant :

```bash
cd ~/projets
mvc --profile advanced --name bibliotheque
mvc --profile api-jwt --name api_books
mvc --profile basic --name projet_mvc
```

Ou choisir un dossier parent explicite avec `--target` (ce dossier doit exister) :

```bash
mvc --profile advanced --name bibliotheque --target ~/Documents/projets
```

Sans `--name`, le script demande le nom ; sans `--profile`, il propose le profil en mode interactif. Les anciennes commandes `bash script.sh ...` et toutes les options existantes fonctionnent toujours. L'installation **ne modifie pas** automatiquement les fichiers de configuration du shell.

Pour supprimer la commande locale : `rm ~/.local/bin/mvc`. Pour une destination personnalisée : `bash install-local.sh --bin-dir /chemin/vers/bin` (ajouter ensuite ce dossier au `PATH`). Le programme n'écrase pas une commande existante qu'il n'a pas installée.

## Utilisation et options

La commande `mvc` peut être utilisée depuis n'importe quel dossier après l'installation globale. Pour les contributeurs ayant cloné le dépôt, l'ancien point d'entrée `bash script.sh` reste disponible.

```bash
mvc --help
mvc --profile advanced --name demo_web --db-name demo_web
mvc --profile doctrine --name demo_doctrine --db-driver mysql --configure-db
mvc --profile api-jwt --name demo_api --db-name demo_api
```

Options communes : `--name`, `--profile`, `--target`, `--no-install`, `--db-driver`, `--db-host`, `--db-port`, `--db-name`, `--db-user`, `--configure-db`, `--help`.

Le script refuse l'écrasement d'un projet existant. Le choix `--db-driver mysql|pgsql|sqlite` définit `DATABASE_DRIVER` dans `.env` (MySQL par défaut) ; le port par défaut PostgreSQL est 5432. Pour les trois profils avec schéma SQL, le script personnalise `db.sql` (MySQL) et `DATABASE_*`. Avec `--configure-db` (hors SQLite), le mot de passe est demandé en mode interactif sans être affiché. Le projet `api-jwt` reçoit automatiquement un secret JWT distinct et aléatoire (`random_bytes(32)`) dans `.env`, ignoré de Git et de permissions `600`.

## Démarrage des profils basic, advanced et api-jwt

```bash
cd demo_api # ou demo_web / demo_basic
composer install
php -S 127.0.0.1:8000 -t public
```

Pour `advanced` et `api-jwt`, importer `db.sql` (MySQL/MariaDB), `database/postgresql.sql` ou `database/sqlite.sql` selon le driver choisi, puis vérifier `.env`. SQLite utilise `DATABASE_PATH=var/database.sqlite`. Consulter le README du projet généré.

## Créer un projet Doctrine avec MySQL

Le profil `doctrine` fournit une application Web avec inscription, connexion, sessions et protection CSRF. Doctrine ORM 3 enregistre les comptes dans la table `user` via [UserRepository](templates/doctrine/src/Repository/UserRepository.php).

### 1. Vérifier les outils

Installer d’abord le générateur en suivant l’une des procédures ci-dessus. Sous Windows, ouvrir **PowerShell** ou **Git Bash**. Démarrer MySQL et vérifier que le PHP du terminal dispose de `pdo_mysql`.

```bash
mvc --help
php --ri pdo_mysql
```

**Version du générateur.** La version `v1.6.0` utilise encore l’entité de démonstration `Note`. Pour connaître la version installée avec Composer, exécuter `composer global show mithridatem/mvc-script-generator`. Avec une copie locale du dépôt contenant `templates/doctrine/src/Entity/User.php`, remplacer `mvc` par `php ~/tools/mvc_script_generator/bin/mvc` dans Bash ou `php "$HOME\tools\mvc_script_generator\bin\mvc"` dans PowerShell. Adapter le chemin si nécessaire. Une mise à jour du générateur ne modifie pas les projets déjà créés.

### 2. Générer l’application

Depuis le dossier qui accueillera le projet, lancer la commande suivante. Adapter le nom du compte MySQL si nécessaire.

```bash
mvc --profile doctrine --name atelier_orm --db-driver mysql --db-user root --configure-db
cd atelier_orm
ls src/Entity/User.php DOCTRINE.md
```

Le générateur demande le mot de passe MySQL sans l’afficher, prépare le fichier local `.env` et lance Composer. Avec `--no-install`, exécuter `composer install` dans le projet avant d’utiliser la console Doctrine.

Par défaut, la base porte le nom du projet (`atelier_orm`) et le serveur écoute sur `127.0.0.1:3306`. Pour utiliser une autre base, ajouter par exemple `--db-name bibliotheque` à la commande de génération. Les options `--db-host` et `--db-port` permettent de changer de serveur ou de port.

Les fichiers `src/Entity/User.php` et `DOCTRINE.md` doivent être présents. Si `src/Entity/Note.php` existe encore, le projet utilise l’ancien modèle. La génération laisse la base intacte.

### 3. Initialiser la table une seule fois

**Choisir une seule des trois situations suivantes.**

- **La base n’existe pas encore.** Depuis le dossier du projet, importer `db.sql` dans phpMyAdmin ou utiliser le client MySQL avec un compte autorisé à créer la base. Le script crée la base et la table `user`.

  ```bash
  mysql -h 127.0.0.1 -P 3306 -u root -p -e "source db.sql"
  ```

- **La base existe et elle est vide.** Vérifier `DATABASE_NAME` dans `.env`. Afficher le SQL, puis créer la table avec Doctrine.

  ```bash
  php bin/doctrine orm:schema-tool:create --dump-sql
  php bin/doctrine orm:schema-tool:create
  php bin/doctrine orm:validate-schema
  ```

- **La table `user` du profil Web existe déjà.** Vérifier que `DATABASE_NAME` désigne la bonne base dans `.env`, puis passer à l’étape 4. Les comptes existants peuvent être utilisés sans réimporter le script ni recréer la table.

### 4. Vérifier le mapping et tester les comptes

Une fois la base MySQL disponible, vérifier que Doctrine détecte l’entité **`App\Entity\User`**.

```bash
php bin/doctrine orm:info
```

Démarrer ensuite le serveur local.

```bash
php -S 127.0.0.1:8000 -t public
```

Ouvrir [le formulaire d’inscription](http://127.0.0.1:8000/register), créer un compte puis [se connecter](http://127.0.0.1:8000/login). Pour contrôler l’enregistrement dans la base MySQL du projet, exécuter cette requête dans le client SQL.

```sql
SELECT id_user, firstname, lastname, email FROM `user` ORDER BY id_user DESC LIMIT 5;
```

### Variante SQLite et test automatisé

Pour travailler sans serveur MySQL, installer `pdo_sqlite` puis créer un autre projet dans le dossier parent.

```bash
mvc --profile doctrine --name atelier_sqlite --db-driver sqlite
cd atelier_sqlite
php bin/doctrine orm:schema-tool:create
```

Quel que soit le moteur configuré, `php tests/doctrine_test.php` utilise un fichier SQLite temporaire en local. Pour vérifier la connexion réelle à MySQL, utiliser les formulaires de l’étape 4. Le [guide Doctrine](templates/doctrine/DOCTRINE.md) détaille la reprise d’une ancienne base.

### Maintenance du profil

Le générateur copie `templates/advanced` puis applique les fichiers de `templates/doctrine` avant de personnaliser le projet. Ce complément reprend [mvc_starter au commit 6f1b090](https://github.com/mithridatem/mvc_starter/tree/6f1b0905966c045ab237338f0cc9ad5df447e3b3). Lors des évolutions Web, vérifier aussi les fichiers communs remplacés par ce profil.

## Relations Doctrine avec ManyToOne et ManyToMany

Dans cet atelier, deux livres partagent le même éditeur. Les deux appartiennent à la catégorie PHP et l’un appartient aussi à la catégorie SQL. On va enregistrer ces objets, les relire avec Doctrine, puis retrouver **trois associations** dans MySQL.

| Règle métier | Mapping sur `Book` | Stockage dans MySQL |
|---|---|---|
| Un livre a exactement un éditeur. Un éditeur peut publier plusieurs livres. | `ManyToOne` sur `$publisher` | `book.publisher_id` référence `publisher.id` |
| Un livre peut avoir plusieurs catégories. Une catégorie peut regrouper plusieurs livres. | `ManyToMany` sur `$categories` | `book_category` relie `book.id` et `category.id` |

### 1. Préparer un projet d’exercice

Utiliser une **base MySQL dédiée à l’atelier**. Si vous avez suivi [la création du projet Doctrine](#créer-un-projet-doctrine-avec-mysql) et que seule la table `user` existe dans votre base de test, passez à l’étape 2. Sinon, lancez ces commandes depuis le dossier parent dans Bash ou PowerShell. Il faut un compte MySQL autorisé à créer une base. Adaptez les identifiants MySQL à votre installation.

```bash
mvc --profile doctrine --name atelier_relations --db-driver mysql --configure-db
cd atelier_relations
mysql -h 127.0.0.1 -P 3306 -u root -p -e 'CREATE DATABASE atelier_relations CHARACTER SET utf8mb4;'
php bin/doctrine orm:schema-tool:create
```

La dernière commande crée la table `user` dans la base vide. Gardez cette entité en place. Tous les chemins suivants sont relatifs à la racine du projet généré.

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

## Vérifications du générateur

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

Les smoke tests valident la génération, la syntaxe PHP, les structures de profils et la configuration sans base SQL. Le workflow GitHub Actions installe aussi les dépendances et exécute les tests des projets générés. Pour un déploiement public, revoir sécurité, secrets, HTTPS, rate limiting et gestion d'erreurs.

## Deux stratégies CSRF dans le profil Advanced Web

Le profil `advanced` propose `CSRF_MODE=session` (mode historique par défaut) ou `CSRF_MODE=stateless` (double-submit cookie signé par HMAC, sans stockage des tokens CSRF en session). En mode stateless, renseigner une clé forte `CSRF_SECRET` dans le `.env` local ignoré par Git, ou via les secrets du serveur en production. La session PHP reste utilisée pour l'authentification Web. Consulter `templates/advanced/docs/csrf-strategies.md` pour les contraintes HTTPS, les limites et les tests.

## Rendu HTML du profil Advanced Web

Le profil `advanced` est synchronisé avec `mvc_starter/variant/web` : `render()` et `renderComponent()` retournent du HTML sous forme de `string` grâce à un buffer commun. Les composants sont affichés dans les templates avec `<?= $this->renderComponent(...) ?>` et le résultat du routeur est envoyé par `Application`.

La PHPDoc des méthodes utilitaires est incluse dans les projets générés. Le profil fournit les tests `tests/template_render_test.php` et `tests/auth_form_render_test.php` ; les exécuter après `composer install`.

Ce rendu HTML est commun aux profils `advanced` et `doctrine`.

## Guides embarqués

Chaque projet généré contient un guide pratique dans `docs/guide-utilisation.md` : prise en main, parcours d'une requête, architecture, extension et vérifications. Les guides sont adaptés à chaque profil (`basic`, `advanced`, `api-jwt`) et sont copiés automatiquement avec le squelette. Les README restent des instructions de démarrage rapide.

## Bootstrap léger synchronisé

Les profils `advanced`, `doctrine` et `api-jwt` reprennent désormais l'architecture validée dans les deux branches de `project_exemple` : un `public/index.php` minimal qui démarre `App\\Kernel\\Application`, une `RouterFactory` et un bootstrap/gestionnaire d'erreurs spécifiques au type d'application.

Le profil `basic` reste minimal et n'utilise pas de conteneur d'injection. Les guides `docs/guide-utilisation.md` et les tests de bootstrap sont inclus dans les projets générés.

## Environnements et préparation à la production

Les trois profils avancés partagent les mécanismes de `project_exemple` : `RouteGroup`, protection CSRF générique pour le Web, héritage JWT/grants pour l'API et `EnvironmentLoader`.

Chaque projet reçoit un fichier `.env` local, créé depuis `.env.example`, et ignoré par Git. `APP_ENV=dev` charge `.env` ; `APP_ENV=test` charge `.env.test` ; en **production**, définir `APP_ENV=prod` au niveau de l'hébergement et injecter les variables/secrets, sans fichier dotenv. Les guides embarqués `docs/environments.md` documentent la procédure. L'API génère un `JWT_SECRET` local et permet de configurer sa durée de vie avec `JWT_TTL_SECONDS`.

## Connexions PDO multi-bases (nouveauté)

Les quatre profils proposent désormais `ConnectionInterface`, `ConnectionFactory` et les implémentations `Mysql`, `Postgresql`, `Sqlite`. Le choix s'effectue à la génération ou dans le `.env` du projet :

```bash
mvc --profile basic --name demo_sqlite --db-driver sqlite
mvc --profile advanced --name demo_web_pg --db-driver pgsql --db-name demo_pg
mvc --profile api-jwt --name demo_api --db-driver mysql --db-name demo_api
```

MySQL/MariaDB reste le moteur par défaut et `Mysql::connectBdd()` reste disponible. Les trois profils avancés possèdent des schémas adaptés (MySQL dans `db.sql`, PostgreSQL dans `database/postgresql.sql`, SQLite dans `database/sqlite.sql`). Le profil basic reste utilisable sans base, sans conteneur et sans schéma imposé. Aucun changement de driver ne migre les données existantes.

Les guides `docs/databases.md` de chaque projet généré détaillent les extensions PHP et les commandes d'initialisation. Les tests du générateur incluent les trois drivers et un exercice SQLite sur une base temporaire.
