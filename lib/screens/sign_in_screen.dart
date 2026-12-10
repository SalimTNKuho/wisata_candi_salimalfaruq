import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../providers/auth_provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;

  void _signIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String savedUsernameBase64 = prefs.getString('username') ?? '';
    final String savedPasswordBase64 = prefs.getString('password') ?? '';
    final String savedFullNameBase64 = prefs.getString('fullname') ?? '';
    final String savedKeyString = prefs.getString('key') ?? '';
    final String savedIvString = prefs.getString('iv') ?? '';

    final String enteredUsername = _usernameController.text.trim();
    final String enteredPassword = _passwordController.text.trim();

    if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
      setState(() {
        _errorText = 'Nama pengguna dan kata sandi harus diisi.';
      });
      return;
    }

    if (savedUsernameBase64.isEmpty ||
        savedPasswordBase64.isEmpty ||
        savedKeyString.isEmpty ||
        savedIvString.isEmpty) {
      setState(() {
        _errorText = 'Pengguna belum terdaftar. Silakan daftar terlebih dahulu.';
      });
      return;
    }

    try {
      final key = encrypt.Key.fromBase64(savedKeyString);
      final iv = encrypt.IV.fromBase64(savedIvString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final decryptedUsername = encrypter.decrypt64(savedUsernameBase64, iv: iv);
      final decryptedPassword = encrypter.decrypt64(savedPasswordBase64, iv: iv);
      final decryptedFullName = encrypter.decrypt64(savedFullNameBase64, iv: iv);

      if (enteredUsername == decryptedUsername && enteredPassword == decryptedPassword) {
        setState(() {
          _errorText = '';
        });

        // Memperbarui status login di AuthProvider agar ProfileScreen ikut berubah
        if (mounted) {
          await context.read<AuthProvider>().signIn(decryptedUsername, decryptedFullName);
        }

        // Pemanggilan untuk menghapus semua halaman dalam tumpukan navigasi
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          Navigator.pushReplacementNamed(context, '/');
        }
      } else {
        setState(() {
          _errorText = 'Nama pengguna atau kata sandi salah.';
        });
      }
    } catch (e) {
      setState(() {
        _errorText = 'Terjadi kesalahan saat dekripsi data.';
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorText.isNotEmpty ? _errorText : null,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                    child: const Text("Belum punya akun? Daftar di sini."),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
