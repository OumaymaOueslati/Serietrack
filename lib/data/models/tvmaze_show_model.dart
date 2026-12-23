// lib/data/models/tvmaze_show_model.dart
// Couche DATA : ce fichier connaît le format JSON de TVmaze.
import '../../domain/entities/media_item.dart';

class TvMazeShowModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String? summaryHtml;
  final String? premiered;
  final int? runtime;
  final List<String> genres;
  final double? rating; // note moyenne sur 10, null si non notée

  const TvMazeShowModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.summaryHtml,
    this.premiered,
    this.runtime,
    this.genres = const [],
    this.rating,
  });

  factory TvMazeShowModel.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as Map<String, dynamic>?;
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final runtimeValue =
        (json['runtime'] as num?) ?? (json['averageRuntime'] as num?);

    return TvMazeShowModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Sans titre',
      imageUrl: image?['medium'] as String?,
      summaryHtml: json['summary'] as String?,
      premiered: json['premiered'] as String?,
      runtime: runtimeValue?.toInt(),
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => g.toString())
              .toList() ??
          const [],
      rating: (ratingMap?['average'] as num?)?.toDouble(),
    );
  }

  MediaItem toEntity() {
    final date = premiered; // copie locale : plus besoin de "!"
    return MediaItem(
      id: 'tv-$id',
      type: MediaType.series,
      title: name,
      posterUrl: imageUrl,
      summary: summaryHtml?.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
      year: date != null && date.length >= 4
          ? int.tryParse(date.substring(0, 4))
          : null,
      runtimeMinutes: runtime,
      genres: genres,
    );
  }
}
