import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login_screen.dart';
import 'screens/fact_of_day_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'services/facts_api_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  runApp(FactsApp(storage: storage));
}

class FactsApp extends StatefulWidget {
  const FactsApp({super.key, required this.storage});

  final StorageService storage;

  @override
  State<FactsApp> createState() => _FactsAppState();
}

class _FactsAppState extends State<FactsApp> {
  void _onLoggedIn() => setState(() {});
  void _onLogout() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Facts',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: widget.storage.isLoggedIn
          ? MainTabsScreen(
              storage: widget.storage,
              onLogout: _onLogout,
            )
          : LoginScreen(
              storage: widget.storage,
              onLoggedIn: _onLoggedIn,
            ),
    );
  }
}

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({
    super.key,
    required this.storage,
    required this.onLogout,
  });

  final StorageService storage;
  final VoidCallback onLogout;

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen> {
  late final FactsApiService _api = FactsApiService();
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(api: _api, storage: widget.storage),
          FactOfDayScreen(api: _api, storage: widget.storage),
          FavoritesScreen(
            storage: widget.storage,
            onLogout: widget.onLogout,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shuffle),
            label: 'Random',
          ),
          NavigationDestination(
            icon: Icon(Icons.today),
            label: 'Fact of Day',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
