import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_detail.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.products});

  final Future<List<Product>> products;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _query = '';
  String? _category;
  bool _grid = true;

  String _normalize(String value) =>
      value.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Liste görünümü' : 'Izgara görünümü',
            onPressed: () => setState(() => _grid = !_grid),
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
          ),
          const CartButton(),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Product>>(
          future: widget.products,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Ürünler yüklenemedi.'));
            }
            final products = snapshot.data;
            if (products == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final categories = products
                .map((product) => product.category)
                .toSet();
            final filtered = products.where((product) {
              final matchesCategory =
                  _category == null || _category == product.category;
              return matchesCategory &&
                  _normalize(product.name).contains(_normalize(_query));
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Ürün ara',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _query = value.trim()),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (final category in <String?>[null, ...categories])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category ?? 'Tümü'),
                              selected: _category == category,
                              onSelected: (selected) => setState(
                                () => _category = selected ? category : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: _buildProducts(filtered)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProducts(List<Product> products) {
    if (products.isEmpty) {
      return const Center(child: Text('Aramana uygun ürün bulunamadı.'));
    }
    const padding = EdgeInsets.all(12);
    if (!_grid) {
      return ListView.builder(
        padding: padding,
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            child: ListTile(
              leading: Image.asset(product.image, width: 56),
              title: Text(product.name),
              subtitle: Text('${product.price} TL'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openProduct(product),
            ),
          );
        },
      );
    }

    return GridView.builder(
      padding: padding,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisExtent: 200,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openProduct(product),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: Image.asset(product.image, fit: BoxFit.cover)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${product.price} TL',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openProduct(Product product) =>
      Navigator.pushNamed(context, '/product', arguments: product);
}
