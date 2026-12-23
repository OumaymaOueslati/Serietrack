import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/library.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/entities/watch_status.dart';

void main() {
  test('le temps total additionne films vus et épisodes vus', () {
    const film = MediaItem(
        id: 'movie-1', type: MediaType.movie, title: 'Film', runtimeMinutes: 120);
    const serie = MediaItem(
        id: 'tv-1', type: MediaType.series, title: 'Série', runtimeMinutes: 45);
    const futur = MediaItem(
        id: 'movie-2',
        type: MediaType.movie,
        title: 'Plus tard',
        runtimeMinutes: 100);

    var lib = const Library()
        .add(film, status: WatchStatus.watched, totalUnits: 120) // 120 min
        .add(serie, totalUnits: 12)
        .add(futur, totalUnits: 100); // dans "À voir" : 0 min

    // 4 épisodes de 45 minutes = 180 minutes
    lib = lib.replace(lib.entries['tv-1']!.withProgress(4));

    expect(lib.totalWatchedMinutes, 300); // 120 + 180
  });

  test('une bibliothèque vide donne zéro minute', () {
    expect(const Library().totalWatchedMinutes, 0);
  });
}
