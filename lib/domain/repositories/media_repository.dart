import '../entities/media_item.dart';

abstract class MediaRepository {
  Future<List<MediaItem>> search(String query);

  // Nombre total d'unités à suivre : épisodes pour une série,
  // minutes pour un film. null si on ne sait pas.
  Future<int?> totalUnits(MediaItem item);

  // Nombre d'épisodes de chaque saison (séries). null pour un film.
  Future<List<int>?> seasonSizes(MediaItem item);

  // Séries suggérées pour l'accueil, les mieux notées en premier.
  Future<List<MediaItem>> suggestions();
}
