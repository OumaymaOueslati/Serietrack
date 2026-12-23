import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serietrack/domain/entities/episode_progress.dart';
import 'package:serietrack/domain/entities/media_item.dart';
import 'package:serietrack/presentation/widgets/media_card.dart';

void main() {
  const item = MediaItem(
    id: 'tv-1',
    type: MediaType.series,
    title: 'Série A',
    year: 2015,
    genres: ['Drama'],
  );

  testWidgets('la carte affiche le titre, le pourcentage et réagit au tap',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MediaCard(
          item: item,
          heroScope: 'test',
          progress: EpisodeProgress(watched: 6, total: 12),
          onTap: () => tapped = true,
        ),
      ),
    ));

    expect(find.text('Série A • 50%'), findsOneWidget);
    expect(find.text('Série • 2015 • Drame'), findsOneWidget);

    await tester.tap(find.byType(MediaCard));
    expect(tapped, isTrue);
  });

  testWidgets('sans progression, la carte affiche seulement le titre',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MediaCard(item: item, heroScope: 'test', onTap: () {}),
      ),
    ));

    expect(find.text('Série A'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
