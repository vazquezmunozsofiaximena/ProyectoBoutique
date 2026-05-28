import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/src/auth/data/repository/auth_repository.dart';
import 'package:myapp/src/orders/data/models/order_model.dart';
import 'package:myapp/src/orders/data/repository/order_repository.dart';
import 'package:intl/intl.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = Provider.of<AuthRepository>(context, listen: false);
    final orderRepository = Provider.of<OrderRepository>(context, listen: false);
    final currentUser = authRepository.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
      ),
      body: currentUser == null
          ? const Center(child: Text('Por favor, inicie sesión para ver sus pedidos.'))
          : StreamBuilder<List<Order>>(
              stream: orderRepository.getOrders(currentUser.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No tienes pedidos todavía.'));
                }

                final orders = snapshot.data!;

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) {
                    final order = orders[i];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ExpansionTile(
                        title: Text('Total: \$${order.totalAmount.toStringAsFixed(2)}'),
                        subtitle: Text(
                          'Fecha: ${order.timestamp != null ? DateFormat('dd/MM/yyyy hh:mm a').format(order.timestamp!) : 'Procesando...'}', // Cadena corregida
                        ),
                        children: order.items.map((prod) {
                          return ListTile(
                            title: Text(prod.name),
                            subtitle: Text('Precio: \$${prod.price.toStringAsFixed(2)}'),
                            trailing: Text('x ${prod.quantity}'),
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
