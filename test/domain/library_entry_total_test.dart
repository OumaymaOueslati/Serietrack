import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/library_entry.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/entities/watch_status.dart';

void main() {
  const serie = MediaItem(
    id: 'tv-1',
    type: MediaType.series,
    title: 'Série A',
    runtimeMinutes: 30,
  );

  test('un titre « Vu » enregistré sans total est complété', () {
    // Ancienne donnée : dans « Vu », avec une note, mais sans progression.
    const old =
        LibraryEntry(item: serie, status: WatchStatus.watched, rating: 4);

    final fixed = old.withTotal(108);

    expect(fixed.progress?.total, 108);
    expect(fixed.progress?.watched, 108); // « Vu » = terminé
    expect(fixed.rating, 4); // la note est conservée
    expect(fixed.watchedMinutes, 3240); // 108 épisodes x 30 minutes
  });

  test('un titre « À voir » complété commence à zéro', () {
    const old = LibraryEntry(item: serie, status: WatchStatus.toWatch);

    expect(old.withTotal(10).progress?.watched, 0);
  });

  test("un titre déjà complet n'est pas modifié", () {
    final entry = LibraryEntry.create(serie, totalUnits: 10).withProgress(3);

    expect(entry.withTotal(99).progress?.total, 10);
  });
}
