import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/repositories/media_repository.dart';
import 'package:serietrack/presentation/providers/suggestions_provider.dart';

class _FakeRepository implements MediaRepository {
  @override
  Future<List<MediaItem>> search(String query) async => const [];

  @override
  Future<int?> totalUnits(MediaItem item) async => null;

  @override
  Future<List<int>?> seasonSizes(MediaItem item) async => null;

  @override
  Future<List<MediaItem>> suggestions() async => const [
        MediaItem(
            id: 'tv-1', type: MediaType.series, title: 'A', genres: ['Drama']),
        MediaItem(
            id: 'tv-2',
            type: MediaType.series,
            title: 'B',
            genres: ['Drama', 'Crime']),
        MediaItem(
            id: 'tv-3', type: MediaType.series, title: 'C', genres: ['Comedy']),
      ];
}

void main() {
  test('les genres sont classés par fréquence puis par nom', () async {
    final provider = SuggestionsProvider(_FakeRepository());

    await provider.load();

    expect(provider.state, isA<SuggestionsLoaded>());
    expect(provider.genres, ['Drama', 'Comedy', 'Crime']);
    expect(provider.visible.length, 3);
  });

  test('choisir un genre filtre les titres affichés', () async {
    final provider = SuggestionsProvider(_FakeRepository());
    await provider.load();

    provider.selectGenre('Crime');
    expect(provider.visible.map((i) => i.title), ['B']);

    provider.selectGenre(null); // « Tous »
    expect(provider.visible.length, 3);
  });

  test('un titre des Tendances est retrouvé par son identifiant', () async {
    final provider = SuggestionsProvider(_FakeRepository());
    await provider.load();

    expect(provider.findById('tv-2')?.title, 'B');
    expect(provider.findById('tv-999'), isNull);
  });
}
