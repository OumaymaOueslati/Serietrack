import 'package:material_ui/material_ui.dart';
import '../../domain/entities/episode_progress.dart';
import '../../domain/entities/genre_labels.dart';
import '../../domain/entities/media_item.dart';
import 'progress_bar.dart';

// Affiche l'affiche d'un titre, ou une icône si l'API n'en a pas fournie.
class PosterImage extends StatelessWidget {
  final String? url;
  final double width;
  final double height;

  const PosterImage({
    super.key,
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.movie_outlined),
    );
    final address = url; // copie locale : pas besoin de "!"
    if (address == null) return placeholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        address,
        width: width,
        height: height,
        fit: BoxFit.cover,
        // Si l'image ne charge pas, on affiche l'icône.
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

// La « carte média » du cahier. Elle sert dans la recherche et dans Ma liste.
class MediaCard extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;
  final EpisodeProgress? progress; // si fourni : « Série A • 50 % » + barre
  // Identifie la page d'origine : le Hero a besoin d'un nom unique.
  final String heroScope;

  const MediaCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.heroScope,
    this.progress,
  });

  String get _subtitle {
    final parts = <String>[
      item.type == MediaType.series ? 'Série' : 'Film',
      if (item.year != null) '${item.year}',
      ...item.genres.take(2).map(frenchGenre),
    ];
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final title =
        p == null ? item.title : '${item.title} • ${p.percent.round()}%';

    // Semantics : ce que lit le lecteur d'écran (accessibilité du cahier).
    return Semantics(
      label: '$title, $_subtitle',
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        child: ListTile(
          onTap: onTap,
          // Hero : l'affiche voyage vers la page Détail (chapitre 1 du cahier).
          leading: Hero(
            tag: 'poster-$heroScope-${item.id}',
            child: PosterImage(url: item.posterUrl, width: 48, height: 72),
          ),
          title: Text(title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_subtitle),
              if (p != null) ...[
                const SizedBox(height: 6),
                AnimatedProgressBar(value: p.percent / 100),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
