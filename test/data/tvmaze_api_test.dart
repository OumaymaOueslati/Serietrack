import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serietrack/data/datasources/tvmaze_api.dart';

void main() {
  test('episodeCount compte les épisodes renvoyés par TVmaze', () async {
    // Faux client : aucune connexion Internet n'est utilisée.
    final client = MockClient(
      (request) async => http.Response('[{"id":1},{"id":2},{"id":3}]', 200),
    );

    expect(await TvMazeApi(client: client).episodeCount(169), 3);
  });

  test('seasonSizes compte les épisodes de chaque saison', () async {
    final client = MockClient(
      (request) async => http.Response(
        '[{"season":1},{"season":1},{"season":2},{"season":1},{"season":2}]',
        200,
      ),
    );

    expect(await TvMazeApi(client: client).seasonSizes(1), [3, 2]);
  });
}
