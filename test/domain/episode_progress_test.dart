import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/episode_progress.dart';

void main() {
  test('épisode 6 sur 12 donne 50 %', () {
    final p = EpisodeProgress(watched: 6, total: 12);
    expect(p.percent, 50);
    expect(p.isComplete, isFalse);
  });

  test('tous les épisodes vus donne 100 % et terminé', () {
    final p = EpisodeProgress(watched: 12, total: 12);
    expect(p.percent, 100);
    expect(p.isComplete, isTrue);
  });

  test('un épisode supérieur au total est refusé', () {
    expect(() => EpisodeProgress(watched: 13, total: 12), throwsArgumentError);
    expect(() => EpisodeProgress(watched: 5, total: 12).withWatched(20),
        throwsArgumentError);
  });
}
