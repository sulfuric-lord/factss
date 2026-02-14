import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyUsername = 'username';
  static const _keyIsLoggedIn = 'is_logged_in';
  static const _keyUsers = 'users';
  static const _keyFavoritesPrefix = 'favorites_';
  static const _keyDailyFact = 'daily_fact';
  static const _keyDailyFactDate = 'daily_fact_date';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  String? get username => _prefs.getString(_keyUsername);
  bool get isLoggedIn => _prefs.getBool(_keyIsLoggedIn) ?? false;

  List<Map<String, String>> get _users {
    final raw = _prefs.getString(_keyUsers);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => Map<String, String>.from(e as Map)).toList();
  }

  Future<void> _saveUsers(List<Map<String, String>> users) async {
    await _prefs.setString(_keyUsers, jsonEncode(users));
  }

  bool tryLogin(String login, String password) {
    final users = _users;
    final match = users.cast<Map<String, String>?>().where((u) {
      return (u!['login'] ?? '').toLowerCase() == login.trim().toLowerCase() &&
          u['password'] == password;
    });
    if (match.isEmpty) return false;
    return true;
  }

  Future<void> login(String login, String password) async {
    if (!tryLogin(login, password)) {
      throw Exception('неправильно');
    }
    await _prefs.setString(_keyUsername, login.trim());
    await _prefs.setBool(_keyIsLoggedIn, true);
  }

  bool loginExists(String login) {
    final lower = login.trim().toLowerCase();
    return _users.any((u) => (u['login'] ?? '').toLowerCase() == lower);
  }

  Future<void> signUp(String login, String password) async {
    final trimmed = login.trim();
    if (trimmed.isEmpty) throw Exception('ты глупый?');
    if (password.isEmpty) throw Exception('ты глупый?');
    if (loginExists(login)) throw Exception('ты глупый? уже такой есть');
    final users = _users;
    users.add({'login': trimmed, 'password': password});
    await _saveUsers(users);
    await _prefs.setString(_keyUsername, trimmed);
    await _prefs.setBool(_keyIsLoggedIn, true);
  }

  Future<void> logout() async {
    await _prefs.remove(_keyUsername);
    await _prefs.setBool(_keyIsLoggedIn, false);
  }

  String get _favoritesKey =>
      '$_keyFavoritesPrefix${username ?? ''}'.trim();

  List<String> get favorites {
    final u = username;
    if (u == null || u.isEmpty) return [];
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>?;
    return list?.map((e) => e as String).toList() ?? [];
  }

  Future<void> setFavorites(List<String> list) async {
    final u = username;
    if (u == null || u.isEmpty) return;
    await _prefs.setString(_favoritesKey, jsonEncode(list));
  }

  Future<void> addFavorite(String fact) async {
    final list = favorites;
    if (list.contains(fact)) return;
    list.add(fact);
    await setFavorites(list);
  }

  Future<void> removeFavorite(String fact) async {
    final list = favorites..remove(fact);
    await setFavorites(list);
  }

  bool isFavorite(String fact) => favorites.contains(fact);

  String? get cachedDailyFact => _prefs.getString(_keyDailyFact);
  String? get dailyFactDate => _prefs.getString(_keyDailyFactDate);

  Future<void> setDailyFactCache(String fact, String date) async {
    await _prefs.setString(_keyDailyFact, fact);
    await _prefs.setString(_keyDailyFactDate, date);
  }
}
