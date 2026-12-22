import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'data/datasources/tvmaze_api.dart';
import 'data/repositories/media_repository_impl.dart';
import 'domain/repositories/media_repository.dart';
import 'presentation/providers/library_provider.dart';
import 'presentation/providers/search_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // On charge les réglages avant d'afficher, pour éviter un flash de thème.
  final settings = SettingsProvider();
  await settings.load();
  runApp(SerieTrackApp(settings: settings));
}

class SerieTrackApp extends StatelessWidget {
  final SettingsProvider settings;
  const SerieTrackApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    // MultiProvider : les objets partagés par toute l'application.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        Provider<MediaRepository>(
          create: (_) => MediaRepositoryImpl(TvMazeApi()),
        ),
        ChangeNotifierProvider(
          create: (context) => SearchProvider(context.read<MediaRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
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