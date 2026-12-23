import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/data/repositories/library_repository_impl.dart';
import 'package:serietrack/domain/entities/library.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/entities/watch_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('la bibliothèque enregistrée est retrouvée après redémarrage', () async {
    SharedPreferences.setMockInitialValues({});
    const serie = MediaItem(
      id: 'tv-1',
      type: MediaType.series,
      title: 'Série A',
      runtimeMinutes: 45,
      genres: ['Drama'],
    );

    var lib = const Library().add(serie, totalUnits: 10);
    lib = lib.replace(lib.entries['tv-1']!.withProgress(3));
    await LibraryRepositoryImpl().save(lib);

    // Nouvelle instance : on simule la fermeture puis la réouverture de l'appli.
    final loaded = await LibraryRepositoryImpl().load();
    final entry = loaded.entries['tv-1']!;

    expect(entry.item.title, 'Série A');
    expect(entry.status, WatchStatus.watching);
    expect(entry.progress?.watched, 3);
    expect(entry.item.genres, ['Drama']);
  });

  test('des données illisibles donnent une bibliothèque vide', () async {
    SharedPreferences.setMockInitialValues({'library_v1': 'pas du json'});

    final loaded = await LibraryRepositoryImpl().load();

    expect(loaded.entries, isEmpty);
  });
}
