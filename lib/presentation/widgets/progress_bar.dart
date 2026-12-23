import 'package:material_ui/material_ui.dart';

// Barre de progression qui glisse toute seule d'une valeur à l'autre.
// TweenAnimationBuilder = animation implicite : on donne la valeur finale,
// Flutter anime le trajet.
class AnimatedProgressBar extends StatelessWidget {
  final double value; // de 0.0 à 1.0
  const AnimatedProgressBar({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: 'Progression',
      value: '${(target * 100).round()} pour cent',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: target),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
        builder: (context, v, _) => ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: v, minHeight: 8),
        ),
      ),
    );
  }
}
