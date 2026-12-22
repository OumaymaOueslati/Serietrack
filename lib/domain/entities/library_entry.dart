// lib/domain/entities/library_entry.dart
// Un titre dans ta bibliothèque : le titre, sa liste, sa progression, sa note.
import 'episode_progress.dart';
import 'media_item.dart';
import 'watch_status.dart';

class LibraryEntry {
  final MediaItem item;
  final WatchStatus status;
  final EpisodeProgress? progress; // null si le total est inconnu
  final int? rating; // 1 à 5, uniquement pour un titre "Vu"

  const LibraryEntry({
    required this.item,
    required this.status,
    this.progress,
    this.rating,
  });

  // Crée une nouvelle entrée. Si le total est connu, on prépare la progression.
  factory LibraryEntry.create(
    MediaItem item, {
    WatchStatus status = WatchStatus.toWatch,
    int? totalUnits,
  }) {
    final hasTotal = totalUnits != null && totalUnits > 0;
    return LibraryEntry(
      item: item,
      status: status,
      progress: hasTotal
          ? EpisodeProgress(
              // Un titre créé directement dans "Vu" est considéré terminé.
              watched: status == WatchStatus.watched ? totalUnits : 0,
              total: totalUnits,
            )
          : null,
    );
  }

  bool get canRate => status == WatchStatus.watched;

  // Déplacer vers une autre liste.
  LibraryEntry moveTo(WatchStatus newStatus) {
    final p = progress; // copie locale : évite l'opérateur "!"
    var newProgress = p;
    if (p != null) {
      if (newStatus == WatchStatus.watched) newProgress = p.withWatched(p.total);
      if (newStatus == WatchStatus.toWatch) newProgress = p.withWatched(0);
    }
    return LibraryEntry(
      item: item,
      status: newStatus,
      progress: newProgress,
      // Règle : la note n'existe que dans "Vu". On la retire si on en sort.
      rating: newStatus == WatchStatus.watched ? rating : null,
    );
  }

  // Saisir l'épisode atteint (ou les minutes pour un film).
  LibraryEntry withProgress(int watched) {
    final p = progress;
    if (p == null) throw StateError('Aucun total connu pour ce titre');
    // Lève une ArgumentError si "watched" dépasse le total.
    final updated = p.withWatched(watched);

    // À 100 %, passage automatique dans "Vu". Dès le premier épisode, "En cours".
    final newStatus = updated.isComplete
        ? WatchStatus.watched
        : (updated.watched > 0 ? WatchStatus.watching : status);

    return LibraryEntry(
      item: item,
      status: newStatus,
      progress: updated,
      rating: newStatus == WatchStatus.watched ? rating : null,
    );
  }

  // Noter de 1 à 5 étoiles.
  LibraryEntry rate(int stars) {
    if (!canRate) {
      throw StateError('La notation est réservée aux titres de la liste « Vu »');
    }
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'doit être entre 1 et 5');
    }
    return LibraryEntry(item: item, status: status, progress: progress, rating: stars);
  }

  // Minutes passées devant l'écran pour ce titre.
  int get watchedMinutes {
    final p = progress;
    if (p == null) {
      return (status == WatchStatus.watched && item.type == MediaType.movie)
          ? (item.runtimeMinutes ?? 0)
          : 0;
    }
    // switch exhaustif : si on ajoute un type de média, le compilateur nous alerte.
    return switch (item.type) {
      MediaType.movie => p.watched, // pour un film, l'unité est la minute
      MediaType.series => p.watched * (item.runtimeMinutes ?? 0),
    };
  }
}