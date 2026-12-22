// lib/domain/entities/episode_progress.dart
// Avancement d'un titre. Pour une série : épisodes vus sur le total.
// Pour un film : minutes vues sur la durée (règle ajoutée dans le cahier).
class EpisodeProgress {
  final int watched; // unités vues
  final int total; // unités au total

  // La validation se fait dans le constructeur : il est impossible de créer
  // un avancement incorrect. C'est la règle "l'épisode ne peut pas dépasser le total".
  EpisodeProgress({required this.watched, required this.total}) {
    if (total <= 0) {
      throw ArgumentError.value(total, 'total', 'doit être supérieur à 0');
    }
    if (watched < 0 || watched > total) {
      throw ArgumentError.value(watched, 'watched', 'doit être entre 0 et $total');
    }
  }

  // Pourcentage affiché sur la barre de progression (6 sur 12 donne 50.0).
  double get percent => watched / total * 100;

  // "À 100 %, le titre passe dans Vu" : cette valeur déclenche le passage.
  bool get isComplete => watched == total;

  // On ne modifie jamais l'objet : on en crée un nouveau (objet immuable).
  EpisodeProgress withWatched(int newWatched) =>
      EpisodeProgress(watched: newWatched, total: total);
}