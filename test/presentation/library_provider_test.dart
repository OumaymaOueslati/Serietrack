import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/data/repositories/library_repository_impl.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/entities/watch_status.dart';
import 'package:serietrack/presentation/providers/library_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const serie = MediaItem(id: 'tv-1', type: MediaType.series, title: 'Série A');

  test('un épisode trop grand est refusé, le dernier passe dans Vu', () {
    SharedPreferences.setMockInitialValues({});
    final provider = LibraryProvider(LibraryRepositoryImpl());
    provider.addOrMove(serie, WatchStatus.toWatch, totalUnits: 10);

    expect(provider.setProgress('tv-1', 11), isNotNull); // message d'erreur
    expect(provider.setProgress('tv-1', 10), isNull); // accepté
    expect(provider.entryFor('tv-1')?.status, WatchStatus.watched);
  });

  test('la note est ignorée hors de la liste Vu, acceptée dans Vu', () {
    SharedPreferences.setMockInitialValues({});
    final provider = LibraryProvider(LibraryRepositoryImpl());
    provider.addOrMove(serie, WatchStatus.toWatch, totalUnits: 10);

    provider.rate('tv-1', 5);
    expect(provider.entryFor('tv-1')?.rating, isNull);

    provider.addOrMove(serie, WatchStatus.watched);
    provider.rate('tv-1', 5);
    expect(provider.entryFor('tv-1')?.rating, 5);
  });
}
