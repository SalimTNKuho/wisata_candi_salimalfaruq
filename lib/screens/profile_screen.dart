import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi_salimalfaruq/providers/auth_provider.dart';
import 'package:wisata_candi_salimalfaruq/providers/favorite_provider.dart';
import 'package:wisata_candi_salimalfaruq/widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Tugas P26: Variabel untuk menyimpan path gambar profil dan instance ImagePicker
  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Tugas P26: Memuat path gambar profil yang tersimpan di SharedPreferences saat widget diinisialisasi
    _loadProfileImage();
  }

  // Tugas P26: Fungsi untuk memuat path gambar dari SharedPreferences dengan key 'profile_image_path'
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path') ?? '';
    if (savedPath.isNotEmpty) {
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  // Tugas P26: Fungsi untuk mengambil gambar dari kamera/galeri dan menyimpan path-nya ke SharedPreferences
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      if (!mounted) return;
      setState(() {
        _imageFile = pickedFile.path;
      });
      // Simpan path dari gambar dengan nama 'profile_image_path' ke dalam SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
    }
  }

  // Tugas P26: Opsi pemilih sumber gambar (Galeri atau Kamera) menggunakan ModalBottomSheet
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  void signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  void signOut() {
    context.read<AuthProvider>().signOut();
  }

  void _showEditDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController(
      text: context.read<AuthProvider>().fullName,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Nama'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  context.read<AuthProvider>().editFullName(controller.text.trim());
                }
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().count;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // ProfileHeader (foto profil)
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 200 - 50),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            // Tugas P26: Menampilkan gambar profil jika ada, atau placeholder jika belum ada
                            backgroundImage: auth.isSignedIn &&
                                    _imageFile.isNotEmpty &&
                                    File(_imageFile).existsSync()
                                ? FileImage(File(_imageFile)) as ImageProvider
                                : const AssetImage(
                                    'images/placeholder_image.png',
                                  ),
                          ),
                        ),
                        // Tugas P26: IconButton kamera untuk memicu pengembilan gambar
                        if (auth.isSignedIn)
                          IconButton(
                            onPressed: _showPicker,
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                // ProfileInfo (info pengguna)
                ProfileInfoItem(
                  icon: Icons.lock,
                  label: 'Pengguna',
                  value: auth.isSignedIn ? auth.username : '',
                  iconColor: Colors.amber,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.person,
                  label: 'Nama',
                  value: auth.isSignedIn ? auth.fullName : '',
                  showEditIcon: auth.isSignedIn,
                  onEditPressed: () => _showEditDialog(context),
                  iconColor: Colors.blue,
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.favorite,
                  label: 'Favorit',
                  value: favoriteCount > 0 ? '$favoriteCount' : '',
                  iconColor: Colors.red,
                ),

                // ProfileActions (tombol sign in/out)
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 20),
                auth.isSignedIn
                    ? TextButton(
                        onPressed: signOut,
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: signIn,
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
