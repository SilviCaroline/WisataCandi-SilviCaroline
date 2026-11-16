
import 'package:flutter/material.dart';
import 'package:wisata_candi_silvi_caroline/models/candi.dart';
import 'package:wisata_candi_silvi_caroline/screens/detail_screen.dart';

class ItemCard extends StatelessWidget {
  // TODO 1: Deklarasikan variabel yang dibutuhkan
  final Candi candi;

  const ItemCard({
    super.key,
    required this.candi,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // TODO 2: Tetapkan parameter shape, margin, dan elevation
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.all(4),
      elevation: 1,
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        // TODO 6: Implementasi routing ke DetailScreen
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(
                candi: candi,
              ),
            ),
          );
        },

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO 3: Buat Image sebagai anak dari Column
            Expanded(
              child: Hero(
                // TODO 7: Implementasi Hero Animation
                tag: 'candi-${candi.name}',

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    candi.imageAsset,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // TODO 4: Buat Text nama candi
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                top: 8,
              ),
              child: Text(
                candi.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // TODO 5: Buat Text jenis candi
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                bottom: 8,
              ),
              child: Text(
                candi.type,
                style: const TextStyle(
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
