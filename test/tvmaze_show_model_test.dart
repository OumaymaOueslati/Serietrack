import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/data/models/tvmaze_show_model.dart';
import 'package:serietrack/domain/entities/media_item.dart';

void main() {
  // Test 1 : une série complète est bien convertie en MediaItem.
  test('fromJson lit une série complète', () {
    // Faux JSON, identique à ce que renverrait TVmaze.
    final json = {
      'id': 169,
      'name': 'Breaking Bad',
      'genres': ['Drama', 'Crime'],
      'premiered': '2008-01-20',
      'runtime': 60,
      'image': {'medium': 'https://example.com/a.jpg'},
      'summary': '<p>Un <b>professeur</b> change de vie.</p>',
    };

    // On convertit le JSON en modèle, puis en entité du domaine.
    final item = TvMazeShowModel.fromJson(json).toEntity();

    // expect(valeur obtenue, valeur attendue)
    expect(item.id, 'tv-169');
    expect(item.type, MediaType.series);
    expect(item.year, 2008);
    expect(item.summary, 'Un professeur change de vie.');
  });

  // Test 2 : le code ne plante pas quand l'API oublie des champs.
  test('fromJson ne plante pas quand des champs manquent', () {
    final item = TvMazeShowModel.fromJson({'id': 1, 'name': 'X'}).toEntity();

    expect(item.posterUrl, isNull);
    expect(item.year, isNull);
    expect(item.genres, isEmpty);
  });
}