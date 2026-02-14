import 'package:flutter/material.dart';
import '../services/facts_api_service.dart';
import '../services/storage_service.dart';
import '../widgets/fact_sticker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.api,
    required this.storage,
  });

  final FactsApiService api;
  final StorageService storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _fact;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadFact();
  }

  Future<void> _loadFact() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final fact = await widget.api.fetchRandomFact();
      if (mounted) setState(() => _fact = fact);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addToFavorites() async {
    if (_fact == null) return;
    await widget.storage.addFavorite(_fact!);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рандомный бесполезный факт'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loading && _fact == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            else if (_fact != null)
              _FactWithFade(
                key: ValueKey(_fact),
                fact: _fact!,
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : _loadFact,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Следующий'),
                ),
                const SizedBox(width: 12),
                if (_fact != null && !widget.storage.isFavorite(_fact!))
                  IconButton.filled(
                    onPressed: _addToFavorites,
                    icon: const Icon(Icons.favorite_border),
                    tooltip: 'Добавить в избранное',
                  )
                else if (_fact != null)
                  Icon(
                    Icons.favorite,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FactWithFade extends StatelessWidget {
  const _FactWithFade({
    super.key,
    required this.fact,
  });

  final String fact;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: key,
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: child,
      ),
      child: FactSticker(text: fact),
    );
  }
}
