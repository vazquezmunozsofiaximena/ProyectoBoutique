import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart' hide Order; // Ocultar la clase Order de firestore
import 'package:myapp/src/orders/data/models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Future<void> addOrder(Order order) async {
    try {
      await _firestore.collection('orders').add(order.toMap());
    } catch (e, s) {
      developer.log(
        'Error al añadir el pedido',
        name: 'OrderRepository',
        error: e,
        stackTrace: s,
      );
      throw Exception('No se pudo añadir el pedido');
    }
  }

  Stream<List<Order>> getOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          try {
            return snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
          } catch (e, s) {
            developer.log(
              'Error al procesar los pedidos',
              name: 'OrderRepository',
              error: e,
              stackTrace: s,
            );
            return []; // Devolver una lista vacía en caso de error
          }
        });
  }
}
