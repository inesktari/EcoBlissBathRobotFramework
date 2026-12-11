# Plan de test : EcoBlissBath

**Version 1.0, décembre 2026**  
**Auteure :** Ines KAMMOUN KTARI

## 1. Objectif

Vérifier que les parcours essentiels de la boutique en ligne EcoBlissBath (consultation du catalogue, authentification, panier, commande) et son API fonctionnent correctement, détecter les régressions à chaque modification et documenter les anomalies.

## 2. Périmètre

**Inclus**
- Interface web : navigation, catalogue, fiche produit, connexion et déconnexion, panier (ajout, suppression, quantités, totaux), formulaire de commande.
- API REST : authentification, inscription, produits, utilisateurs, commandes, avis.
- Scénarios positifs, négatifs et valeurs limites (quantités, codes postaux, accès non authentifié).

**Exclus**
- Tests de performance et de charge.
- Tests de sécurité approfondis (seuls quelques cas d'accès non authentifié et d'injection XSS sont vérifiés).
- Accessibilité et compatibilité mobile native.
- Passerelle de paiement.

## 3. Approche de test

| Niveau | Type | Outil | Exécution |
|--------|------|-------|-----------|
| Système (UI) | Fonctionnel, de bout en bout | Robot Framework + SeleniumLibrary | Automatisée |
| Intégration (API) | Fonctionnel, codes HTTP, JSON | Robot Framework + RequestsLibrary | Automatisée |

**Techniques de conception :** scénarios positifs et négatifs, analyse des valeurs limites (quantité 0, quantité maximale de 20 unités), tests d'accès non authentifié.

**Priorisation :** 4 smoke tests (`smoke`) couvrent les parcours critiques et s'exécutent en premier. La régression complète s'exécute ensuite.

**Gestion des anomalies :** chaque anomalie est documentée dans les *issues* GitHub. Le test correspondant est conservé avec les tags `known_issue` et `issue_N`, et exclu de la régression pour ne pas masquer de nouvelles régressions.

## 4. Environnements et données

- **Application :** front Angular, API Symfony (PHP), base MySQL, déployés localement avec Docker Compose (`localhost:8080` pour le site, `localhost:8081` pour l'API).
- **Navigateurs :** Edge (par défaut), Chrome, Firefox, Chrome sans fenêtre (`headlesschrome`) pour l'intégration continue.
- **Données :** un compte de test fourni (variables centralisées dans `resources/variables.resource`) pour les parcours connectés ; pour les tests d'inscription et le cas « nouvel utilisateur » de l'API, des emails uniques générés à chaque exécution.
- **Intégration continue :** GitHub Actions lance les smoke tests puis la régression à chaque `push`.

## 5. Critères d'entrée et de sortie

**Entrée :** l'application démarre via Docker Compose et répond sur les ports 8080 et 8081.

**Sortie :**
- les 4 smoke tests passent ;
- la régression (45 scénarios) passe à 100 % ;
- toutes les anomalies détectées sont documentées dans les *issues*.

## 6. Risques

| Risque | Impact | Réponse |
|--------|--------|---------|
| État partagé du compte de test (panier, commandes) entre les tests | Résultats instables | Nettoyage du panier en *setup*, attentes explicites. |
| Instabilité des tests selon le navigateur (Firefox plus lent) | Faux échecs | Attentes explicites au lieu de pauses fixes, validation sur trois navigateurs. |
| Évolution des sélecteurs de l'interface | Tests cassés | Locators centralisés dans `resources/locators.resource`. |
| Anomalies connues non corrigées | Faux sentiment de couverture | Tests conservés et tagués, suivi dans les *issues*. |

## 7. Livrables

- Scénarios automatisés (`tests/`) et mots-clés réutilisables (`resources/`).
- Rapports Robot Framework (`report.html`, `log.html`), publiés par GitHub Actions.
- Anomalies documentées dans les *issues* GitHub et résumées dans le README.