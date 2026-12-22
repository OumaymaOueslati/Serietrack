// lib/domain/entities/media_item.dart
// Couche DOMAIN : du Dart pur, sans Flutter et sans API.
// Ton cahier appelle cette classe "MediaItem".

// Un titre est soit un film, soit une série. Ce champ évite de les confondre,
// car seul le suivi par épisode ne s'applique qu'aux séries.
enum MediaType { movie, series }

class MediaItem {
  // Identifiant composé, par exemple "tv-169" (série TVmaze) ou "movie-550" (film TMDB).
  // Une série et un film peuvent avoir le même numéro : le préfixe les distingue.
  // C'est cette valeur qui passera dans la route /details/:id.
  final String id;
  final MediaType type;
  final String title;

  // Le "?" veut dire "peut être null" : l'API n'a pas toujours une affiche,
  // un résumé, une année ou une durée. Le compilateur nous force à gérer ce cas.
  final String? posterUrl;
  final String? summary;
  final int? year;
  final int? runtimeMinutes;
  final List<String> genres;

  const MediaItem({
    required this.id,
    required this.type,
    required this.title,
    this.posterUrl,
    this.summary,
    this.year,
    this.runtimeMinutes,
    this.genres = const [],
  });
}