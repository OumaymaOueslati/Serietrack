import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/repositories/media_repository.dart';
import 'package:serietrack/presentation/providers/search_provider.dart';
import 'package:serietrack/presentation/providers/search_state.dart';

class FakeRepository implements MediaRepository {
  int calls = 0;
  List<MediaItem> result = const [];
  bool fail = false;

  @override
  Future<List<MediaItem>> search(String query) async {
    calls++;
    if (fail) throw Exception('panne');
    return result;
  }

  @override
  Future<int?> totalUnits(MediaItem item) async => null;

  @override
  Future<List<int>?> seasonSizes(MediaItem item) async => null;

  @override
  Future<List<MediaItem>> suggestions() async => const [];
}

void main() {
  test('moins de 3 caractères : aucun appel réseau', () async {
    final repo = FakeRepository();
    final provider = SearchProvider(repo);

    await provider.search('ab');

    expect(repo.calls, 0);
    expect(provider.state, isA<SearchInitial>());
  });

  test('3 caractères ou plus : appel et résultats', () async {
    final repo = FakeRepository()
      ..result = const [
        MediaItem(id: 'tv-1', type: MediaType.series, title: 'Batman'),
      ];
    final provider = SearchProvider(repo);

    await provider.search('bat');

    expect(repo.calls, 1);
    expect(provider.state, isA<SearchLoaded>());
  });

  test('aucun résultat donne Empty, une panne donne Error', () async {
    final repo = FakeRepository();
    final provider = SearchProvider(repo);

    await provider.search('zzzz');
    expect(provider.state, isA<SearchEmpty>());

    repo.fail = true;
    await provider.search('zzzz');
    expect(provider.state, isA<SearchError>());
  });
}
