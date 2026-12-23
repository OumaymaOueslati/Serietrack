import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/watch_status.dart';
import '../providers/library_provider.dart';
import '../widgets/media_card.dart';

// Les trois onglets du cahier : À voir, En cours, Vu.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: WatchStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ma liste'),
          bottom: TabBar(
            tabs: [for (final s in WatchStatus.values) Tab(text: s.label)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final s in WatchStatus.values) _StatusList(status: s),
          ],
        ),
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  final WatchStatus status;
  const _StatusList({required this.status});

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<LibraryProvider>().entriesFor(status);

    if (entries.isEmpty) {
      return Center(child: Text('Aucun titre dans « ${status.label} »'));
    }
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return MediaCard(
          item: entry.item,
          heroScope: 'library',
          // La progression s'affiche dès qu'un titre est commencé.
          progress: status == WatchStatus.toWatch ? null : entry.progress,
          onTap: () => context.push('/details/${entry.item.id}?from=library'),
        );
      },
    );
  }
}
