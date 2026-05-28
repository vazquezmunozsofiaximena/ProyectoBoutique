import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/src/products/data/repository/product_repository.dart';
import 'package:myapp/src/products/data/models/product_model.dart';
import 'package:myapp/src/cart/data/providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final productRepository = Provider.of<ProductRepository>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Producto')),
      body: FutureBuilder<Product?>(
        future: productRepository.getProductById(productId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Producto no encontrado.'));
          }

          final product = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Image.network(product.imageUrl, fit: BoxFit.cover, height: 300, width: double.infinity),
                const SizedBox(height: 10),
                Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 10),
                Text('\$${product.price.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(product.description, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                ),
                 const SizedBox(height: 20),
                ElevatedButton(
                  child: const Text('Añadir al carrito'),
                  onPressed: () {
                    Provider.of<CartProvider>(context, listen: false).addItem(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('¡Añadido al carrito!'), duration: Duration(seconds: 2)),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
