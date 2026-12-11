import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _hashPassword(String password) {
  final bytes = utf8.encode('sibd-rsud-polman::${password.trim()}');
  return sha256.convert(bytes).toString();
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.unit,
    required this.role,
    required this.passwordHash,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String unit;
  final String role;
  final String passwordHash;
  final DateTime createdAt;

  UserAccount copyWith({
    String? name,
    String? phone,
    String? unit,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      unit: unit ?? this.unit,
      role: role,
      passwordHash: passwordHash,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'unit': unit,
        'role': role,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Pengguna',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '-',
      unit: json['unit'] as String? ?? 'Instalasi Bank Darah',
      role: json['role'] as String? ?? 'Petugas',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.now(),
    );
  }
}

class AuthResult {
  const AuthResult._(this.success, this.error, this.user);

  final bool success;
  final String? error;
  final UserAccount? user;

  factory AuthResult.success(UserAccount user) =>
      AuthResult._(true, null, user);

  factory AuthResult.failure(String error) =>
      AuthResult._(false, error, null);
}

/// Penyimpanan akun sederhana untuk demo: akun disimpan di localStorage
/// (melalui shared_preferences) dan kata sandi di-hash dengan SHA-256.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const _accountsKey = 'sibd.accounts.v1';
  static const _sessionKey = 'sibd.session.v1';

  SharedPreferences? _prefs;
  final List<UserAccount> _accounts = [];
  UserAccount? _currentUser;
  bool _ready = false;

  static final List<UserAccount> _demoAccounts = [
    UserAccount(
      id: 'demo-admin',
      name: 'dr. Andi Pratama',
      email: 'admin@rsudpolman.go.id',
      phone: '0812 3456 7890',
      unit: 'Instalasi Bank Darah',
      role: 'Administrator',
      passwordHash: _hashPassword('admin123'),
      createdAt: DateTime(2026, 1, 5),
    ),
    UserAccount(
      id: 'demo-petugas',
      name: 'Siti Rahmawati',
      email: 'petugas@rsudpolman.go.id',
      phone: '0852 1122 3344',
      unit: 'Laboratorium',
      role: 'Petugas',
      passwordHash: _hashPassword('petugas123'),
      createdAt: DateTime(2026, 2, 12),
    ),
    UserAccount(
      id: 'demo-pasien',
      name: 'Muh. Arman',
      email: 'pasien@rsudpolman.go.id',
      phone: '0813 5566 7788',
      unit: 'Umum',
      role: 'Pasien',
      passwordHash: _hashPassword('pasien123'),
      createdAt: DateTime(2026, 3, 10),
    ),
  ];

  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isReady => _ready;

  Future<void> init() async {
    if (_ready) return;
    _prefs = await SharedPreferences.getInstance();

    final raw = _prefs!.getString(_accountsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              _accounts.add(
                UserAccount.fromJson(Map<String, dynamic>.from(item)),
              );
            }
          }
        }
      } catch (_) {
        // Data lokal rusak — abaikan dan mulai dari akun demo.
      }
    }

    for (final demo in _demoAccounts) {
      if (_findByEmail(demo.email) == null) _accounts.add(demo);
    }
    await _persistAccounts();

    final sessionEmail = _prefs!.getString(_sessionKey);
    if (sessionEmail != null) {
      _currentUser = _findByEmail(sessionEmail);
    }

    _ready = true;
    notifyListeners();
  }

  UserAccount? _findByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.email.toLowerCase() == normalized) return account;
    }
    return null;
  }

  Future<void> _persistAccounts() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(
      _accountsKey,
      jsonEncode(_accounts.map((account) => account.toJson()).toList()),
    );
  }

  Future<AuthResult> login(
    String email,
    String password, {
    bool remember = true,
  }) async {
    if (!_ready) await init();

    final account = _findByEmail(email);
    if (account == null) {
      return AuthResult.failure(
        'Akun belum terdaftar. Silakan daftar terlebih dahulu.',
      );
    }
    if (account.passwordHash != _hashPassword(password)) {
      return AuthResult.failure(
        'Kata sandi tidak sesuai. Silakan periksa kembali.',
      );
    }

    _currentUser = account;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    if (remember) {
      await prefs.setString(_sessionKey, account.email);
    } else {
      await prefs.remove(_sessionKey);
    }
    notifyListeners();
    return AuthResult.success(account);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String unit,
    required String password,
    String role = 'Petugas',
  }) async {
    if (!_ready) await init();

    final normalizedEmail = email.trim().toLowerCase();
    if (_findByEmail(normalizedEmail) != null) {
      return AuthResult.failure(
        'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.',
      );
    }

    final account = UserAccount(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      unit: unit,
      role: role,
      passwordHash: _hashPassword(password),
      createdAt: DateTime.now(),
    );

    _accounts.add(account);
    await _persistAccounts();

    _currentUser = account;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, account.email);
    notifyListeners();
    return AuthResult.success(account);
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }

  bool emailExists(String email) => _findByEmail(email) != null;

  /// Daftar unit kerja yang bisa dipilih saat pendaftaran.
  static const units = <String>[
    'Instalasi Bank Darah',
    'Laboratorium',
    'IGD',
    'Rawat Inap',
    'Rawat Jalan',
    'Administrasi',
    'Umum',
    'Lainnya',
  ];
}
