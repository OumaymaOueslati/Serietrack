**MODULE DÉVELOPPEMENT MOBILE FLUTTER**

# CinéPoche / SérieTrack

**Cahier des charges — Application mobile de découverte et suivi de films & séries**

Oumayma Oueslati & Nouha Fahem — ING4B

---

## 1. Contexte, objectif et utilisateur

**Contexte.** Les étudiants regardent régulièrement des séries sur plusieurs plateformes, mais perdent facilement le fil de l'épisode en cours, de leur liste « À voir » et de leur temps global de visionnage.

**Objectif.** Trouver une série en quelques secondes, la classer dans une liste personnelle (À voir, En cours, Vu), suivre la progression par épisode et consulter des statistiques simples de visionnage.

**Utilisateur.** Un étudiant spectateur, sans compte serveur : ses listes, sa progression, ses notes et ses préférences sont enregistrées localement sur le téléphone.

## 2. Sources de données

Deux API gratuites :

- **Séries : API TVmaze**, sans clé : recherche `https://api.tvmaze.com/search/shows?q=<texte>`, détail d'une série `https://api.tvmaze.com/shows/<id>`, liste des épisodes (nombre d'épisodes et de saisons) : `https://api.tvmaze.com/shows/<id>/episodes`, séries pour l'accueil (tendances par genre) : `https://api.tvmaze.com/shows?page=0`

Les informations (listes, progression et favoris) sont conservées localement sur le téléphone (`shared_preferences`, Hive ou sqflite).

## 3. Écrans et navigation

- **Accueil** (`/home`) : objectif annuel modifiable (par exemple « 12 / 30 titres »), temps total de visionnage, tendances filtrables par genre, et reprise rapide des séries en cours avec leur saison et leur épisode (par exemple S2 E4).
- **Recherche** (`/search`) : recherche par titre, résultats affichés dans une liste défilante.
- **Détail d'un titre** (`/details/:id`) : affiche, titre, année, genre, nombre d'épisodes, résumé, sélecteur de liste, suivi d'épisode avec barre de progression, et notation.
- **Ma liste** (`/library`) : trois onglets de statut (À voir, En cours, Vu).
- **Réglages** (`/settings`) : thème clair, sombre ou système, et unité d'affichage du temps (heures ou jours).

## 4. Besoins fonctionnels

1. Afficher sur l'accueil des suggestions de séries, filtrables par genre.
2. Rechercher une série par son titre.
3. Consulter la fiche détaillée d'une série (affiche, titre, année, genre, nombre d'épisodes, résumé).
4. Ajouter une série dans une liste (À voir, En cours ou Vu) et la déplacer d'une liste à l'autre.
5. Suivre l'avancement d'une série (épisode atteint) et afficher le pourcentage de progression.
6. Noter une série vue de 1 à 5 étoiles.
7. Fixer un objectif de visionnage annuel et afficher le temps total passé devant l'écran sur l'accueil.
8. Conserver les listes, la progression, les notes et les réglages après fermeture de l'application.

## 5. Règles de gestion

- Une série n'apparaît que dans une seule liste à la fois.
- L'épisode saisi ne peut pas dépasser le nombre total d'épisodes connu ; à 100 %, la série passe automatiquement dans la liste « Vu ».
- Dès qu'un premier épisode est saisi, la série passe dans la liste « En cours ».
- La notation (1 à 5 étoiles) n'est autorisée que pour une série présente dans la liste « Vu » ; la note est effacée si la série quitte cette liste.
- Une série déplacée vers « À voir » repart à zéro ; une série déplacée vers « Vu » est considérée comme entièrement regardée.
- Une recherche de moins de 3 caractères ne déclenche aucun appel réseau.

## 6. Application des chapitres du cours au sujet

| Chapitre du cours | Attendu dans CinéPoche / SérieTrack (avec Provider) |
|---|---|
| **0. Introduction à Flutter** | Projet créé avec `flutter create`, compilant sans erreur ni avertissement de `flutter analyze` ; `StatelessWidget` pour les pages et les cartes, `StatefulWidget` pour ce qui possède un contrôleur (champ de recherche, animation des étoiles). |
| **1. Interfaces avancées** | Material 3 avec `ColorScheme.fromSeed` ; thème clair/sombre au choix ; Hero sur l'affiche entre la liste et le détail ; animation implicite sur la barre de progression ; animation explicite (`AnimationController`) sur les étoiles de notation ; mise en page responsive (`NavigationBar` sur téléphone, `NavigationRail` sur tablette ou en paysage) ; `Semantics` sur les affiches et les étoiles ; cibles tactiles d'au moins 48 dp. |
| **2. Architecture et Dart avancé** | Clean Architecture en 3 couches (`domain`, `data`, `presentation`) et MVVM : entités `MediaItem`, `EpisodeProgress`, `LibraryEntry` et contrats `MediaRepository` et `LibraryRepository` dans `domain` ; source distante REST (`http` + `fromJson`) et source locale (`shared_preferences`) dans `data` ; null safety sans opérateur `!` injustifié ; états de recherche et de suggestions en `sealed` `class` (`Initial`, `Loading`, `Loaded`, `Empty`, `Error`) exploités via un `switch` exhaustif ; enum amélioré `WatchStatus` et record Dart pour la structure d'une série. |
| **3. Gestion d'état et navigation** | Gestion d'état partagée assurée exclusivement avec `Provider` (`MultiProvider` et `ChangeNotifier`) : `SearchProvider`, `LibraryProvider`, `SuggestionsProvider` et `SettingsProvider`. Navigation déclarative avec `GoRouter` : routes `/home`, `/search`, `/library`, `/settings`, route paramétrée `/details/:id` et onglets gérés avec `StatefulShellRoute`. |
| **4. Tests, CI/CD et déploiement** | Plus de 30 tests unitaires (progression d'épisode, règles de transition de liste, temps total, libellé saison/épisode, modèle TVmaze, stockage local, providers), 5 tests de widget (carte média, barre d'étoiles, écran d'accueil), 1 test d'intégration (rechercher une série puis l'ajouter à « À voir »). Workflow GitHub Actions (`flutter analyze` + `flutter test`) au vert sur la branche principale et APK de release publiée dans une release GitHub.. |

## 7. Fonctionnalités bonus envisagées

- Graphique mensuel du temps de visionnage (heures par mois).
- Partage d'un résumé de sa liste ou d'une recommandation via `share_plus`.

## 8. Maquettes (croquis des écrans principaux)

![Maquettes CinéPoche : accueil, détail d'un titre et Ma liste](https://raw.githubusercontent.com/OumaymaOueslati/Serietrack/main/maquettes.png)

*1. Accueil (tendances et objectif) — 2. Détail d'un titre (Hero, statut, épisode) — 3. Ma liste (3 onglets de suivi)*

---

CinéPoche / SérieTrack — Oumayma Oueslati & Nouha Fahem — ING4B
