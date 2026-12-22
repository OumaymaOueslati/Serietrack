import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/watch_status.dart';
import '../providers/library_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/media_card.dart';

// Route /details/:id de ton cahier : "id" arrive par l'adresse (ex. tv-169).
class DetailsPage extends StatelessWidget {
  final String id;
  const DetailsPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final entry = library.entryFor(id);
    // On cherche d'abord dans la bibliothèque, puis dans les résultats de recherche.
    final item = entry?.item ?? context.read<SearchProvider>().findById(id);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Titre introuvable.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: PosterImage(url: item.posterUrl, width: 160, height: 240),
          ),
          const SizedBox(height: 16),
          Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(item.genres.join(' • ')),
          const SizedBox(height: 16),
          Text(item.summary ?? 'Pas de résumé disponible.'),
          const SizedBox(height: 24),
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
              context.read<LibraryProvider>().addOrMove(item, selection.first);
            },
          ),
        ],
      ),
    );
  }
}