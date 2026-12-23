import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'data/datasources/tvmaze_api.dart';
import 'data/repositories/library_repository_impl.dart';
import 'data/repositories/media_repository_impl.dart';
import 'domain/repositories/media_repository.dart';
import 'presentation/providers/library_provider.dart';
import 'presentation/providers/search_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/suggestions_provider.dart';
import 'presentation/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsProvider();
  final library = LibraryProvider(LibraryRepositoryImpl());
  // Future.wait lance les deux lectures en parallèle.
  await Future.wait([settings.load(), library.load()]);
  runApp(SerieTrackApp(settings: settings, library: library));
}

class SerieTrackApp extends StatelessWidget {
  final SettingsProvider settings;
  final LibraryProvider library;
  // Dans les tests, on donne un faux dépôt : aucun réseau n'est utilisé.
  final MediaRepository? mediaRepository;

  const SerieTrackApp({
    super.key,
    required this.settings,
    required this.library,
    this.mediaRepository,
  });

  @override
  Widget build(BuildContext context) {
    // MultiProvider : les objets partagés par toute l'application.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: library),
        Provider<MediaRepository>(
          create: (_) => mediaRepository ?? MediaRepositoryImpl(TvMazeApi()),
        ),
        ChangeNotifierProvider(
          create: (context) => SearchProvider(context.read<MediaRepository>()),
        ),
        // ".." lance le chargement des suggestions dès la création.
        ChangeNotifierProvider(
          create: (context) =>
              SuggestionsProvider(context.read<MediaRepository>())..load(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, s, _) => MaterialApp.router(
          title: 'SérieTrack',
          themeMode: s.themeMode, // clair / sombre / système, au choix
          // Material 3 avec ColorScheme.fromSeed (chapitre 1 du cahier).
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
          ),
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
