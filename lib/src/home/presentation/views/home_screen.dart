import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/src/auth/data/repository/auth_repository.dart';
import 'package:myapp/src/products/data/models/product_model.dart';
import 'package:myapp/src/products/data/repository/product_repository.dart';
import 'package:myapp/src/cart/data/providers/cart_provider.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Stream<List<Product>>? _productsStream;
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  final _searchController = TextEditingController();
  String _selectedCategory = 'Todos';

  @override
  void initState() {
    super.initState();
    // It's safe to use context here because initState is called only once.
    _productsStream = context.read<ProductRepository>().getProducts();
    _searchController.addListener(_filterProducts);
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    // No need for setState if we are using a StreamBuilder that rebuilds
     _filteredProducts = _allProducts.where((product) {
      final matchesCategory = _selectedCategory == 'Todos' || product.category == _selectedCategory;
      final matchesSearch = product.name.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
    setState(() {}); // We still need to call setState to rebuild the widget with the filtered list.
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _getCategories(List<Product> products) {
    final categories = products.map((p) => p.category).toSet().toList();
    categories.sort();
    categories.insert(0, 'Todos');
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = Provider.of<AuthRepository>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moon Sweet'),
        actions: [
            IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => context.go('/cart'),
            ),
            IconButton(
                icon: const Icon(Icons.history),
                onPressed: () => context.go('/orders'),
            ),
             IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => authRepo.signOut(),
            ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: _productsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos disponibles.'));
          }

          _allProducts = snapshot.data!;
          _filterProducts(); 
          final categories = _getCategories(_allProducts);

          return Column(
            children: [
              Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                          hintText: 'Buscar postres...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                           filled: true, 
                          fillColor: Colors.white,
                      ),
                  ),
              ),
              SizedBox(
                  height: 50,
                  child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                          return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: ChoiceChip(
                                  label: Text(category),
                                  selected: _selectedCategory == category,
                                  onSelected: (selected) {
                                      setState(() {
                                          _selectedCategory = category;
                                          _filterProducts();
                                      });
                                  },
                              ),
                          );
                      },
                  ),
              ),
              Expanded(
                child: GridView.builder(
                        padding: const EdgeInsets.all(10.0),
                        itemCount: _filteredProducts.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, childAspectRatio: 3 / 4, crossAxisSpacing: 10, mainAxisSpacing: 10),
                        itemBuilder: (ctx, i) => _buildProductCard(_filteredProducts[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final bool isOutOfStock = product.stock <= 0;
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => context.go('/product/${product.id}'),
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => const Icon(Icons.error, size: 50),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(fontSize: 18, color: Theme.of(context).primaryColor), textAlign: TextAlign.center),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton.icon(
                  onPressed: isOutOfStock ? null : () {
                     cartProvider.addItem(product);
                     ScaffoldMessenger.of(context).hideCurrentSnackBar();
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('"${product.name}" añadido al carrito!'),
                        duration: const Duration(seconds: 2),
                        action: SnackBarAction(label: 'VER CARRITO', onPressed: () => context.go('/cart')),
                      ));
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(isOutOfStock ? 'Agotado' : 'Añadir'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: isOutOfStock ? Colors.grey : Theme.of(context).primaryColor,
                      foregroundColor: Colors.white
                  ),
                ),
              ),
            ],
          ),
          if (isOutOfStock)
            Positioned.fill(
              child: Container(
                color: const Color.fromRGBO(0, 0, 0, 0.5),
                child: const Center(
                  child: Text('AGOTADO', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
