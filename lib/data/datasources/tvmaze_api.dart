import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tvmaze_show_model.dart';

class TvMazeApi {
  final http.Client _client;
  TvMazeApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<TvMazeShowModel>> searchShows(String query) async {
    final uri = Uri.https('api.tvmaze.com', '/search/shows', {'q': query});
    final data = await _getList(uri);
    return data
        .map((e) => TvMazeShowModel.fromJson(
            (e as Map<String, dynamic>)['show'] as Map<String, dynamic>))
        .toList();
  }

  // Une page de 250 séries (utilisée pour les suggestions de l'accueil).
  Future<List<TvMazeShowModel>> showsPage(int page) async {
    final uri = Uri.https('api.tvmaze.com', '/shows', {'page': '$page'});
    final data = await _getList(uri, timeout: const Duration(seconds: 20));
    return data
        .map((e) => TvMazeShowModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> episodeCount(int showId) async {
    final data =
        await _getList(Uri.https('api.tvmaze.com', '/shows/$showId/episodes'));
    return data.length;
  }

  // Nombre d'épisodes de chaque saison, dans l'ordre des saisons.
  Future<List<int>> seasonSizes(int showId) async {
    final data =
        await _getList(Uri.https('api.tvmaze.com', '/shows/$showId/episodes'));
    final counts = <int, int>{}; // numéro de saison -> nombre d'épisodes
    for (final e in data) {
      final season = (e as Map<String, dynamic>)['season'] as int?;
      if (season == null) continue;
      counts[season] = (counts[season] ?? 0) + 1;
    }
    final seasons = counts.keys.toList()..sort();
    return [for (final s in seasons) counts[s] ?? 0];
  }

  Future<List<dynamic>> _getList(
    Uri uri, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final response = await _client.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw Exception('TVmaze a répondu ${response.statusCode}');
    }
    return jsonDecode(response.body) as List<dynamic>;
  }
}
