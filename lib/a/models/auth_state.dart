import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../appwrite/auth_service.dart';
import 'package:appwrite/models.dart' as aw;

class AuthState extends ChangeNotifier {
  static const _demoKey = 'carecircle_demo_mode';
  static const _demoNameKey = 'carecircle_demo_name';
  static const _demoEmailKey = 'carecircle_demo_email';

  final _svc = AuthService.instance;
  aw.User? _user;
  bool _loading = true;
  bool _demoMode = false;
  final String _demoUserId = 'demo-user-01';
  String _demoName = 'Demo Caregiver';
  String _demoEmail = 'demo@carecircle.local';

  AuthState() {
    _init();
  }

  /* ───── getters ──────────────────────────────── */
  bool get loading     => _loading;
  aw.User? get user    => _user;
  bool get isDemoMode  => _demoMode;
  bool get signedIn    => _user != null || _demoMode;
  String get userId    => _user?.$id ?? (_demoMode ? _demoUserId : '');
  String get displayName =>
      _user?.name ?? (_demoMode ? _demoName : '');
  String get displayEmail =>
      _user?.email ?? (_demoMode ? _demoEmail : '');

  /* ───── init / refresh ───────────────────────── */
  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_demoKey) == true) {
        _demoMode = true;
        _demoName = prefs.getString(_demoNameKey) ?? 'Demo Caregiver';
        _demoEmail = prefs.getString(_demoEmailKey) ?? 'demo@carecircle.local';
      } else {
        _user = await _svc.current().timeout(
          const Duration(seconds: 4),
          onTimeout: () => null,
        );
      }
    } catch (_) {
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (_demoMode) {
      notifyListeners();
      return;
    }
    try {
      _user = await _svc.current();
    } catch (_) {
      _user = null;
    }
    notifyListeners();
  }

  /* ───── auth actions ─────────────────────────── */
  Future<void> enterDemoMode({
    String name = 'Demo Caregiver',
    String email = 'demo@carecircle.local',
  }) async {
    _demoMode = true;
    _demoName = name;
    _demoEmail = email;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_demoKey, true);
    await prefs.setString(_demoNameKey, _demoName);
    await prefs.setString(_demoEmailKey, _demoEmail);
    notifyListeners();
  }

  Future<void> updateDemoEmail(String email) async {
    if (!_demoMode) return;
    _demoEmail = email.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_demoEmailKey, _demoEmail);
    notifyListeners();
  }

  Future<String?> login(String e, String p) async {
    try {
      await _svc.login(e, p);
      _demoMode = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_demoKey, false);
      await refresh();
      return null;
    } catch (err) {
      return err.toString();
    }
  }

  Future<String?> register(String n, String e, String p) async {
    try {
      await _svc.register(n, e, p);
      _demoMode = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_demoKey, false);
      await refresh();
      return null;
    } catch (err) {
      return err.toString();
    }
  }

  Future<void> logout() async {
    if (!_demoMode) {
      try {
        await _svc.logout();
      } catch (_) {}
    }
    _demoMode = false;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_demoKey, false);
    notifyListeners();
  }
}
