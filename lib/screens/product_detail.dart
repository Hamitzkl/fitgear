import 'package:flutter/material.dart';

import '../models/product.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Sepet',
    onPressed: () => Navigator.pushNamed(context, '/cart'),
    icon: const Icon(Icons.shopping_bag_outlined),
  );
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün detayı'),
        actions: const [CartButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(product.image, height: 240, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            Text(product.category),
            Text(product.name, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('${product.price} TL', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(product.description),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                onAdd();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Sepete eklendi.')),
                  );
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Sepete ekle'),
            ),
          ],
        ),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart, required this.onChange});

  final ValueNotifier<Map<Product, int>> cart;
  final void Function(Product, int) onChange;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sepet')),
      body: SafeArea(
        child: ValueListenableBuilder<Map<Product, int>>(
          valueListenable: cart,
          builder: (context, quantities, child) {
            final entries = quantities.entries.toList();
            if (entries.isEmpty) {
              return const Center(child: Text('Sepetin boş.'));
            }
            final total = entries.fold<int>(
              0,
              (sum, entry) => sum + entry.key.price * entry.value,
            );
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return ListTile(
                        title: Text(entry.key.name),
                        subtitle: Text(
                          '${entry.value} adet · ${entry.key.price * entry.value} TL',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Adedi azalt',
                              onPressed: () => onChange(entry.key, -1),
                              icon: const Icon(Icons.remove),
                            ),
                            IconButton(
                              tooltip: 'Adedi artır',
                              onPressed: () => onChange(entry.key, 1),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Toplam $total TL',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
