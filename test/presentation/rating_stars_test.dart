import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serietrack/presentation/widgets/rating_stars.dart';

void main() {
  testWidgets('toucher la 4e étoile donne la note 4', (tester) async {
    int? received;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RatingStars(
          rating: 0,
          enabled: true,
          onChanged: (stars) => received = stars,
        ),
      ),
    ));

    await tester.tap(find.byIcon(Icons.star_border).at(3));
    await tester.pumpAndSettle(); // laisse finir l'animation du bond

    expect(received, 4);
  });

  testWidgets('les étoiles désactivées ne notent rien', (tester) async {
    int? received;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RatingStars(
          rating: 0,
          enabled: false,
          onChanged: (stars) => received = stars,
        ),
      ),
    ));

    await tester.tap(find.byIcon(Icons.star_border).at(3), warnIfMissed: false);
    await tester.pump();

    expect(received, isNull);
  });
}
