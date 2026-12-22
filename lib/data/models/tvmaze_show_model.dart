// lib/data/models/tvmaze_show_model.dart
// Couche DATA : ce fichier connaît le format JSON de TVmaze.
// Il transforme la réponse de l'API en objet Dart, puis en MediaItem.

import '../../domain/entities/media_item.dart';

class TvMazeShowModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String? summaryHtml;
  final String? premiered;
  final int? runtime;
  final List<String> genres;

  const TvMazeShowModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.summaryHtml,
    this.premiered,
    this.runtime,
    this.genres = const [],
  });

  // "Map<String, dynamic>" est la forme d'un objet JSON déjà décodé.
  factory TvMazeShowModel.fromJson(Map<String, dynamic> json) {
    // "as Map<String, dynamic>?" lit l'objet "image" sans planter s'il est absent.
    final image = json['image'] as Map<String, dynamic>?;

    // "as num?" accepte un nombre entier ou décimal, ou null.
    // On prend "runtime" et, à défaut, "averageRuntime". Aucun "!" n'est utilisé.
    final runtimeValue =
        (json['runtime'] as num?) ?? (json['averageRuntime'] as num?);

    return TvMazeShowModel(
      id: json['id'] as int,
      // "??" donne une valeur de secours si le nom est absent.
      name: json['name'] as String? ?? 'Sans titre',
      imageUrl: image?['medium'] as String?,
      summaryHtml: json['summary'] as String?,
      premiered: json['premiered'] as String?,
      runtime: runtimeValue?.toInt(),
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => g.toString())
              .toList() ??
          const [],
    );
  }

  // Convertit le modèle de l'API en entité du domaine.
  MediaItem toEntity() {
    return MediaItem(
      id: 'tv-$id', // le préfixe "tv-" distingue les séries des films
      type: MediaType.series,
      title: name,
      posterUrl: imageUrl,
      // TVmaze renvoie un résumé en HTML (<p>, <b>...) : on retire les balises.
      summary: summaryHtml?.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
      // "premiered" vaut "2008-01-20" : on garde les 4 premiers caractères.
      year: premiered != null && premiered!.length >= 4
          ? int.tryParse(premiered!.substring(0, 4))
          : null,
      runtimeMinutes: runtime,
      genres: genres,
    );
  }
}