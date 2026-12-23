import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/library_entry.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/watch_status.dart';
import '../../domain/repositories/library_repository.dart';

class LibraryProvider extends ChangeNotifier {
  final LibraryRepository _repository;
  LibraryProvider(this._repository);

  Library _library = const Library();
  Library get library => _library;

  // Appelé au démarrage : relit la bibliothèque enregistrée.
  Future<void> load() async {
    _library = await _repository.load();
    notifyListeners();
  }

  List<LibraryEntry> entriesFor(WatchStatus status) =>
      _library.withStatus(status);

  LibraryEntry? entryFor(String id) => _library.entries[id];

  void addOrMove(
    MediaItem item,
    WatchStatus status, {
    int? totalUnits,
    List<int>? seasonSizes,
  }) {
    _library = _library.add(
      item,
      status: status,
      totalUnits: totalUnits,
      seasonSizes: seasonSizes,
    );
    _changed();
  }

  void remove(String id) {
    _library = _library.remove(id);
    _changed();
  }

  // Complète un titre enregistré sans total ou sans saisons.
  // Si rien ne change, on ne notifie pas (pas de rafraîchissement inutile).
  void attachStructure(String id, int total, List<int>? sizes) {
    final entry = _library.entries[id];
    if (entry == null) return;
    final updated = entry.withStructure(total, sizes);
    if (identical(updated, entry)) return;
    _library = _library.replace(updated);
    _changed();
  }

  // Saisie de l'épisode atteint. Renvoie un message d'erreur à afficher,
  // ou null si tout s'est bien passé.
  String? setProgress(String id, int watched) {
    final entry = _library.entries[id];
    if (entry == null) return "Ajoute d'abord ce titre à une liste.";
    final progress = entry.progress;
    if (progress == null) return "Le nombre d'épisodes est inconnu.";
    try {
      // withProgress applique les règles du cahier : valeur limitée au total,
      // passage automatique dans « Vu » à 100 %.
      _library = _library.replace(entry.withProgress(watched));
      _changed();
      return null;
    } on ArgumentError {
      return 'La valeur doit être entre 0 et ${progress.total}.';
    }
  }

  // Note de 1 à 5 : ignorée si le titre n'est pas dans « Vu ».
  void rate(String id, int stars) {
    final entry = _library.entries[id];
    if (entry == null || !entry.canRate) return;
    _library = _library.replace(entry.rate(stars));
    _changed();
  }

  // Après chaque modification : on prévient les écrans, puis on enregistre.
  void _changed() {
    notifyListeners();
    unawaited(_repository.save(_library));
  }
}
