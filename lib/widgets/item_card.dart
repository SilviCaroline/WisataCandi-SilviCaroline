import 'package:flutter/material.dart';
import '../models/candi.dart';
import '../screens/detail_screen.dart';

class ItemCard extends StatelessWidget {
  final Candi candi;
  const ItemCard({super.key, required this.candi});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.all(4),
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Pertemuan 20: navigasi dan interaksi pengguna.
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(candi: candi))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Hero(
            // Pertemuan 25: tag sama dengan DetailScreen.
            tag: candi.imageAsset,
            child: ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.asset(candi.imageAsset, width: double.infinity, fit: BoxFit.cover)),
          )),
          Padding(padding: const EdgeInsets.only(left: 16, top: 8), child: Text(candi.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          Padding(padding: const EdgeInsets.only(left: 16, bottom: 8), child: Text(candi.type, style: const TextStyle(fontSize: 12))),
        ]),
      ),
    );
  }
}
