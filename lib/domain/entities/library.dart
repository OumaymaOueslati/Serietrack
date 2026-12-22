// lib/domain/entities/library.dart
// Toute la bibliothèque : les trois listes ensemble.
import 'library_entry.dart';
import 'media_item.dart';
import 'watch_status.dart';

class Library {
  // Une Map avec l'identifiant comme clé : un titre ne peut donc exister qu'une
  // seule fois, donc dans une seule liste. C'est ta règle de gestion n°1.
  final Map<String, LibraryEntry> entries;

  const Library([this.entries = const {}]);

  // Ajoute un titre, ou le déplace s'il existe déjà.
  Library add(
    MediaItem item, {
    WatchStatus status = WatchStatus.toWatch,
    int? totalUnits,
  }) {
    final existing = entries[item.id];
    final entry = existing != null
        ? existing.moveTo(status)
        : LibraryEntry.create(item, status: status, totalUnits: totalUnits);
    return Library({...entries, item.id: entry});
  }

  // Remplace une entrée modifiée (progression, note...).
  Library replace(LibraryEntry entry) =>
      Library({...entries, entry.item.id: entry});

  Library remove(String id) => Library(Map.of(entries)..remove(id));

  // Le contenu d'un onglet : À voir, En cours ou Vu.
  List<LibraryEntry> withStatus(WatchStatus status) =>
      entries.values.where((e) => e.status == status).toList();

  // Temps total passé devant l'écran : affiché sur l'accueil.
  int get totalWatchedMinutes =>
      entries.values.fold(0, (sum, e) => sum + e.watchedMinutes);
}