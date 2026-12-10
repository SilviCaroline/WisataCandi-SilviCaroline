import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/profile_info_item.dart';
import '../providers/favorite_provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  // PERTEMUAN 26: Integrasi Kamera dan Gambar
  final ImagePicker picker = ImagePicker();

  Uint8List? _imageBytes;

  // Memuat foto profil ketika halaman dibuka
  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  // Mengambil foto profil yang tersimpan
  Future<void> _loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final imagePath =
          prefs.getString('profile_image_path') ?? '';

      if (imagePath.isEmpty) return;

      Uint8List bytes;

      if (kIsWeb) {
        // Membaca gambar yang tersimpan pada browser
        bytes = Uri.parse(imagePath).data!.contentAsBytes();
      } else {
        // Membaca gambar dari penyimpanan perangkat
        bytes = await XFile(imagePath).readAsBytes();
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
      });
    } catch (_) {
      // Gunakan foto bawaan jika gambar tidak ditemukan
      if (!mounted) return;

      setState(() {
        _imageBytes = null;
      });
    }
  }

  // PERTEMUAN 26: Mengambil gambar
  Future<void> _getImage(ImageSource source) async {
    if (_busy) return;

    if (!context.read<AuthProvider>().isSignedIn) {
      _signIn();
      return;
    }

    setState(() {
      _busy = true;
    });

    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (!mounted) return;

      final prefs = await SharedPreferences.getInstance();

      String imagePath;

      if (kIsWeb) {
        // Simpan gambar dalam bentuk Data URI untuk Web
        imagePath = Uri.dataFromBytes(bytes).toString();
      } else {
        // Simpan gambar secara lokal pada perangkat
        final directory =
            await getApplicationDocumentsDirectory();

        imagePath =
            '${directory.path}/profile_image.jpg';

        await pickedFile.saveTo(imagePath);
      }

      // Menyimpan path gambar sesuai materi dosen
      final saved = await prefs.setString(
        'profile_image_path',
        imagePath,
      );

      if (!saved) {
        throw Exception('Gagal menyimpan foto');
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Foto profil berhasil diperbarui.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengambil gambar. Periksa izin kamera atau galeri.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // PERTEMUAN 26: Modal Bottom Sheet
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Judul pemilihan gambar
              const ListTile(
                title: Text(
                  'Image Source',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Pilihan Gallery
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Colors.deepPurple,
                ),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _getImage(ImageSource.gallery);
                },
              ),

              // Pilihan Camera
              ListTile(
                leading: const Icon(
                  Icons.photo_camera,
                  color: Colors.deepPurple,
                ),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _getImage(ImageSource.camera);
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // Navigasi menuju Sign In
  void _signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  // Konfirmasi Sign Out
  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text(
            'Keluar dan hapus data akun lokal? '
            'Kamu perlu mendaftar kembali.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Keluar',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _busy = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      // Hapus referensi foto profil ketika logout
      await prefs.remove('profile_image_path');

      if (!mounted) return;

      await context.read<AuthProvider>().signOut();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/signin',
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal keluar dari akun.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // Fungsi Edit Nama
  Future<void> _editFullName() async {
    String newName =
        context.read<AuthProvider>().fullName;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Nama'),

          content: TextFormField(
            initialValue: newName,
            onChanged: (value) {
              newName = value;
            },
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              border: OutlineInputBorder(),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),

            TextButton(
              onPressed: () {
                if (newName.trim().isNotEmpty) {
                  Navigator.pop(
                    dialogContext,
                    newName.trim(),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      await context
          .read<AuthProvider>()
          .updateFullName(result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan nama.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final favoriteCount =
        context.watch<FavoriteProvider>().count;

    return Scaffold(
      body: Stack(
        children: [
          // Background Profile
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                // ProfileHeader
                Padding(
                  padding: const EdgeInsets.only(
                    top: 130,
                  ),
                  child: Align(
                    alignment: Alignment.center,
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

                          // PERTEMUAN 26: Foto Profil
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage:
                                auth.isSignedIn &&
                                        _imageBytes != null
                                    ? MemoryImage(
                                        _imageBytes!,
                                      )
                                    : const AssetImage(
                                        'images/placeholder_image.png',
                                      ),
                          ),
                        ),

                        // PERTEMUAN 26: Tombol Kamera
                        if (auth.isSignedIn)
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed:
                                  _busy ? null : _showPicker,
                              icon: const Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ProfileInfo
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      // Username
                      ProfileInfoItem(
                        icon: Icons.lock,
                        label: 'Pengguna',
                        value: auth.isSignedIn
                            ? auth.username
                            : '-',
                        iconColor: Colors.amber,
                      ),

                      const SizedBox(height: 10),

                      Divider(
                        color: Colors.deepPurple[100],
                      ),

                      const SizedBox(height: 10),

                      // Nama Lengkap
                      ProfileInfoItem(
                        icon: Icons.person,
                        label: 'Nama',
                        value: auth.isSignedIn
                            ? auth.fullName
                            : '-',
                        showEditIcon: auth.isSignedIn,
                        onEditPressed: _editFullName,
                        iconColor: Colors.blue,
                      ),

                      const SizedBox(height: 10),

                      Divider(
                        color: Colors.deepPurple[100],
                      ),

                      const SizedBox(height: 10),

                      // Jumlah Favorit
                      ProfileInfoItem(
                        icon: Icons.favorite,
                        label: 'Favorit',
                        value: auth.isSignedIn
                            ? '$favoriteCount'
                            : '0',
                        iconColor: Colors.red,
                      ),

                      const SizedBox(height: 24),

                      Divider(
                        color: Colors.deepPurple[100],
                      ),

                      const SizedBox(height: 20),

                      // Tombol Sign In dan Sign Out
                      auth.isSignedIn
                          ? TextButton(
                              onPressed: _busy
                                  ? null
                                  : _confirmSignOut,
                              child: const Text(
                                'Sign Out',
                                style: TextStyle(
                                  color: Colors.red,
                                ),
                              ),
                            )
                          : TextButton(
                              onPressed: _signIn,
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  color: Colors.green,
                                ),
                              ),
                            ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}