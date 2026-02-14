import 'package:flutter/material.dart';
import '../services/facts_api_service.dart';
import '../services/storage_service.dart';
import '../widgets/fact_sticker.dart';

class FactOfDayScreen extends StatefulWidget {
  const FactOfDayScreen({
    super.key,
    required this.api,
    required this.storage,
  });

  final FactsApiService api;
  final StorageService storage;

  @override
  State<FactOfDayScreen> createState() => _FactOfDayScreenState();
}

class _FactOfDayScreenState extends State<FactOfDayScreen> {
  String? _fact;
  String? _error;
  bool _loading = false;

  static String _todayDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadFact();
  }

  Future<void> _loadFact() async {
    final today = _todayDate();
    final cachedFact = widget.storage.cachedDailyFact;
    final cachedDate = widget.storage.dailyFactDate;

    if (cachedFact != null && cachedDate == today) {
      setState(() => _fact = cachedFact);
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final fact = await widget.api.fetchFactOfTheDay();
      await widget.storage.setDailyFactCache(fact, today);
      if (mounted) setState(() => _fact = fact);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Фактик дня'),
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
              TweenAnimationBuilder<double>(
                key: ValueKey(_fact),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: child,
                ),
                child: FactSticker(text: _fact!),
              ),
          ],
        ),
      ),
    );
  }
}
