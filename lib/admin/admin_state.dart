import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../services/donor_repository.dart';

/// Admin-only ChangeNotifier: manages the admin session, donor CRUD, and user
/// management. Backed by shared_preferences so data survives restarts.
class AdminState extends ChangeNotifier {
  static const _kAdminSession = 'hemova_admin_session';
  static const _kDonors = 'hemova_donors_v2';
  static const _kUsers = 'hemova_users'; // shared with AppState

  late SharedPreferences _prefs;
  bool ready = false;
  bool isAdmin = false;

  AppState? _appState;

  /// Wire up [AppState] so donor mutations also refresh the home screen.
  void setAppState(AppState appState) => _appState = appState;

  List<Donor> _donors = [];
  List<UserProfile> _userProfiles = [];

  List<Donor> get donors => List.unmodifiable(_donors);
  List<UserProfile> get userProfiles => List.unmodifiable(_userProfiles);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    isAdmin = _prefs.getBool(_kAdminSession) ?? false;
    _loadDonors();
    _loadUsers();
    ready = true;
    notifyListeners();
  }

  // ─── Admin session ───────────────────────────────────────────────────────

  Future<void> setAdminSession(bool value) async {
    isAdmin = value;
    if (value) {
      await _prefs.setBool(_kAdminSession, true);
    } else {
      await _prefs.remove(_kAdminSession);
    }
    notifyListeners();
  }

  // ─── Donors ──────────────────────────────────────────────────────────────

  void _loadDonors() {
    final raw = _prefs.getStringList(_kDonors);
    if (raw == null || raw.isEmpty) {
      // First run: seed from the in-memory sample list
      _donors = List<Donor>.from(DonorRepository.donors);
      _persistDonors();
    } else {
      _donors = raw
          .map((s) => Donor.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    }
    // Keep DonorRepository in sync so home screen reads live data
    DonorRepository.donors
      ..clear()
      ..addAll(_donors);
  }

  Future<void> _persistDonors() async {
    await _prefs.setStringList(
        _kDonors, _donors.map((d) => jsonEncode(d.toJson())).toList());
  }

  void _syncRepo() {
    DonorRepository.donors
      ..clear()
      ..addAll(_donors);
    _appState?.notifyDonorsChanged();
  }

  Future<void> addDonor(Donor donor) async {
    _donors.add(donor);
    _syncRepo();
    await _persistDonors();
    notifyListeners();
  }

  Future<void> updateDonor(Donor donor) async {
    final i = _donors.indexWhere((d) => d.id == donor.id);
    if (i >= 0) {
      _donors[i] = donor;
      _syncRepo();
      await _persistDonors();
      notifyListeners();
    }
  }

  Future<void> deleteDonor(String id) async {
    _donors.removeWhere((d) => d.id == id);
    _syncRepo();
    await _persistDonors();
    notifyListeners();
  }

  Future<void> toggleDonorStatus(String id) async {
    final i = _donors.indexWhere((d) => d.id == id);
    if (i < 0) return;
    final d = _donors[i];
    _donors[i] = d.copyWith(
        status: d.status == DonorStatus.available
            ? DonorStatus.recentlyDonated
            : DonorStatus.available);
    _syncRepo();
    await _persistDonors();
    notifyListeners();
  }

  Future<void> resetToSampleData() async {
    _donors = List<Donor>.from(DonorRepository.sampleDonors);
    _syncRepo();
    await _persistDonors();
    notifyListeners();
  }

  // ─── Users ───────────────────────────────────────────────────────────────

  void _loadUsers() {
    final raw = _prefs.getStringList(_kUsers) ?? [];
    _userProfiles = raw.map(UserProfile.decode).toList();
  }

  Future<void> removeUser(String identifier) async {
    _userProfiles.removeWhere((u) => u.identifier == identifier);
    await _prefs.setStringList(
        _kUsers, _userProfiles.map((u) => u.encode()).toList());
    notifyListeners();
  }

  void refreshUsers() {
    _loadUsers();
    notifyListeners();
  }

  // ─── Stats ───────────────────────────────────────────────────────────────

  int get totalDonors => _donors.length;
  int get availableDonors =>
      _donors.where((d) => d.status == DonorStatus.available).length;
  int get totalUsers => _userProfiles.length;
  int get totalDonations =>
      _donors.fold(0, (sum, d) => sum + d.history.length) +
      _userProfiles.fold(0, (sum, u) => sum + u.history.length);

  Map<String, int> get donorsByBloodGroup {
    final map = <String, int>{for (final g in bloodGroups) g: 0};
    for (final d in _donors) {
      map[d.bloodGroup] = (map[d.bloodGroup] ?? 0) + 1;
    }
    return map;
  }
}
