// lib/domain/entities/watch_status.dart
// Les trois listes de ton cahier : À voir, En cours, Vu.
// "enum amélioré" : chaque valeur porte son libellé français.
enum WatchStatus {
  toWatch('À voir'),
  watching('En cours'),
  watched('Vu');

  final String label;
  const WatchStatus(this.label);
}