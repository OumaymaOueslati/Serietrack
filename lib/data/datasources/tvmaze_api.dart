import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tvmaze_show_model.dart';

class TvMazeApi {
  final http.Client _client;
  // On peut donner un faux client dans les tests ; sinon on utilise le vrai.
  TvMazeApi({http.Client? client}) : _client = client ?? http.Client();

  Future<List<TvMazeShowModel>> searchShows(String query) async {
    // Uri.https encode les espaces et les accents du texte à notre place.
    final uri = Uri.https('api.tvmaze.com', '/search/shows', {'q': query});
    final response = await _client.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('TVmaze a répondu ${response.statusCode}');
    }

    // La réponse est une liste d'objets {"score": ..., "show": {...}}.
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => TvMazeShowModel.fromJson(
            (e as Map<String, dynamic>)['show'] as Map<String, dynamic>))
        .toList();
  }
}