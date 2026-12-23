// lib/domain/entities/library.dart
// Toute la bibliothèque : les trois listes ensemble.
import 'library_entry.dart';
import 'media_item.dart';
import 'watch_status.dart';

class Library {
  // Une Map avec l'identifiant comme clé : un titre ne peut exister qu'une
  // seule fois, donc dans une seule liste (règle de gestion n°1).
  final Map<String, LibraryEntry> entries;

  const Library([this.entries = const {}]);

  Library add(
    MediaItem item, {
    WatchStatus status = WatchStatus.toWatch,
    int? totalUnits,
    List<int>? seasonSizes,
  }) {
    final existing = entries[item.id];
    final entry = existing != null
        ? existing.moveTo(status)
        : LibraryEntry.create(
            item,
            status: status,
            totalUnits: totalUnits,
            seasonSizes: seasonSizes,
          );
    return Library({...entries, item.id: entry});
  }

  Library replace(LibraryEntry entry) =>
      Library({...entries, entry.item.id: entry});

  Library remove(String id) => Library(Map.of(entries)..remove(id));

  List<LibraryEntry> withStatus(WatchStatus status) =>
      entries.values.where((e) => e.status == status).toList();

  int get totalWatchedMinutes =>
      entries.values.fold(0, (sum, e) => sum + e.watchedMinutes);
}
