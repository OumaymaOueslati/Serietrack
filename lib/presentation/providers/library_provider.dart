import 'package:flutter/foundation.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/library_entry.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/watch_status.dart';

// Ce provider tient la bibliothèque en mémoire. Les règles (une seule liste,
// note réservée à "Vu"...) sont déjà dans Library : ici on appelle et on notifie.
class LibraryProvider extends ChangeNotifier {
  Library _library = const Library();
  Library get library => _library;

  List<LibraryEntry> entriesFor(WatchStatus status) =>
      _library.withStatus(status);

  LibraryEntry? entryFor(String id) => _library.entries[id];

  // Ajoute un titre, ou le déplace s'il existe déjà.
  void addOrMove(MediaItem item, WatchStatus status, {int? totalUnits}) {
    _library = _library.add(item, status: status, totalUnits: totalUnits);
    notifyListeners();
  }

  void remove(String id) {
    _library = _library.remove(id);
    notifyListeners();
  }
}