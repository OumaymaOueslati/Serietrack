# SérieTrack

![CI](https://github.com/OumaymaOueslati/Serietrack/actions/workflows/ci.yml/badge.svg)

Application mobile Flutter pour découvrir et suivre ses séries : classer un titre dans une liste personnelle (À voir, En cours, Vu), suivre sa progression épisode par épisode, noter ses séries et consulter son temps de visionnage.

Projet du module **Développement mobile Flutter** (SESAME).

**Membres du binôme :** Oumayma Oueslati et Nouha Fahem, ING4B.

Cahier des charges : [Cahier_des_charges_SerieTrackk.md](Cahier_des_charges_SerieTrackk.md)

## Captures d'écran

| Accueil | Recherche | Détail |
|---|---|---|
| ![Accueil](docs/captures/accueil.jpg) | ![Recherche](docs/captures/recherche.jpg) | ![Détail](docs/captures/detail.jpg) |

| Ma liste | Réglages (sombre) | Réglages (clair) |
|---|---|---|
| ![Ma liste](docs/captures/ma-liste.jpg) | ![Réglages sombre](docs/captures/reglages-sombre.jpg) | ![Réglages clair](docs/captures/reglages-clair.jpg) |

## Fonctionnalités

- Accueil : objectif annuel modifiable, temps de visionnage, tendances filtrées par genre, séries en cours avec saison et épisode (par exemple S2 E4).
- Recherche par titre (aucun appel réseau sous 3 caractères).
- Détail d'un titre : affiche, genre, nombre d'épisodes, choix de la liste, épisode atteint avec barre de progression, note de 1 à 5 étoiles.
- Ma liste : trois onglets (À voir, En cours, Vu).
- Réglages : thème clair, sombre ou système, unité du temps (heures ou jours).
- Données conservées après fermeture de l'application.

Source de données : [TVmaze](https://www.tvmaze.com/api), gratuite et sans clé.

## Règles de gestion

- Un titre n'apparaît que dans une seule liste à la fois.
- L'épisode saisi ne peut pas dépasser le nombre total d'épisodes ; à 100 %, le titre passe automatiquement dans « Vu ».
- La note n'est possible que pour un titre de la liste « Vu ».
- Une recherche de moins de 3 caractères ne déclenche aucun appel réseau.

## Architecture

Clean Architecture en trois couches, avec le motif MVVM. La gestion d'état utilise **Provider** et la navigation utilise **GoRouter** (route `/details/:id` et onglets avec `StatefulShellRoute`).

```
lib/
  domain/         entités et règles de gestion (Dart pur)
  data/           API TVmaze, modèles JSON, stockage local
  presentation/   providers (ViewModels), pages, widgets, routeur
test/             tests unitaires et tests de widget
integration_test/ test d'intégration
```

## Lancer l'application

```bash
flutter pub get
flutter run
```

## Lancer les tests

```bash
flutter analyze
flutter test                                          # tests unitaires et de widget
flutter test integration_test/app_test.dart -d <appareil>   # test d'intégration (téléphone)
```

## APK

L'APK de release est disponible dans la section **Releases** du dépôt.
[Télécharger la dernière version](https://github.com/OumaymaOueslati/Serietrack/releases/latest)
