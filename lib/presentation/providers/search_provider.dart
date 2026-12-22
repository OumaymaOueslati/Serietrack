import 'package:flutter/foundation.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/media_repository.dart';
import 'search_state.dart';

// ChangeNotifier est la base de Provider : quand l'état change,
// notifyListeners() prévient les écrans qui l'écoutent.
class SearchProvider extends ChangeNotifier {
  final MediaRepository _repository;
  SearchProvider(this._repository);

  static const minQueryLength = 3;

  SearchState _state = const SearchInitial();
  SearchState get state => _state;

  // Numéro de la dernière recherche : une réponse lente d'une ancienne
  // recherche ne doit pas écraser la plus récente.
  int _requestId = 0;

  Future<void> search(String query) async {
    final text = query.trim();
    final id = ++_requestId;

    // RÈGLE 4 : moins de 3 caractères, on s'arrête avant tout appel réseau.
    if (text.length < minQueryLength) {
      _setState(const SearchInitial());
      return;
    }

    _setState(const SearchLoading());
    try {
      final items = await _repository.search(text);
      if (id != _requestId) return; // une recherche plus récente existe
      _setState(items.isEmpty ? const SearchEmpty() : SearchLoaded(items));
    } catch (_) {
      if (id != _requestId) return;
      _setState(const SearchError('Impossible de charger les résultats.'));
    }
  }

  // Retrouve un titre déjà chargé : sert à la page Détail (/details/:id).
  // Cette méthode est dans la CLASSE, à côté de search(), pas dedans.
  MediaItem? findById(String id) {
    final current = _state;
    if (current is SearchLoaded) {
      for (final item in current.items) {
        if (item.id == id) return item;
      }
    }
    return null;
  }

  void _setState(SearchState newState) {
    _state = newState;
    notifyListeners(); // prévient les écrans
  }
}
