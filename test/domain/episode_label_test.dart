import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/data/repositories/library_repository_impl.dart';
import 'package:serietrack/domain/entities/library.dart';
import 'package:serietrack/domain/entities/library_entry.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const serie = MediaItem(id: 'tv-1', type: MediaType.series, title: 'Série A');

  test("le libellé donne la saison et l'épisode du dernier épisode vu", () {
    // Saison 1 : 5 épisodes, saison 2 : 7 épisodes (12 au total).
    final entry =
        LibraryEntry.create(serie, totalUnits: 12, seasonSizes: const [5, 7]);

    expect(entry.episodeLabel, isNull); // rien de vu
    expect(entry.withProgress(5).episodeLabel, 'S1 E5');
    expect(entry.withProgress(6).episodeLabel, 'S2 E1');
    expect(entry.withProgress(12).episodeLabel, 'S2 E7');
  });

  test("un film n'a pas de libellé saison/épisode", () {
    const film =
        MediaItem(id: 'movie-1', type: MediaType.movie, title: 'Film');
    final entry = LibraryEntry.create(film, totalUnits: 120).withProgress(30);

    expect(entry.episodeLabel, isNull);
  });

  test('les saisons sont retrouvées après redémarrage', () async {
    SharedPreferences.setMockInitialValues({});
    final lib =
        const Library().add(serie, totalUnits: 12, seasonSizes: const [5, 7]);
    await LibraryRepositoryImpl().save(lib);

    final loaded = await LibraryRepositoryImpl().load();

    expect(loaded.entries['tv-1']?.seasonSizes, [5, 7]);
  });
}
