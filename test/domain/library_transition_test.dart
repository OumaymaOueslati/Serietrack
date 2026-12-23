import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/library.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/entities/watch_status.dart';

const serie = MediaItem(
  id: 'tv-1',
  type: MediaType.series,
  title: 'Série A',
  runtimeMinutes: 45,
);

void main() {
  test('un titre ajouté deux fois reste dans une seule liste', () {
    var lib = const Library()
        .add(serie, status: WatchStatus.toWatch, totalUnits: 10);
    lib = lib.add(serie, status: WatchStatus.watching);

    expect(lib.withStatus(WatchStatus.toWatch), isEmpty);
    expect(lib.withStatus(WatchStatus.watching).length, 1);
  });

  test('le premier épisode passe en cours, le dernier passe dans Vu', () {
    final lib = const Library().add(serie, totalUnits: 10);
    var entry = lib.entries['tv-1']!; // "!" accepté dans un test : la clé existe

    entry = entry.withProgress(1);
    expect(entry.status, WatchStatus.watching);

    entry = entry.withProgress(10);
    expect(entry.status, WatchStatus.watched);
  });

  test('la note est refusée hors de la liste Vu', () {
    final entry = const Library().add(serie, totalUnits: 10).entries['tv-1']!;
    expect(() => entry.rate(4), throwsStateError);

    final seen = entry.moveTo(WatchStatus.watched);
    expect(seen.rate(4).rating, 4);
    expect(() => seen.rate(6), throwsArgumentError);
  });

  test('quitter la liste Vu retire la note', () {
    final seen = const Library()
        .add(serie, status: WatchStatus.watched, totalUnits: 10)
        .entries['tv-1']!
        .rate(5);

    expect(seen.moveTo(WatchStatus.watching).rating, isNull);
  });

  test('un film à 100 % de sa durée passe dans Vu', () {
    const film = MediaItem(
        id: 'movie-1', type: MediaType.movie, title: 'Film', runtimeMinutes: 120);
    var entry = const Library().add(film, totalUnits: 120).entries['movie-1']!;

    entry = entry.withProgress(30); // 30 sur 120 minutes = 25 %
    expect(entry.progress?.percent, 25);
    expect(entry.status, WatchStatus.watching);

    entry = entry.withProgress(120); // 100 %
    expect(entry.status, WatchStatus.watched);
  });
}
