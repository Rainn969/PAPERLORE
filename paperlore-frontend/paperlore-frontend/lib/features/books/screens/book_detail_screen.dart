import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../cart/services/cart_service.dart';

class BookDetailScreen extends StatelessWidget {
  final Map<String, dynamic> book;

  const BookDetailScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final title = book['title']?.toString() ?? 'Untitled';
    final author = book['author']?.toString() ?? 'Unknown author';
    final description =
        book['description']?.toString() ?? 'Belum ada deskripsi buku.';
    final imageUrl = book['cover_url']?.toString() ??
        book['image_url']?.toString() ??
        '';
    final stock = int.tryParse(book['stock']?.toString() ?? '') ?? 0;
    final price = book['price'] ?? 0;
    final category = book['category_name']?.toString() ??
        book['category']?.toString() ??
        'Uncategorized';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 300,
                width: 210,
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.menu_book_rounded,
                            size: 70,
                            color: AppColors.olive,
                          );
                        },
                      )
                    : const Icon(
                        Icons.menu_book_rounded,
                        size: 70,
                        color: AppColors.olive,
                      ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              category.toUpperCase(),
              style: const TextStyle(
                color: AppColors.olive,
                letterSpacing: 2,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.ivory,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'by $author',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              Formatters.currency(price),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              stock > 0 ? 'Stock tersedia: $stock' : 'Stok habis',
              style: TextStyle(
                color: stock > 0
                    ? AppColors.success
                    : AppColors.danger,
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'About this book',
              style: TextStyle(
                color: AppColors.ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.muted,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: stock <= 0
                    ? null
                    : () {
                        CartService.add(book);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Buku ditambahkan ke keranjang.'),
                          ),
                        );
                      },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}