# Sécurité du générateur MVC

## Avant de distribuer un TP

Le générateur et les projets produits ont des dépendances distinctes. Valider le tag retenu, puis chaque profil réellement distribué. Les réglages de génération ne s’appliquent pas rétroactivement aux dossiers existants.

1. Utiliser un compte système standard et un dossier personnel. Sous Windows, vérifier les droits NTFS du dossier. Installer PHP, Git et Composer depuis des sources de confiance. L’éventuelle variable `MVC_GIT_BASH` doit désigner le Bash de votre installation de Git.
2. Réserver le compte MySQL `root` proposé en local à un poste de TP isolé avec des données fictives. Sur serveur partagé, prévoir [une base et un compte dédiés](docs/securite-tp.md) par stagiaire et garder les accès d’administration hors du projet.
3. Depuis chaque application générée, exécuter `composer audit --locked` et `composer check-platform-reqs`. Examiner les alertes avant diffusion. Conserver le fichier `composer.lock` validé dans le dépôt de l’application et le distribuer avec les sources.
4. Vérifier les fichiers suivis par Git et le contenu des archives remises. Ne transmettre aucun `.env` local, jeton, export de données ou fichier SQLite. Conserver `.env.example` sans valeur secrète.
5. Pour le serveur de développement, utiliser `php -S 127.0.0.1:8000 -t public`. Arrêter le serveur après le TP. Ne pas exposer les exercices à Internet.

## Signaler un problème

En formation, prévenir le formateur en privé. Pour le dépôt, utiliser [le signalement privé GitHub](https://github.com/mithridatem/mvc_script_generator/security/advisories/new) si cette fonction est activée. Sinon, demander un canal confidentiel au mainteneur sans publier de détails techniques sensibles.

Indiquer le tag du générateur, le profil, le système, les versions PHP et Composer, le comportement observé et les conséquences possibles. Retirer les noms des stagiaires, mots de passe, jetons et données personnelles des captures ou journaux.

En cas d’exposition d’un secret, arrêter le partage, prévenir le responsable et remplacer le secret concerné. Supprimer un fichier du dernier commit ne révoque pas son contenu.

## Contrôles automatisés

La CI teste des projets générés à neuf. Elle vérifie les manifestes, les dépendances résolues, la plateforme, la syntaxe Bash avec ShellCheck, le code PHP avec PHPStan, les permissions POSIX et les scénarios fonctionnels. Une exécution hebdomadaire complète les contrôles de PR. Les mises à jour proposées par Dependabot restent soumises à revue.

Une exécution réussie ne certifie ni un déploiement de production ni les modifications faites par les stagiaires.
