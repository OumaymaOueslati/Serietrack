import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../providers/search_state.dart';
import '../widgets/media_card.dart';

// StatefulWidget : il garde un contrôleur de texte et un minuteur.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // On attend 400 ms après la dernière touche avant de chercher.
  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SearchProvider>().search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SearchProvider>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Titre (3 lettres minimum)',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            // switch exhaustif sur la sealed class : si un cas manque,
            // le code ne compile pas.
            child: switch (state) {
              SearchInitial() => const _Message(
                  'Tape au moins 3 lettres pour chercher une série.'),
              SearchLoading() =>
                const Center(child: CircularProgressIndicator()),
              SearchEmpty() => const _Message('Aucun résultat.'),
              SearchError(:final message) => _Message(message),
              SearchLoaded(:final items) => ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return MediaCard(
                      item: item,
                      heroScope: 'search',
                      onTap: () =>
                          context.push('/details/${item.id}?from=search'),
                    );
                  },
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}
