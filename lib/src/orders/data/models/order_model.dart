import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/src/cart/data/models/cart_item_model.dart';

class Order {
  final String? id; // El ID es opcional, ya que no se tiene al crear
  final String userId;
  final double totalAmount;
  final List<CartItem> items;
  final DateTime? timestamp; // El timestamp de lectura es DateTime

  Order({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.items,
    this.timestamp,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      items: (data['items'] as List<dynamic>? ?? [])
          .map((itemData) => CartItem.fromMap(itemData as Map<String, dynamic>))
          .toList(),
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalAmount': totalAmount,
      'items': items.map((item) => item.toMap()).toList(),
      'timestamp': FieldValue.serverTimestamp(), // Se usa FieldValue solo al escribir
    };
  }
}
