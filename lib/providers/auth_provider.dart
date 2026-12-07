import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

// Pertemuan 21–24: validasi, penyimpanan lokal dan AES.
// Contoh pembelajaran satu akun lokal, bukan sistem keamanan produksi.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._prefs) {
    _restoreSession();
  }

  final SharedPreferences _prefs;
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';
  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;

  static bool validPassword(String password) {
    return password.length >= 8 &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  Map<String, String> _retrieveAndDecryptDataFromPrefs() {
    final keyString = _prefs.getString('key') ?? '';
    final ivString = _prefs.getString('iv') ?? '';
    final name = _prefs.getString('fulname') ?? '';
    final username = _prefs.getString('username') ?? '';
    final password = _prefs.getString('password') ?? '';
    if ([keyString, ivString, name, username, password].any((v) => v.isEmpty)) {
      return {};
    }
    try {
      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      return {
        'name': encrypter.decrypt64(name, iv: iv),
        'username': encrypter.decrypt64(username, iv: iv),
        'password': encrypter.decrypt64(password, iv: iv),
      };
    } catch (_) {
      return {};
    }
  }

  void _restoreSession() {
    if (_prefs.getBool('isSignedIn') != true) return;
    final data = _retrieveAndDecryptDataFromPrefs();
    if (data.isEmpty) return;
    _isSignedIn = true;
    _username = data['username']!;
    _fullName = data['name']!;
  }

  Future<bool> signUp(String fullName, String username, String password) async {
    fullName = fullName.trim();
    username = username.trim();
    if (fullName.isEmpty || username.isEmpty || !validPassword(password)) {
      return false;
    }
    // Materi menggunakan satu akun pada satu penyimpanan lokal.
    if (_retrieveAndDecryptDataFromPrefs().isNotEmpty) return false;
    final key = encrypt.Key.fromSecureRandom(32);
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    await _prefs.setString('fulname', encrypter.encrypt(fullName, iv: iv).base64);
    await _prefs.setString('username', encrypter.encrypt(username, iv: iv).base64);
    await _prefs.setString('password', encrypter.encrypt(password, iv: iv).base64);
    await _prefs.setString('key', key.base64);
    await _prefs.setString('iv', iv.base64);
    await _prefs.setBool('isSignedIn', false);
    return true;
  }

  Future<bool> signIn(String username, String password) async {
    final data = _retrieveAndDecryptDataFromPrefs();
    if (data.isEmpty ||
    username.trim() != data['username'] ||
    password != data['password']) {
   return false;
    }
    await _prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = data['username']!;
    _fullName = data['name']!;
    notifyListeners();
    return true;
  }

  Future<void> updateFullName(String name) async {
    name = name.trim();
    if (!_isSignedIn || name.isEmpty) return;
    final key = encrypt.Key.fromBase64(_prefs.getString('key')!);
    final iv = encrypt.IV.fromBase64(_prefs.getString('iv')!);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    await _prefs.setString('fulname', encrypter.encrypt(name, iv: iv).base64);
    _fullName = name;
    notifyListeners();
  }

  // Pertemuan 24: kosongkan data akun sesuai instruksi dosen.
  Future<void> signOut() async {
    await _prefs.setBool('isSignedIn', false);
    for (final key in ['fulname', 'username', 'password', 'key', 'iv']) {
      await _prefs.setString(key, '');
    }
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    notifyListeners();
  }
}
