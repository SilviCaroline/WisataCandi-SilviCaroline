import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/candi.dart';
import '../screens/profile_screen.dart';
import '../providers/favorite_provider.dart';
import '../providers/auth_provider.dart';

class DetailScreen extends StatefulWidget {
  final Candi candi;
  const DetailScreen({super.key, required this.candi});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // Status sudah dimuat oleh Provider saat aplikasi mulai (Pertemuan 22).
  // Tidak perlu menduplikasi status dalam variabel lokal atau initState.
  bool _busy = false;

  Future<void> _toggleFavorite() async {
    if (!context.read<AuthProvider>().isSignedIn) {
      Navigator.pushNamed(context, '/signin');
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<FavoriteProvider>().toggle(widget.candi.name);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan favorit.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openGallery(String imageUrl) {
    showDialog(context: context, builder: (dialogContext) => Dialog(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        SizedBox(width: double.infinity, height: 350, child: InteractiveViewer(
          minScale: 1, maxScale: 4,
          child: CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain,
            placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
            errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.white))),
        )),
        Positioned(top: 8, right: 8, child: IconButton(onPressed: () => Navigator.pop(dialogContext), icon: const Icon(Icons.close, color: Colors.white))),
      ]),
    ));
  }

  Widget _infoRow(IconData icon, Color color, String label, String value) {
    return Row(children: [
      Icon(icon, color: color), const SizedBox(width: 8),
      SizedBox(width: 70, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
      Expanded(child: Text(': $value')),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final candi = widget.candi;
    final isSignedIn = context.watch<AuthProvider>().isSignedIn;
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isFavorite = isSignedIn && favoriteProvider.isFavorite(candi.name);
    return Scaffold(
      body: SingleChildScrollView(child: Column(children: [
        // DetailHeader
        Stack(children: [
          Hero(
            // Pertemuan 25: tag Hero sama dengan ItemCard.
            tag: widget.candi.imageAsset,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(candi.imageAsset, width: double.infinity, height: 300, fit: BoxFit.cover),
            )),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32), child: Container(
            decoration: BoxDecoration(color: Colors.deepPurple[100]?.withValues(alpha: 0.8), shape: BoxShape.circle),
            child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
          )),
        ]),
        // DetailInfo
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text(candi.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            IconButton(onPressed: _busy ? null : _toggleFavorite,
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : null)),
          ]),
          const SizedBox(height: 16),
          _infoRow(Icons.place, Colors.red, 'Lokasi', candi.location),
          _infoRow(Icons.calendar_month, Colors.blue, 'Dibangun', candi.built),
          _infoRow(Icons.house, Colors.green, 'Tipe', candi.type),
          const SizedBox(height: 16), Divider(color: Colors.deepPurple.shade100), const SizedBox(height: 16),
          const Text('Deskripsi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16), Text(candi.description),
        ])),
        // DetailGallery
        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Divider(color: Colors.deepPurple.shade100),
          const Text('Galeri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(height: 100, child: ListView.builder(
            scrollDirection: Axis.horizontal, itemCount: candi.imageUrls.length,
            itemBuilder: (context, index) => Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
              onTap: () => _openGallery(candi.imageUrls[index]),
              child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.deepPurple.shade100, width: 2)),
                child: ClipRRect(borderRadius: BorderRadius.circular(10), child: CachedNetworkImage(
                  imageUrl: candi.imageUrls[index], width: 120, height: 120, fit: BoxFit.cover,
                  placeholder: (context, url) => Container(width: 120, height: 120, color: Colors.deepPurple[50]),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                )),
              ),
            )),
          )),
          const SizedBox(height: 4), const Text('Tap untuk memperbesar', style: TextStyle(fontSize: 12, color: Colors.black54)),
        ])),
      ])),
      floatingActionButton: FloatingActionButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())), child: const Icon(Icons.person)),
    );
  }
}
