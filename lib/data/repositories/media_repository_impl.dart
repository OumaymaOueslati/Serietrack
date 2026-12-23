import '../../domain/entities/media_item.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/tvmaze_api.dart';

// Pour l'instant : séries uniquement. TMDB (films) s'ajoutera ici plus tard.
class MediaRepositoryImpl implements MediaRepository {
  final TvMazeApi _tvMaze;
  MediaRepositoryImpl(this._tvMaze);

  // Mémoire : on ne redemande pas les saisons d'une série déjà chargée.
  final Map<int, List<int>> _seasonCache = {};

  @override
  Future<List<MediaItem>> search(String query) async {
    final shows = await _tvMaze.searchShows(query);
    return shows.map((s) => s.toEntity()).toList();
  }

  @override
  Future<List<int>?> seasonSizes(MediaItem item) async {
    if (item.type != MediaType.series) return null;
    final showId = int.tryParse(item.id.replaceFirst('tv-', ''));
    if (showId == null) return null;

    final cached = _seasonCache[showId];
    if (cached != null) return cached;

    final sizes = await _tvMaze.seasonSizes(showId);
    _seasonCache[showId] = sizes;
    return sizes;
  }

  @override
  Future<int?> totalUnits(MediaItem item) async {
    switch (item.type) {
      case MediaType.series:
        final sizes = await seasonSizes(item);
        if (sizes == null || sizes.isEmpty) return null;
        return sizes.fold<int>(0, (sum, n) => sum + n);
      case MediaType.movie:
        return item.runtimeMinutes; // pour un film, l'unité est la minute
    }
  }

  @override
  Future<List<MediaItem>> suggestions() async {
    final shows = await _tvMaze.showsPage(0);
    // On garde les séries notées, les mieux notées d'abord.
    final rated = shows.where((s) => s.rating != null).toList()
      ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return rated.take(80).map((s) => s.toEntity()).toList();
  }
}
