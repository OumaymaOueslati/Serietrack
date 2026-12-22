import '../../domain/entities/media_item.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/tvmaze_api.dart';

// Pour l'instant : séries uniquement. TMDB (films) s'ajoutera ici plus tard.
class MediaRepositoryImpl implements MediaRepository {
  final TvMazeApi _tvMaze;
  MediaRepositoryImpl(this._tvMaze);

  @override
  Future<List<MediaItem>> search(String query) async {
    final shows = await _tvMaze.searchShows(query);
    return shows.map((s) => s.toEntity()).toList();
  }
}