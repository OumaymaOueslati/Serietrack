import '../entities/library.dart';

// Le domaine dit CE QU'IL FAUT FAIRE (charger, enregistrer),
// sans dire où (téléphone, base de données...).
abstract class LibraryRepository {
  Future<Library> load();
  Future<void> save(Library library);
}
