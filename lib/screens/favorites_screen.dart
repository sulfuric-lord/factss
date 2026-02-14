import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../widgets/fact_sticker.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.storage,
    required this.onLogout,
  });

  final StorageService storage;
  final VoidCallback onLogout;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Future<void> _remove(String fact) async {
    await widget.storage.removeFavorite(fact);
    setState(() {});
  }

  Future<void> _logout() async {
    await widget.storage.logout();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = widget.storage.favorites;
    final username = widget.storage.username ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Любимые'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти из аккаунта',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (username.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Привет, $username!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
            ),
          Expanded(
            child: favorites.isEmpty
                ? Center(
                    child: Text(
                      'добавь сначала а',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final fact = favorites[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FactSticker(text: fact),
                            ),
                            IconButton(
                              onPressed: () => _remove(fact),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Удалить',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
