import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/product.dart';
import 'screens/catalog.dart';
import 'screens/product_detail.dart';

void main() => runApp(const FitGear());

class FitGear extends StatefulWidget {
  const FitGear({super.key});

  @override
  State<FitGear> createState() => _FitGearState();
}

class _FitGearState extends State<FitGear> {
  late final Future<List<Product>> _products = _loadProducts();
  final _cart = ValueNotifier<Map<Product, int>>({});

  Future<List<Product>> _loadProducts() async {
    final source = await rootBundle.loadString('assets/products.json');
    final items = jsonDecode(source) as List<dynamic>;
    return items
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _changeQuantity(Product product, int change) {
    final quantities = Map<Product, int>.of(_cart.value);
    final next = (quantities[product] ?? 0) + change;
    if (next <= 0) {
      quantities.remove(product);
    } else {
      quantities[product] = next;
    }
    _cart.value = quantities;
  }

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitGear',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffc8f36b),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
      routes: {
        '/catalog': (_) => CatalogScreen(products: _products),
        '/cart': (_) => CartScreen(cart: _cart, onChange: _changeQuantity),
      },
      onGenerateRoute: (settings) {
        if (settings.name != '/product') return null;
        final product = settings.arguments as Product;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProductDetailScreen(
            product: product,
            onAdd: () => _changeQuantity(product, 1),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('FitGear'),
        actions: const [CartButton()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/dumbbell.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Antrenman ekipmanları',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dambıl, direnç bandı ve antrenman aksesuarlarını keşfet.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/catalog'),
                    child: const Text('Kataloğu aç'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
