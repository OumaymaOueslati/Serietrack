import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/episode_progress.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/library_entry.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/watch_status.dart';
import '../../domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  // "v1" : si un jour le format change, on passera à "v2" sans tout casser.
  static const _key = 'library_v1';

  @override
  Future<Library> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const Library();
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final entries = <String, LibraryEntry>{};
      for (final e in list) {
        final entry = _entryFromJson(e as Map<String, dynamic>);
        entries[entry.item.id] = entry;
      }
      return Library(entries);
    } catch (_) {
      // Données illisibles : on repart d'une bibliothèque vide
      // plutôt que de faire planter l'application au démarrage.
      return const Library();
    }
  }

  @override
  Future<void> save(Library library) async {
    final prefs = await SharedPreferences.getInstance();
    final json = library.entries.values.map(_entryToJson).toList();
    await prefs.setString(_key, jsonEncode(json));
  }

  Map<String, dynamic> _entryToJson(LibraryEntry e) => {
        'item': {
          'id': e.item.id,
          'type': e.item.type.name,
          'title': e.item.title,
          'posterUrl': e.item.posterUrl,
          'summary': e.item.summary,
          'year': e.item.year,
          'runtimeMinutes': e.item.runtimeMinutes,
          'genres': e.item.genres,
        },
        'status': e.status.name,
        'progress': e.progress == null
            ? null
            : {'watched': e.progress?.watched, 'total': e.progress?.total},
        'rating': e.rating,
        'seasonSizes': e.seasonSizes, // pour afficher « S2 E4 »
      };

  LibraryEntry _entryFromJson(Map<String, dynamic> json) {
    final item = json['item'] as Map<String, dynamic>;
    final progress = json['progress'] as Map<String, dynamic>?;
    // Les anciennes données n'ont pas ce champ : on obtient simplement null.
    final sizes = (json['seasonSizes'] as List<dynamic>?)
        ?.map((n) => n as int)
        .toList();

    return LibraryEntry(
      item: MediaItem(
        id: item['id'] as String,
        type: MediaType.values.byName(item['type'] as String),
        title: item['title'] as String,
        posterUrl: item['posterUrl'] as String?,
        summary: item['summary'] as String?,
        year: item['year'] as int?,
        runtimeMinutes: item['runtimeMinutes'] as int?,
        genres: (item['genres'] as List<dynamic>? ?? const [])
            .map((g) => g.toString())
            .toList(),
      ),
      status: WatchStatus.values.byName(json['status'] as String),
      progress: progress == null
          ? null
          : EpisodeProgress(
              watched: progress['watched'] as int,
              total: progress['total'] as int,
            ),
      rating: json['rating'] as int?,
      seasonSizes: sizes,
    );
  }
}
