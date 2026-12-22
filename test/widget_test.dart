import 'package:flutter_test/flutter_test.dart';
import 'package:serietrack/main.dart';
import 'package:serietrack/presentation/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets("l'application démarre sur l'accueil", (tester) async {
    // Faux stockage : aucun vrai téléphone n'est nécessaire.
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(SerieTrackApp(settings: settings));
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Temps de visionnage'), findsOneWidget);
  });
}