import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Thème', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
              ButtonSegment(value: ThemeMode.system, label: Text('Système')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          Text('Unité du temps', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<TimeUnit>(
            segments: const [
              ButtonSegment(value: TimeUnit.hours, label: Text('Heures')),
              ButtonSegment(value: TimeUnit.days, label: Text('Jours')),
            ],
            selected: {settings.timeUnit},
            onSelectionChanged: (s) => settings.setTimeUnit(s.first),
          ),
        ],
      ),
    );
  }
}
