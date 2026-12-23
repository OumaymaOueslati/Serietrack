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

  // Nombre d'épisodes de chaque saison, dans l'ordre : [5, 7] veut dire
  // saison 1 de 5 épisodes, saison 2 de 7. Sert à afficher « S2 E4 ».
  final List<int>? seasonSizes;

  const LibraryEntry({
    required this.item,
    required this.status,
    this.progress,
    this.rating,
    this.seasonSizes,
  });

  factory LibraryEntry.create(
    MediaItem item, {
    WatchStatus status = WatchStatus.toWatch,
    int? totalUnits,
    List<int>? seasonSizes,
  }) {
    final hasTotal = totalUnits != null && totalUnits > 0;
    return LibraryEntry(
      item: item,
      status: status,
      seasonSizes: seasonSizes,
      progress: hasTotal
          ? EpisodeProgress(
              watched: status == WatchStatus.watched ? totalUnits : 0,
              total: totalUnits,
            )
          : null,
    );
  }

  // Petite fabrique privée : garde toujours le titre et les saisons.
  LibraryEntry _with({
    required WatchStatus status,
    required EpisodeProgress? progress,
    required int? rating,
  }) =>
      LibraryEntry(
        item: item,
        status: status,
        progress: progress,
        rating: rating,
        seasonSizes: seasonSizes,
      );

  bool get canRate => status == WatchStatus.watched;

  // Complète un titre enregistré avant que son total ou ses saisons soient
  // connus. Si rien ne manque, on renvoie le même objet (return this).
  LibraryEntry withStructure(int total, List<int>? sizes) {
    final needsProgress = progress == null && total > 0;
    final needsSizes = seasonSizes == null && sizes != null;
    if (!needsProgress && !needsSizes) return this;
    return LibraryEntry(
      item: item,
      status: status,
      rating: rating,
      progress: needsProgress
          ? EpisodeProgress(
              watched: status == WatchStatus.watched ? total : 0,
              total: total,
            )
          : progress,
      seasonSizes: seasonSizes ?? sizes,
    );
  }

  LibraryEntry withTotal(int total) => withStructure(total, null);

  LibraryEntry moveTo(WatchStatus newStatus) {
    final p = progress;
    var newProgress = p;
    if (p != null) {
      if (newStatus == WatchStatus.watched) newProgress = p.withWatched(p.total);
      if (newStatus == WatchStatus.toWatch) newProgress = p.withWatched(0);
    }
    return _with(
      status: newStatus,
      progress: newProgress,
      rating: newStatus == WatchStatus.watched ? rating : null,
    );
  }

  LibraryEntry withProgress(int watched) {
    final p = progress;
    if (p == null) throw StateError('Aucun total connu pour ce titre');
    final updated = p.withWatched(watched);

    final newStatus = updated.isComplete
        ? WatchStatus.watched
        : (updated.watched > 0 ? WatchStatus.watching : status);

    return _with(
      status: newStatus,
      progress: updated,
      rating: newStatus == WatchStatus.watched ? rating : null,
    );
  }

  LibraryEntry rate(int stars) {
    if (!canRate) {
      throw StateError('La notation est réservée aux titres de la liste « Vu »');
    }
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'doit être entre 1 et 5');
    }
    return _with(status: status, progress: progress, rating: stars);
  }

  // « S2 E4 » : saison et épisode du dernier épisode vu (séries seulement).
  // Exemple : saisons [5, 7] et 6 épisodes vus donnent S2 E1.
  String? get episodeLabel {
    final sizes = seasonSizes;
    final p = progress;
    if (item.type != MediaType.series || sizes == null || p == null) return null;
    if (p.watched <= 0) return null;

    var remaining = p.watched;
    for (var i = 0; i < sizes.length; i++) {
      if (remaining <= sizes[i]) return 'S${i + 1} E$remaining';
      remaining -= sizes[i]; // on passe à la saison suivante
    }
    return null;
  }

  int get watchedMinutes {
    final p = progress;
    if (p == null) {
      return (status == WatchStatus.watched && item.type == MediaType.movie)
          ? (item.runtimeMinutes ?? 0)
          : 0;
    }
    return switch (item.type) {
      MediaType.movie => p.watched,
      MediaType.series => p.watched * (item.runtimeMinutes ?? 0),
    };
  }
}
