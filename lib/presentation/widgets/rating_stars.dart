import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

// Les 5 étoiles de notation. L'étoile touchée « bondit » grâce à un
// AnimationController : animation explicite, que l'on pilote nous-mêmes.
class RatingStars extends StatefulWidget {
  final int rating; // 0 = pas encore noté
  final bool enabled; // faux tant que le titre n'est pas dans « Vu »
  final ValueChanged<int> onChanged;

  const RatingStars({
    super.key,
    required this.rating,
    required this.enabled,
    required this.onChanged,
  });

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  int? _animatedStar;

  @override
  void dispose() {
    _controller.dispose(); // libère le contrôleur quand l'écran disparaît
    super.dispose();
  }

  void _tap(int star) {
    if (!widget.enabled) return;
    setState(() => _animatedStar = star);
    _controller.forward(from: 0); // lance le bond de 0 à 1
    widget.onChanged(star);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var star = 1; star <= 5; star++) _buildStar(star)],
    );
  }

  Widget _buildStar(int star) {
    final filled = star <= widget.rating;
    return Semantics(
      label: '$star étoile${star > 1 ? 's' : ''}',
      button: true,
      selected: filled,
      enabled: widget.enabled,
      onTap: widget.enabled ? () => _tap(star) : null,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // sin(0 à pi) monte puis redescend : l'étoile grossit de 40 % puis revient.
          final t = star == _animatedStar
              ? math.sin(_controller.value * math.pi)
              : 0.0;
          return Transform.scale(scale: 1 + 0.4 * t, child: child);
        },
        child: IconButton(
          // 48 x 48 : taille minimale des cibles tactiles du cahier.
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: widget.enabled ? () => _tap(star) : null,
          icon: Icon(filled ? Icons.star : Icons.star_border),
          color: Colors.amber,
        ),
      ),
    );
  }
}
