import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/candi_data.dart';
import '../models/candi.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../widgets/item_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});
  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();
    final List<Candi> favoriteCandis = candiList.where((candi) => favoriteProvider.isFavorite(candi.name)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite')),
      body: !auth.isSignedIn
        ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Silakan Sign In untuk melihat favorit.'),
            TextButton(onPressed: () => Navigator.pushNamed(context, '/signin'), child: const Text('Sign In')),
          ]))
        : favoriteCandis.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.favorite_border, size: 80, color: Colors.deepPurple[200]),
              const SizedBox(height: 16),
              const Text('Belum ada candi favorit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 8),
              const Text('Tambahkan candi yang kamu sukai.', style: TextStyle(color: Colors.black54)),
            ]))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
              padding: const EdgeInsets.all(8),
              itemCount: favoriteCandis.length,
              itemBuilder: (context, index) => ItemCard(candi: favoriteCandis[index]),
            ),
    );
  }
}
