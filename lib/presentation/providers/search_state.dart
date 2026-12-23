import '../../domain/entities/media_item.dart';

// "sealed" : le compilateur connaît TOUS les cas possibles. Un switch sur
// SearchState sans l'un d'eux provoque une erreur : c'est le "switch exhaustif".
// Préfixe "Search" : "Error" seul existe déjà en Dart (conflit).
sealed class SearchState {
  const SearchState();
}

class SearchInitial extends SearchState {
  const SearchInitial();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchLoaded extends SearchState {
  final List<MediaItem> items;
  const SearchLoaded(this.items);
}

class SearchEmpty extends SearchState {
  const SearchEmpty();
}

class SearchError extends SearchState {
  final String message;
  const SearchError(this.message);
}
