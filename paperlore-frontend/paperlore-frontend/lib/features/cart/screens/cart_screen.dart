import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utils/formatters.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isCheckingOut = false;

  Future<void> checkout() async {
    final items = CartService.items;

    if (items.isEmpty || isCheckingOut) return;

    setState(() {
      isCheckingOut = true;
    });

    try {
      final result = await ApiService.post(
        '/orders',
        body: {
          'items': items.map((item) {
            return {
              'book_id': int.parse(item['id'].toString()),
              'quantity': int.parse(item['quantity'].toString()),
            };
          }).toList(),
        },
      );

      CartService.clear();

      if (!mounted) return;

      final message = result is Map && result['message'] != null
          ? result['message'].toString()
          : 'Pesanan berhasil dibuat.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isCheckingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: CartService.count,
      builder: (context, count, child) {
        final items = CartService.items;

        return Scaffold(
          appBar: AppBar(
            title: Text('My Cart ($count)'),
          ),
          body: items.isEmpty
              ? const _EmptyCart()
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = items[index];

                          final id = int.tryParse(
                                item['id']?.toString() ?? '',
                              ) ??
                              0;

                          final quantity = int.tryParse(
                                item['quantity']?.toString() ?? '',
                              ) ??
                              1;

                          final price = double.tryParse(
                                item['price']?.toString() ?? '',
                              ) ??
                              0;

                          final imageUrl =
                              item['cover_url']?.toString() ??
                                  item['image_url']?.toString() ??
                                  '';

                          return _CartItem(
                            item: item,
                            id: id,
                            quantity: quantity,
                            price: price,
                            imageUrl: imageUrl,
                            onDecrease: () {
                              CartService.decrease(id);
                            },
                            onIncrease: () {
                              CartService.increase(id);
                            },
                            onRemove: () {
                              CartService.remove(id);
                            },
                          );
                        },
                      ),
                    ),
                    _CartSummary(
                      isCheckingOut: isCheckingOut,
                      totalPrice: CartService.totalPrice,
                      onCheckout: checkout,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 60,
            color: AppColors.olive,
          ),
          SizedBox(height: 14),
          Text(
            'Your cart is empty.',
            style: TextStyle(color: AppColors.muted),
          ),
          SizedBox(height: 6),
          Text(
            'Find something interesting to read.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final int id;
  final int quantity;
  final double price;
  final String imageUrl;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  const _CartItem({
    required this.item,
    required this.id,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 76,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.menu_book,
                        color: AppColors.olive,
                      );
                    },
                  )
                : const Icon(
                    Icons.menu_book,
                    color: AppColors.olive,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']?.toString() ?? 'Untitled',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ivory,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(price),
                  style: const TextStyle(
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      onPressed: onDecrease,
                      icon: const Icon(
                        Icons.remove_circle_outline,
                      ),
                      color: AppColors.ivory,
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      quantity.toString(),
                      style: const TextStyle(
                        color: AppColors.ivory,
                      ),
                    ),
                    IconButton(
                      onPressed: onIncrease,
                      icon: const Icon(
                        Icons.add_circle_outline,
                      ),
                      color: AppColors.ivory,
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.danger,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final bool isCheckingOut;
  final double totalPrice;
  final VoidCallback onCheckout;

  const _CartSummary({
    required this.isCheckingOut,
    required this.totalPrice,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(color: AppColors.muted),
                ),
                Text(
                  Formatters.currency(totalPrice),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isCheckingOut ? null : onCheckout,
                child: isCheckingOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}