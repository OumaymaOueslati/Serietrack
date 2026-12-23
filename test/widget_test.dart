import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/data/repositories/library_repository_impl.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/domain/repositories/media_repository.dart';
import 'package:serietrack/main.dart';
import 'package:serietrack/presentation/providers/library_provider.dart';
import 'package:serietrack/presentation/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Faux dépôt : l'accueil charge ses suggestions sans aucun réseau.
class _FakeRepository implements MediaRepository {
  @override
  Future<List<MediaItem>> search(String query) async => const [];

  @override
  Future<int?> totalUnits(MediaItem item) async => null;

  @override
  Future<List<int>?> seasonSizes(MediaItem item) async => null;

  @override
  Future<List<MediaItem>> suggestions() async => const [];
}

void main() {
  testWidgets("l'accueil affiche l'objectif, le temps et les rubriques",
      (tester) async {
    // CORRECTION : une fenêtre de test assez haute pour que la liste de
    // l'accueil construise aussi « Séries en cours » (une ListView ne
    // construit que ce qui est visible à l'écran).
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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

    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Objectif annuel'), findsOneWidget);
    expect(find.text('0 / 30 titres'), findsOneWidget);
    expect(find.text('Temps de visionnage'), findsOneWidget);
    expect(find.text('Tendances'), findsOneWidget);
    expect(find.text('Séries en cours'), findsOneWidget);
  });
}
