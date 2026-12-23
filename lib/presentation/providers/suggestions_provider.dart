import 'package:flutter/foundation.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/media_repository.dart';

// Encore une sealed class : l'écran traite chaque cas avec un switch exhaustif.
sealed class SuggestionsState {
  const SuggestionsState();
}

class SuggestionsLoading extends SuggestionsState {
  const SuggestionsLoading();
}

class SuggestionsLoaded extends SuggestionsState {
  final List<MediaItem> items;
  const SuggestionsLoaded(this.items);
}

class SuggestionsError extends SuggestionsState {
  final String message;
  const SuggestionsError(this.message);
}

class SuggestionsProvider extends ChangeNotifier {
  final MediaRepository _repository;
  SuggestionsProvider(this._repository);

  SuggestionsState _state = const SuggestionsLoading();
  SuggestionsState get state => _state;

  String? _genre; // null = tous les genres
  String? get selectedGenre => _genre;

  Future<void> load() async {
    _state = const SuggestionsLoading();
    notifyListeners();
    try {
      _state = SuggestionsLoaded(await _repository.suggestions());
    } catch (_) {
      _state = const SuggestionsError('Impossible de charger les suggestions.');
    }
    notifyListeners();
  }

  // Les genres les plus fréquents d'abord (égalité : ordre alphabétique).
  List<String> get genres {
    final current = _state;
    if (current is! SuggestionsLoaded) return const [];
    final counts = <String, int>{};
    for (final item in current.items) {
      for (final g in item.genres) {
        counts[g] = (counts[g] ?? 0) + 1;
      }
    }
    final names = counts.keys.toList()
      ..sort((a, b) {
        final byCount = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return names.take(8).toList();
  }

  // Les titres affichés, filtrés par le genre choisi.
  List<MediaItem> get visible {
    final current = _state;
    if (current is! SuggestionsLoaded) return const [];
    final genre = _genre;
    final items = genre == null
        ? current.items
        : current.items.where((i) => i.genres.contains(genre)).toList();
    return items.take(20).toList();
  }

  void selectGenre(String? genre) {
    _genre = genre;
    notifyListeners();
  }

  // CORRECTION : la page Détail retrouve aussi un titre venu des
  // « Tendances », sinon elle affichait « Titre introuvable ».
  MediaItem? findById(String id) {
    final current = _state;
    if (current is SuggestionsLoaded) {
      for (final item in current.items) {
        if (item.id == id) return item;
      }
    }
    return null;
  }
}
