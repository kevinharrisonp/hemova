import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../admin/admin_constants.dart';
import '../models.dart';
import 'donor_repository.dart';

/// App-wide state: auth session (local, on-device), profile, donor filters.
class AppState extends ChangeNotifier {
  static const _kUsers = 'hemova_users'; // list of encoded UserProfile
  static const _kSession = 'hemova_session'; // identifier of signed-in user

  late SharedPreferences _prefs;
  bool ready = false;

  UserProfile? user;
  bool isAdmin = false;

  // Donor discovery filters
  String query = '';
  final Set<String> selectedGroups = {};
  bool onlyAvailable = false;
  double maxDistanceKm = 10;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final session = _prefs.getString(_kSession);
    if (session == AdminConfig.email) {
      // Restore admin session
      isAdmin = true;
    } else if (session != null) {
      user = _users().where((u) => u.identifier == session).firstOrNull;
    }
    ready = true;
    notifyListeners();
  }

  List<UserProfile> _users() => (_prefs.getStringList(_kUsers) ?? [])
      .map(UserProfile.decode)
      .toList();

  Future<void> _saveUsers(List<UserProfile> users) =>
      _prefs.setStringList(_kUsers, users.map((u) => u.encode()).toList());

  static String _norm(String s) => s.trim().toLowerCase();

  // ---------- Auth ----------

  /// Returns null on success, otherwise an error message.
  /// If admin credentials are matched, sets [isAdmin] = true without
  /// creating a UserProfile — the UI should route to AdminShell.
  ///
  /// TODO(security): Replace on-device credential check with Firebase Auth
  /// custom claims verified server-side.
  Future<String?> login(String identifier, String password) async {
    final id = _norm(identifier);

    // Admin path
    if (id == AdminConfig.emailLower && password == AdminConfig.password) {
      isAdmin = true;
      await _prefs.setString(_kSession, AdminConfig.email);
      notifyListeners();
      return null;
    }

    // Normal user path
    isAdmin = false;
    final match = _users().where((u) => _norm(u.identifier) == id).firstOrNull;
    if (match == null) return 'No account found. Please register first.';
    if (match.password != password) return 'Incorrect password.';
    user = match;
    await _prefs.setString(_kSession, match.identifier);
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String identifier,
    required String phone,
    required String bloodGroup,
    required String password,
  }) async {
    // Block the admin email from being registered as a normal user.
    if (_norm(identifier) == AdminConfig.emailLower) {
      return 'This email address is not available.';
    }
    final users = _users();
    if (users.any((u) => _norm(u.identifier) == _norm(identifier))) {
      return 'An account with these details already exists.';
    }
    final profile = UserProfile(
      name: name.trim(),
      identifier: identifier.trim(),
      phone: phone.trim(),
      bloodGroup: bloodGroup,
      password: password,
    );
    users.add(profile);
    await _saveUsers(users);
    user = profile;
    await _prefs.setString(_kSession, profile.identifier);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    user = null;
    isAdmin = false;
    await _prefs.remove(_kSession);
    notifyListeners();
  }

  Future<void> _persistUser(UserProfile updated) async {
    final users = _users();
    final i = users.indexWhere((u) => u.identifier == user!.identifier);
    if (i >= 0) {
      users[i] = updated;
    } else {
      users.add(updated);
    }
    await _saveUsers(users);
    user = updated;
    await _prefs.setString(_kSession, updated.identifier);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String bloodGroup,
  }) =>
      _persistUser(
          user!.copyWith(name: name.trim(), phone: phone.trim(), bloodGroup: bloodGroup));

  Future<void> updateAvatar(String? path) =>
      _persistUser(user!.copyWith(avatarPath: () => path));

  Future<void> addDonation(DonationRecord r) =>
      _persistUser(user!.copyWith(history: [...user!.history, r]));

  // ---------- Donor discovery ----------

  /// Called by AdminState after it mutates DonorRepository.donors so the home
  /// screen rebuilds with the latest data.
  void notifyDonorsChanged() => notifyListeners();

  List<Donor> get filteredDonors {
    final q = query.trim().toLowerCase();
    final list = DonorRepository.donors.where((d) {
      if (selectedGroups.isNotEmpty && !selectedGroups.contains(d.bloodGroup)) {
        return false;
      }
      if (onlyAvailable && d.status != DonorStatus.available) return false;
      if (d.distanceKm > maxDistanceKm) return false;
      if (q.isNotEmpty) {
        final hay = '${d.displayName} ${d.bloodGroup} ${d.location}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void toggleGroup(String g) {
    selectedGroups.contains(g) ? selectedGroups.remove(g) : selectedGroups.add(g);
    notifyListeners();
  }

  void applyFilters({required bool available, required double distance}) {
    onlyAvailable = available;
    maxDistanceKm = distance;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    selectedGroups.clear();
    onlyAvailable = false;
    maxDistanceKm = 10;
    notifyListeners();
  }
}
