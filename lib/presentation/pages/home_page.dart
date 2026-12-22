import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : cet écran se redessine quand la bibliothèque ou l'unité change.
    final minutes =
        context.watch<LibraryProvider>().library.totalWatchedMinutes;
    final unit = context.watch<SettingsProvider>().timeUnit;

    final text = unit == TimeUnit.hours
        ? '${(minutes / 60).toStringAsFixed(1)} h'
        : '${(minutes / 1440).toStringAsFixed(2)} j';

    return Scaffold(
      appBar: AppBar(title: const Text('SérieTrack')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Temps de visionnage'),
              subtitle: Text(text),
            ),
          ),
        ],
      ),
    );
  }
}