import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;

  AuthProvider() {
    loadUserData();
  }

  // Memuat status login & data user dari SharedPreferences saat aplikasi dibuka
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    _isSignedIn = prefs.getBool('isSignedIn') ?? false;

    final savedUsernameBase64 = prefs.getString('username') ?? '';
    final savedFullNameBase64 = prefs.getString('fullname') ?? '';
    final savedKeyString = prefs.getString('key') ?? '';
    final savedIvString = prefs.getString('iv') ?? '';

    if (savedKeyString.isNotEmpty && savedIvString.isNotEmpty) {
      try {
        final key = encrypt.Key.fromBase64(savedKeyString);
        final iv = encrypt.IV.fromBase64(savedIvString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        _username = savedUsernameBase64.isNotEmpty
            ? encrypter.decrypt64(savedUsernameBase64, iv: iv)
            : '';
        _fullName = savedFullNameBase64.isNotEmpty
            ? encrypter.decrypt64(savedFullNameBase64, iv: iv)
            : '';
      } catch (e) {
        _username = savedUsernameBase64;
        _fullName = savedFullNameBase64;
      }
    } else {
      _username = savedUsernameBase64;
      _fullName = savedFullNameBase64;
    }

    notifyListeners();
  }

  // Dipanggil saat berhasil Sign In
  Future<void> signIn(String username, String fullName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    notifyListeners();
  }

  // Dipanggil saat Sign Out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fullname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    notifyListeners();
  }

  // Dipanggil untuk memperbarui nama lengkap dengan enkripsi
  Future<void> editFullName(String newFullName) async {
    final prefs = await SharedPreferences.getInstance();
    final savedKeyString = prefs.getString('key');
    final savedIvString = prefs.getString('iv');

    if (savedKeyString != null && savedIvString != null) {
      try {
        final key = encrypt.Key.fromBase64(savedKeyString);
        final iv = encrypt.IV.fromBase64(savedIvString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));
        final encryptedName = encrypter.encrypt(newFullName, iv: iv);
        await prefs.setString('fullname', encryptedName.base64);
      } catch (e) {
        await prefs.setString('fullname', newFullName);
      }
    } else {
      await prefs.setString('fullname', newFullName);
    }

    _fullName = newFullName;
    notifyListeners();
  }
}
