import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/genre_labels.dart';
import '../../domain/entities/library_entry.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/watch_status.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/suggestions_provider.dart';
import '../widgets/media_card.dart';
import '../widgets/progress_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // « S2 E4 », ou à défaut « Épisode 6 / 12 ».
  static String _where(LibraryEntry entry) {
    final label = entry.episodeLabel;
    if (label != null) return label;
    final p = entry.progress;
    return p == null ? 'En cours' : 'Épisode ${p.watched} / ${p.total}';
  }

  static Future<void> _editGoal(BuildContext context, int current) async {
    final settings = context.read<SettingsProvider>();
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _GoalDialog(current: current),
    );
    if (result != null && result > 0) await settings.setAnnualGoal(result);
  }

  @override
  Widget build(BuildContext context) {
    // watch : cet écran se redessine quand la bibliothèque ou l'unité change.
    final library = context.watch<LibraryProvider>();
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    final seen = library.entriesFor(WatchStatus.watched).length;
    final goal = settings.annualGoal;
    final minutes = library.library.totalWatchedMinutes;
    final timeText = settings.timeUnit == TimeUnit.hours
        ? '${(minutes / 60).toStringAsFixed(1)} h'
        : '${(minutes / 1440).toStringAsFixed(2)} j';

    // « Séries en cours » : les séries de l'onglet « En cours ».
    final inProgress = library
        .entriesFor(WatchStatus.watching)
        .where((e) => e.item.type == MediaType.series)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('SérieTrack')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Objectif annuel : « 12 / 30 titres » ---
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Objectif annuel',
                            style: theme.textTheme.titleMedium),
                      ),
                      IconButton(
                        tooltip: "Modifier l'objectif",
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _editGoal(context, goal),
                      ),
                    ],
                  ),
                  Text('$seen / $goal titres'),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AnimatedProgressBar(value: seen / goal),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Temps de visionnage'),
              subtitle: Text(timeText),
            ),
          ),
          const SizedBox(height: 16),

          // --- Tendances ---
          Text('Tendances', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const _Trending(),
          const SizedBox(height: 16),

          // --- Séries en cours ---
          Text('Séries en cours', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (inProgress.isEmpty)
            const Text(
                "Aucune série en cours. Ouvre un titre et choisis « En cours ».")
          else
            for (final entry in inProgress)
              Card(
                child: ListTile(
                  onTap: () =>
                      context.push('/details/${entry.item.id}?from=resume'),
                  leading: Hero(
                    tag: 'poster-resume-${entry.item.id}',
                    child: PosterImage(
                        url: entry.item.posterUrl, width: 48, height: 72),
                  ),
                  title: Text(entry.item.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Série • ${_where(entry)}'),
                      if (entry.progress != null) ...[
                        const SizedBox(height: 6),
                        AnimatedProgressBar(
                            value: (entry.progress?.percent ?? 0) / 100),
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// La rangée « Tendances » : des puces de genre, puis des affiches.
class _Trending extends StatelessWidget {
  const _Trending();

  @override
  Widget build(BuildContext context) {
    final suggestions = context.watch<SuggestionsProvider>();

    // switch exhaustif sur la sealed class.
    return switch (suggestions.state) {
      SuggestionsLoading() => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      SuggestionsError(:final message) => Column(
          children: [
            Text(message),
            TextButton.icon(
              onPressed: suggestions.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      SuggestionsLoaded() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tous'),
                    selected: suggestions.selectedGenre == null,
                    onSelected: (_) => suggestions.selectGenre(null),
                  ),
                  for (final genre in suggestions.genres) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(frenchGenre(genre)),
                      selected: suggestions.selectedGenre == genre,
                      onSelected: (_) => suggestions.selectGenre(genre),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 225,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: suggestions.visible.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = suggestions.visible[index];
                  return _PosterTile(
                    item: item,
                    onTap: () => context.push('/details/${item.id}?from=home'),
                  );
                },
              ),
            ),
          ],
        ),
    };
  }
}

class _PosterTile extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;
  const _PosterTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: item.title,
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 110,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'poster-home-${item.id}',
                child: PosterImage(url: item.posterUrl, width: 110, height: 165),
              ),
              const SizedBox(height: 4),
              Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

// Fenêtre pour changer l'objectif. StatefulWidget : elle possède un
// TextEditingController qu'il faut libérer proprement à la fermeture.
class _GoalDialog extends StatefulWidget {
  final int current;
  const _GoalDialog({required this.current});

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: '${widget.current}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Objectif annuel'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Nombre de titres à voir',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, int.tryParse(_controller.text.trim())),
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
