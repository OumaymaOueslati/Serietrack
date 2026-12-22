**MODULE DÉVELOPPEMENT MOBILE FLUTTER**

# CinéPoche / SérieTrack

**Cahier des charges — Application mobile de découverte et suivi de films & séries**

Oumayma Oueslati & Nouha Fahem — ING4B

---

## 1. Contexte, objectif et utilisateur

**Contexte.** Les étudiants regardent régulièrement des films, séries ou animés sur plusieurs plateformes, mais perdent facilement le fil de l'épisode en cours, de leur liste « À voir » et de leur temps global de visionnage.

**Objectif.** Trouver un film ou une série en quelques secondes, le classer dans une liste personnelle (À voir, En cours, Vu), suivre la progression par épisode et consulter des statistiques simples de visionnage.

**Utilisateur.** Un étudiant spectateur, sans compte serveur : ses listes, sa progression, ses notes et ses préférences sont enregistrées localement sur le téléphone.

## 2. Sources de données

Deux API gratuites :

- **Séries : API TVmaze**, sans clé : recherche `https://api.tvmaze.com/search/shows?q=<texte>`, détail d'une série `https://api.tvmaze.com/shows/<id>`, liste des épisodes `https://api.tvmaze.com/shows/<id>/episodes`.
- **Films : API TMDB**, gratuite avec une clé personnelle : recherche `https://api.themoviedb.org/3/search/movie?query=<texte>`, détail d'un film `https://api.themoviedb.org/3/movie/<id>`, films tendance `https://api.themoviedb.org/3/trending/movie/week`. La clé est fournie au lancement de l'application (`--dart-define`) et n'est jamais publiée dans le dépôt.

Les informations (listes, progression et favoris) sont conservées localement sur le téléphone (`shared_preferences`, Hive ou sqflite).

## 3. Écrans et navigation

- **Accueil** (`/home`) : suggestions par genre, reprise rapide des séries en cours et compteur de temps total ou objectif annuel.
- **Recherche** (`/search`) : recherche par titre avec résultats paginés ou en défilement infini.
- **Détail d'un titre** (`/details/:id`) : affiche, titre, synopsis, année, durée ou nombre de saisons/épisodes, sélecteur de liste, suivi d'épisode et notation.
- **Ma liste** (`/library`) : trois onglets de statut (À voir, En cours, Vu).
- **Réglages** (`/settings`) : thème clair/sombre, unité d'affichage du temps (heures ou jours) et réinitialisation du cache local.

## 4. Besoins fonctionnels

1. Afficher sur l'accueil des suggestions de films et séries par genre.
2. Rechercher un titre, avec pagination ou défilement infini des résultats.
3. Consulter la fiche détaillée d'un média (affiche, titre, année, genre, durée ou saisons/épisodes).
4. Ajouter un titre dans une liste (À voir, En cours ou Vu) et le déplacer d'une liste à l'autre.
5. Suivre l'avancement d'une série (saison et épisode atteints) et afficher le pourcentage de progression.
6. Noter un film ou une série vue de 1 à 5 étoiles.
7. Fixer un objectif de visionnage annuel et afficher le temps total passé devant l'écran sur l'accueil.
8. Conserver les listes, la progression, les notes et les réglages après fermeture de l'application.

## 5. Règles de gestion

- Un film ou une série n'apparaît que dans une seule liste à la fois.
- L'épisode saisi ne peut pas dépasser le nombre total d'épisodes connu ; à 100 %, le titre passe automatiquement dans la liste « Vu ».
- La notation (1 à 5 étoiles) n'est autorisée que pour un titre présent dans la liste « Vu ».
- Une recherche de moins de 3 caractères ne déclenche aucun appel réseau.
- Un film n'a pas d'épisodes : sa progression est exprimée en pourcentage de sa durée regardée ; à 100 %, il passe automatiquement dans la liste « Vu ».

## 6. Application des chapitres du cours au sujet

| Chapitre du cours | Attendu dans CinéPoche / SérieTrack (avec Provider) |
|---|---|
| **0. Introduction à Flutter** | Projet créé avec `flutter create`, compilant sans erreur ni avertissement de `flutter analyze` ; usage approprié de `StatelessWidget` et `StatefulWidget`. |
| **1. Interfaces avancées** | Material 3 avec `ColorScheme.fromSeed` ; thème clair/sombre au choix ; Hero sur l'affiche entre la liste et le détail ; animation implicite sur la barre de progression ; animation explicite (`AnimationController`) sur l'étoile de notation ou un badge ; mise en page responsive (`NavigationBar` sur téléphone, `NavigationRail` sur tablette/paysage) ; grille 2 colonnes sur téléphone et 4 sur tablette ; `Semantics` sur les affiches et les étoiles ; cibles tactiles d'au moins 48 dp et contraste suffisant. |
| **2. Architecture et Dart avancé** | Clean Architecture en 3 couches (`domain`, `data`, `presentation`) et MVVM : entités `MediaItem`, `EpisodeProgress` et contrat `MediaRepository` dans `domain` ; source distante REST (`http` ou `dio` + `fromJson`) et source locale dans `data` ; null safety sans opérateur `!` injustifié ; état de recherche en `sealed class` (`Initial`, `Loading`, `Loaded`, `Empty`, `Error`) exploité via un `switch` exhaustif. |
| **3. Gestion d'état et navigation** | Gestion d'état partagée assurée exclusivement avec `Provider` (`MultiProvider` et `ChangeNotifier`) : `SearchProvider`, `LibraryProvider` et `SettingsProvider`. Navigation déclarative avec `GoRouter` : routes `/home`, `/search`, `/library`, `/settings`, route paramétrée `/details/:id` et onglets gérés avec `StatefulShellRoute`. |
| **4. Tests, CI/CD et déploiement** | Au moins 3 tests unitaires (calcul du temps total, progression d'épisode, règles de transition de liste), 2 tests de widget (carte média et barre d'étoiles), 1 test d'intégration (rechercher un titre puis l'ajouter à « À voir »). Workflow GitHub Actions (`flutter analyze` + `flutter test`) au vert sur la branche principale et APK de release générée. |

## 7. Fonctionnalités bonus envisagées

- Graphique mensuel du temps de visionnage (heures par mois).
- Filtres rapides dans l'onglet *En cours* (films uniquement vs séries uniquement).
- Partage d'un résumé de sa liste ou d'une recommandation via `share_plus`.

## 8. Maquettes (croquis des écrans principaux)

![Maquettes CinéPoche : accueil, détail d'un titre et Ma liste](https://raw.githubusercontent.com/OumaymaOueslati/Serietrack/main/maquettes.png)

*1. Accueil (tendances et objectif) — 2. Détail d'un titre (Hero, statut, épisode) — 3. Ma liste (3 onglets de suivi)*

---

CinéPoche / SérieTrack — Oumayma Oueslati & Nouha Fahem — ING4B
