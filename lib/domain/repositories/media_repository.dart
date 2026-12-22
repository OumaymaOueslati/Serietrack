// Le domaine décrit CE QU'IL FAUT FAIRE, sans dire comment (API, base de données...).
import '../entities/media_item.dart';

abstract class MediaRepository {
  Future<List<MediaItem>> search(String query);
}