import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/profile_info_item.dart';
import '../providers/favorite_provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  void _signIn() => Navigator.pushNamed(context, '/signin');

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Sign Out'),
      content: const Text('Keluar dan hapus data akun lokal? Kamu perlu mendaftar kembali.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Keluar', style: TextStyle(color: Colors.red))),
      ],
    ));
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal keluar dari akun.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editFullName() async {
    String newName = context.read<AuthProvider>().fullName;
    final result = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Edit Nama'),
      content: TextFormField(initialValue: newName, onChanged: (value) => newName = value,
        decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
        TextButton(onPressed: () { if (newName.trim().isNotEmpty) Navigator.pop(dialogContext, newName.trim()); }, child: const Text('Simpan')),
      ],
    ));
    if (!mounted || result == null) return;
    try {
      await context.read<AuthProvider>().updateFullName(result);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan nama.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favoriteCount = context.watch<FavoriteProvider>().count;
    return Scaffold(
      body: Stack(children: [
        Container(height: 200, width: double.infinity, color: Colors.deepPurple),
        SingleChildScrollView(child: Column(children: [
          Padding(padding: const EdgeInsets.only(top: 130), child: Align(
            alignment: Alignment.center,
            child: Stack(alignment: Alignment.bottomRight, children: [
              Container(decoration: BoxDecoration(border: Border.all(color: Colors.deepPurple, width: 2), shape: BoxShape.circle),
                child: const CircleAvatar(radius: 50, backgroundImage: AssetImage('images/placeholder_image.png'))),
              if (auth.isSignedIn) const Icon(Icons.camera_alt, color: Colors.deepPurple),
            ]),
          )),
          const SizedBox(height: 20),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
            ProfileInfoItem(icon: Icons.lock, label: 'Pengguna', value: auth.isSignedIn ? auth.username : '-', iconColor: Colors.amber),
            const SizedBox(height: 10), Divider(color: Colors.deepPurple[100]), const SizedBox(height: 10),
            ProfileInfoItem(icon: Icons.person, label: 'Nama', value: auth.isSignedIn ? auth.fullName : '-', showEditIcon: auth.isSignedIn,
              onEditPressed: _editFullName, iconColor: Colors.blue),
            const SizedBox(height: 10), Divider(color: Colors.deepPurple[100]), const SizedBox(height: 10),
            ProfileInfoItem(icon: Icons.favorite, label: 'Favorit', value: auth.isSignedIn ? '$favoriteCount' : '0', iconColor: Colors.red),
            const SizedBox(height: 24), Divider(color: Colors.deepPurple[100]), const SizedBox(height: 20),
            auth.isSignedIn
              ? TextButton(onPressed: _busy ? null : _confirmSignOut, child: const Text('Sign Out', style: TextStyle(color: Colors.red)))
              : TextButton(onPressed: _signIn, child: const Text('Sign In', style: TextStyle(color: Colors.green))),
            const SizedBox(height: 20),
          ])),
        ])),
      ]),
    );
  }
}
