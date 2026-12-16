# EcoBlissBath — Automatisation des tests UI & API

[![Robot Framework tests](https://github.com/inesktari/EcoBlissBathRobotFramework/actions/workflows/robot-tests.yml/badge.svg)](https://github.com/inesktari/EcoBlissBathRobotFramework/actions/workflows/robot-tests.yml)

Projet d'automatisation des tests d'une application e-commerce de produits de beauté écoresponsables, réalisée dans le cadre d'un projet pédagogique OpenClassrooms.

Ce dépôt présente mon travail avec **Robot Framework**, **SeleniumLibrary** et **RequestsLibrary**, dans une démarche qualité s'appuyant sur les principes ISTQB.

**Objectif :** automatiser les parcours critiques, vérifier les règles métier, détecter les régressions et documenter les anomalies.

## Origine du projet et périmètre

L'application EcoBlissBath (dossiers `backend/` et `frontend/`) a été fournie par OpenClassrooms dans le cadre de la formation. Elle sert uniquement de support de test : ses clés, mots de passe et fichiers de configuration sont des données de démonstration, sans lien avec un environnement réel.

**Mon travail personnel se trouve dans :**
- `tests/` : les scénarios automatisés UI et API
- `resources/` : les mots-clés réutilisables, les locators et les variables
- `.github/workflows/` : le pipeline d'intégration continue (GitHub Actions)
- `docs/` : le [plan de test](docs/plan-de-test.md)
- `requirements.txt` : les dépendances Python du projet

Ce projet reprend un exercice déjà réalisé avec Cypress pendant ma formation, que j'ai ici entièrement refait avec Robot Framework.

## Technologies

**Robot Framework** · **Python** · **SeleniumLibrary** · **RequestsLibrary** · **Docker** · **Git / GitHub**

## Couverture des tests

**53 scénarios automatisés** (27 UI et 26 API), dont 4 smoke tests.

### Tests UI
- Affichage des éléments essentiels et navigation dans le catalogue.
- Authentification et déconnexion.
- Gestion du panier : ajout, suppression, quantités et panier vide.
- Vérification des prix et des totaux pour plusieurs produits.
- Validation des commandes et des formulaires.
- Scénarios négatifs : quantités invalides, stocks et codes postaux.

### Tests API
- Authentification et inscription.
- Produits, utilisateurs, commandes et avis.
- Vérification des codes HTTP et des réponses JSON.
- Tests négatifs, valeurs limites et accès non authentifiés.
- Vérification des erreurs HTTP 400 et 404.
- Vérifications ciblées des contenus HTML et XSS.

Les tests utilisent des **keywords réutilisables**, des **locators centralisés** et des mécanismes **Setup/Teardown**.

## Exécution des tests

### Prérequis

Python, Docker, Git et un navigateur compatible Selenium.

L'application doit être démarrée :
```bash
docker compose up --build
```

Créer un environnement virtuel, l'activer, puis installer les dépendances :
```bash
python -m venv .venv
.venv\Scripts\activate        # Windows (macOS / Linux : source .venv/bin/activate)
python -m pip install -r requirements.txt
```

### Choix du navigateur

Par défaut, les tests utilisent **Microsoft Edge**. Pour en utiliser un autre, ajouter `--variable BROWSER:<navigateur>` :
```bash
python -m robot --variable BROWSER:chrome --include smoke --exclude known_issue tests/
```
Valeurs possibles : `edge`, `chrome`, `firefox`, `headlesschrome` (Chrome sans fenêtre, utile pour l'intégration continue).

**Application :** http://localhost:8080/  
**Documentation API :** http://localhost:8081/api/doc/

### Smoke tests

```bash
python -m robot --include smoke --exclude known_issue tests/
```

### Régression UI & API

```bash
python -m robot --exclude known_issue tests/
```

### Tests UI uniquement

```bash
python -m robot --exclude known_issue tests/ui/
```

### Tests API uniquement

```bash
python -m robot --exclude known_issue tests/api/
```

Les rapports `report.html`, `log.html` et `output.xml` sont générés automatiquement par Robot Framework.

### Intégration continue (GitHub Actions)

À chaque `push` sur `main` et à chaque pull request, un workflow GitHub Actions :

1. installe Python et les dépendances de `requirements.txt` ;
2. démarre l'application avec `docker compose` ;
3. attend que le site et l'API répondent ;
4. lance les **smoke tests** puis la **suite de régression complète** (UI et API) dans Chrome sans fenêtre (`headlesschrome`) ;
5. publie le rapport Robot Framework (`report.html`, `log.html`) dans les *artifacts* du lancement.

Le fichier du workflow est `.github/workflows/robot-tests.yml`. Il peut aussi être lancé à la main depuis l'onglet **Actions** (bouton *Run workflow*).

## Résultats et anomalies

**Smoke tests : 4 PASS / 4**  
**Régression UI & API : 45 PASS / 45**

Sur les 53 scénarios automatisés, 45 sont exécutés en régression. Les 8 autres portent le tag `known_issue` : ils documentent des anomalies déjà identifiées et sont exclus du lancement pour ne pas masquer d'éventuelles régressions.

![Rapport Robot Framework de la suite de régression : tous les tests passent](docs/robot-report-regression.png)

*Rapport généré par GitHub Actions à chaque push.*

Les tests ont permis d'identifier et de documenter **8 anomalies**, notamment :
- Acceptation de codes postaux alphabétiques.
- Gestion incorrecte des stocks et des quantités.
- Erreurs HTTP 500 lors d'accès API non authentifiés.

Les tests associés aux anomalies connues sont conservés avec les tags `known_issue` et `issue_N`.

### Anomalies détectées

| N° | Anomalie | Comportement attendu | Comportement observé | Test associé | Gravité |
|----|----------|----------------------|----------------------|--------------|---------|
| [#1](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/1) | Connexion sans jeton de rafraîchissement | La réponse contient `token` et `refresh_token` | `refresh_token` absent de la réponse | `Login With Valid Credentials Returns Tokens` | Mineure |
| [#2](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/2) | Code postal alphabétique accepté | Le formulaire de commande refuse un code postal non numérique | La commande est acceptée avec un code postal alphabétique | `Logged In User Cannot Submit Order With Alphabetic Zip Code` | Moyenne |
| [#3](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/3) | Produit en rupture de stock ajoutable au panier | Le bouton « Ajouter au panier » est désactivé quand le stock est ≤ 0 | Le bouton reste actif | `Out Of Stock Products Cannot Be Added To Cart` | Majeure |
| [#4](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/4) | Quantité zéro acceptée | Impossible d'ajouter un produit avec une quantité de 0 | L'ajout est accepté | `User Cannot Add Zero Quantity To Cart` | Moyenne |
| [#5](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/5) | Utilisateur courant sans authentification | HTTP 401 | HTTP 500 | `Get Current User Without Authentication Returns Status 401` | Majeure |
| [#6](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/6) | Validation de commande sans authentification | HTTP 401 | HTTP 500 | `Validate Order Without Authentication Returns Status 401` | Majeure |
| [#7](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/7) | Plus de 20 unités d'un produit acceptées | L'API rejette la requête (erreur client 4xx) | La quantité est acceptée (API et interface), la commande peut être validée | `Add Product With Quantity Above 20 Returns Client Error` (API) et `User Cannot Add Quantity Above Maximum To Cart` (UI) | Moyenne |
| [#8](https://github.com/inesktari/EcoBlissBathRobotFramework/issues/8) | Quantité supérieure au stock acceptée, stock négatif | La quantité demandée est refusée si elle dépasse le stock ; le stock ne devient jamais négatif | La quantité est acceptée, la commande est validée et le stock passe à -1 | Vérification manuelle (non automatisée) | Majeure |

*Gravité évaluée selon l'impact fonctionnel : **Majeure** (règle métier ou robustesse compromise), **Moyenne** (comportement incorrect avec contournement possible), **Mineure** (écart sans impact direct pour l'utilisateur). Elle correspond aux étiquettes `severity:` des tickets.*

**[Consulter les anomalies sur GitHub](https://github.com/inesktari/EcoBlissBathRobotFramework/issues)**

## Démarche QA

Ce projet met en pratique plusieurs compétences liées à ma certification **ISTQB Foundation Level** :

- Conception de scénarios positifs et négatifs.
- Analyse des valeurs limites.
- Exécution et analyse des tests.
- Gestion et suivi des anomalies.
- Automatisation des tests de non-régression.

## Auteur

**Ines KAMMOUN KTARI**  
*Testeuse QA certifiée ISTQB — Tests fonctionnels et automatisation*

Contact : ineskammoun24@hotmail.fr