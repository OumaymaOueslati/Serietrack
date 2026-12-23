import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/episode_progress.dart';
import '../../domain/entities/genre_labels.dart';
import '../../domain/entities/library_entry.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/watch_status.dart';
import '../../domain/repositories/media_repository.dart';
import '../providers/library_provider.dart';
import '../providers/search_provider.dart';
import '../providers/suggestions_provider.dart';
import '../widgets/media_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/rating_stars.dart';

// Un « record » : deux valeurs rangées ensemble (total d'épisodes et saisons).
typedef _Structure = ({int? total, List<int>? sizes});

// Route /details/:id du cahier. "id" arrive par l'adresse (ex. tv-169).
class DetailsPage extends StatefulWidget {
  final String id;
  final String scope; // page d'origine, pour le tag du Hero
  const DetailsPage({super.key, required this.id, this.scope = 'direct'});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final _episodeController = TextEditingController();
  MediaItem? _item;
  Future<_Structure>? _structureFuture;
  bool _structureLoaded = false;

  @override
  void initState() {
    super.initState();
    // On cherche le titre dans la bibliothèque, puis dans la recherche,
    // puis dans les suggestions de l'accueil (correction du bug
    // « Titre introuvable » pour les titres venus des Tendances).
    _item = context.read<LibraryProvider>().entryFor(widget.id)?.item ??
        context.read<SearchProvider>().findById(widget.id) ??
        context.read<SuggestionsProvider>().findById(widget.id);
    final item = _item;
    if (item != null) {
      final future = _loadStructure(item);
      _structureFuture = future;
      future.then(_onStructureLoaded);
    }
  }

  @override
  void dispose() {
    _episodeController.dispose();
    super.dispose();
  }

  Future<_Structure> _loadStructure(MediaItem item) async {
    final repository = context.read<MediaRepository>();
    try {
      final sizes = await repository.seasonSizes(item);
      final total = await repository.totalUnits(item);
      return (total: total, sizes: sizes);
    } catch (_) {
      return (total: null, sizes: null); // panne réseau
    }
  }

  void _onStructureLoaded(_Structure structure) {
    if (!mounted) return;
    final total = structure.total;
    if (total != null) {
      // Complète un titre enregistré avant que ces infos soient connues.
      context.read<LibraryProvider>().attachStructure(
            widget.id,
            total,
            structure.sizes,
          );
    }
    setState(() => _structureLoaded = true);
  }

  Future<void> _onStatusChanged(
      MediaItem item, LibraryEntry? entry, WatchStatus status) async {
    final library = context.read<LibraryProvider>();
    if (entry != null) {
      library.addOrMove(item, status);
      return;
    }
    final structure = await _structureFuture;
    if (!mounted) return;
    library.addOrMove(
      item,
      status,
      totalUnits: structure?.total,
      seasonSizes: structure?.sizes,
    );
  }

  void _submitProgress() {
    final value = int.tryParse(_episodeController.text.trim());
    if (value == null) {
      _snack('Saisis un nombre entier.');
      return;
    }
    final error = context.read<LibraryProvider>().setProgress(widget.id, value);
    if (error != null) {
      _snack(error);
      return;
    }
    _episodeController.clear();
    FocusScope.of(context).unfocus();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Ligne du type « 2025 • Drame • 12 ep. » (comme sur la maquette).
  String _subtitle(MediaItem item, int? total) {
    final unit = item.type == MediaType.series ? 'ep.' : 'min';
    return [
      if (item.year != null) '${item.year}',
      if (item.genres.isNotEmpty) frenchGenre(item.genres.first),
      if (total != null) '$total $unit',
    ].join(' • ');
  }

  List<Widget> _progressWidgets(MediaItem item, EpisodeProgress progress) {
    final isSeries = item.type == MediaType.series;
    final unit = isSeries ? 'Épisode' : 'Minute';
    return [
      Text('$unit ${progress.watched} / ${progress.total} '
          '• ${progress.percent.round()}%'),
      const SizedBox(height: 6),
      AnimatedProgressBar(value: progress.percent / 100),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _episodeController,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _submitProgress(),
              decoration: InputDecoration(
                labelText: isSeries ? 'Épisode atteint' : 'Minute atteinte',
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(onPressed: _submitProgress, child: const Text('OK')),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final entry = context.watch<LibraryProvider>().entryFor(widget.id);
    final item = entry?.item ?? _item;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail')),
        body: const Center(child: Text('Titre introuvable.')),
      );
    }

    final theme = Theme.of(context);
    final progress = entry?.progress;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Hero(
              tag: 'poster-${widget.scope}-${item.id}',
              child: PosterImage(url: item.posterUrl, width: 160, height: 240),
            ),
          ),
          const SizedBox(height: 16),
          Text(item.title,
              textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          FutureBuilder<_Structure>(
            future: _structureFuture,
            builder: (context, snapshot) {
              final total = progress?.total ?? snapshot.data?.total;
              return Text(_subtitle(item, total), textAlign: TextAlign.center);
            },
          ),
          const SizedBox(height: 16),
          // Sélecteur de liste : un titre n'est que dans une seule liste.
          SegmentedButton<WatchStatus>(
            emptySelectionAllowed: true,
            segments: [
              for (final s in WatchStatus.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: entry == null ? <WatchStatus>{} : {entry.status},
            onSelectionChanged: (selection) {
              if (selection.isEmpty) return;
              _onStatusChanged(item, entry, selection.first);
            },
          ),
          const SizedBox(height: 16),
          if (entry != null && progress != null)
            ..._progressWidgets(item, progress),
          // Pendant le chargement : une barre. Le message d'erreur ne
          // s'affiche que si le chargement est fini ET a échoué.
          if (entry != null && progress == null)
            _structureLoaded
                ? const Text("Le nombre d'épisodes est indisponible "
                    '(vérifie ta connexion).')
                : const LinearProgressIndicator(),
          const SizedBox(height: 16),
          Text('Note (après Vu)', style: theme.textTheme.titleSmall),
          RatingStars(
            rating: entry?.rating ?? 0,
            enabled: entry?.canRate ?? false, // règle : seulement dans « Vu »
            onChanged: (stars) =>
                context.read<LibraryProvider>().rate(widget.id, stars),
          ),
          if (!(entry?.canRate ?? false))
            Text('La note est possible une fois le titre dans « Vu ».',
                style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          Text(item.summary ?? 'Pas de résumé disponible.'),
        ],
      ),
    );
  }
}
