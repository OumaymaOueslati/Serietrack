// Test d'intégration du cahier : rechercher un titre, puis l'ajouter à « À voir ».
// Il lance VRAIMENT l'application (sur un téléphone ou un émulateur), mais avec
// un faux dépôt : il ne dépend ni d'Internet ni de TVmaze.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serietrack/data/repositories/library_repository_impl.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/repositories/media_repository.dart';
import 'package:serietrack/main.dart';
import 'package:serietrack/presentation/providers/library_provider.dart';
import 'package:serietrack/presentation/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Faux dépôt : il renvoie toujours la même série, sans réseau.
class _FakeRepository implements MediaRepository {
  static const batman = MediaItem(
    id: 'tv-1',
    type: MediaType.series,
    title: 'Batman Test',
    year: 2020,
    genres: ['Action'],
  );

  @override
  Future<List<MediaItem>> search(String query) async => const [batman];

  @override
  Future<int?> totalUnits(MediaItem item) async => 12;

  @override
  Future<List<int>?> seasonSizes(MediaItem item) async => const [12];

  @override
  Future<List<MediaItem>> suggestions() async => const [];
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rechercher un titre puis l\'ajouter à « À voir »',
      (tester) async {
    // Faux stockage : on part d'une bibliothèque vide.
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsProvider();
    final library = LibraryProvider(LibraryRepositoryImpl());
    await settings.load();
    await library.load();

    await tester.pumpWidget(SerieTrackApp(
      settings: settings,
      library: library,
      mediaRepository: _FakeRepository(),
    ));
    await tester.pumpAndSettle();

    // 1. Ouvrir l'onglet Recherche.
    await tester.tap(find.text('Recherche').first);
    await tester.pumpAndSettle();

    // 2. Taper 3 lettres : la recherche part après 400 ms (anti-rebond).
    await tester.enterText(find.byType(TextField), 'bat');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Batman Test'), findsOneWidget);

    // 3. Ouvrir le détail du résultat.
    await tester.tap(find.text('Batman Test'));
    await tester.pumpAndSettle();

    // 4. Choisir la liste « À voir ».
    await tester.tap(find.text('À voir'));
    await tester.pumpAndSettle();

    // 5. Revenir en arrière, puis ouvrir « Ma liste » : le titre doit y être.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ma liste').first);
    await tester.pumpAndSettle();

    expect(find.text('Batman Test'), findsOneWidget);
    expect(find.text('Aucun titre dans « À voir »'), findsNothing);
  });
}
