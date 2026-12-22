import 'package:material_ui/material_ui.dart';
import '../../domain/entities/media_item.dart';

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

// La "carte média" de ton cahier (elle aura son test de widget).
class MediaCard extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;

  const MediaCard({super.key, required this.item, required this.onTap});

  String get _subtitle {
    final parts = <String>[
      item.type == MediaType.series ? 'Série' : 'Film',
      if (item.year != null) '${item.year}',
      ...item.genres.take(2),
    ];
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    // Semantics : ce que lit le lecteur d'écran (accessibilité du cahier).
    return Semantics(
      label: '${item.title}, $_subtitle',
      button: true,
      excludeSemantics: true,
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: PosterImage(url: item.posterUrl, width: 48, height: 72),
          title: Text(item.title),
          subtitle: Text(_subtitle),
        ),
      ),
    );
  }
}