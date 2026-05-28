import 'package:flutter/material.dart';
import 'package:myapp/src/auth/data/repository/auth_repository.dart';
import 'package:myapp/src/cart/data/models/cart_item_model.dart';
import 'package:myapp/src/cart/data/repository/cart_repository.dart';
import 'dart:async';

class CartProvider with ChangeNotifier {
  final CartRepository _cartRepository;
  final AuthRepository _authRepository;
  StreamSubscription? _cartSubscription;
  List<CartItem> _items = [];
  bool _userLoaded = false;

  CartProvider({
    required CartRepository cartRepository,
    required AuthRepository authRepository,
  })  : _cartRepository = cartRepository,
        _authRepository = authRepository {
    _authRepository.addListener(_onAuthChanged);
    _onAuthChanged(); // Initial check
  }

  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  void _onAuthChanged() {
    if (_authRepository.currentUser != null) {
      if (!_userLoaded) { // Prevent multiple subscriptions
        _cartSubscription = _cartRepository.getCartItems(_authRepository.currentUser!.uid).listen((items) {
          _items = items;
          notifyListeners();
        });
        _userLoaded = true;
      }
    } else {
      _cartSubscription?.cancel();
      _items = [];
      _userLoaded = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(CartItem item) async {
    if (_authRepository.currentUser != null) {
      final existingItemIndex = _items.indexWhere((i) => i.productId == item.productId);
      if (existingItemIndex != -1) {
        final existingItem = _items[existingItemIndex];
        final updatedItem = existingItem.copyWith(quantity: existingItem.quantity + 1);
        await _cartRepository.updateCartItem(_authRepository.currentUser!.uid, updatedItem);
      } else {
        await _cartRepository.addToCart(_authRepository.currentUser!.uid, item);
      }
    }
  }

  Future<void> removeFromCart(String itemId) async {
    if (_authRepository.currentUser != null) {
      await _cartRepository.removeFromCart(_authRepository.currentUser!.uid, itemId);
    }
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    if (_authRepository.currentUser != null) {
      final itemIndex = _items.indexWhere((i) => i.id == itemId);
      if (itemIndex != -1) {
        if (quantity > 0) {
          final updatedItem = _items[itemIndex].copyWith(quantity: quantity);
          await _cartRepository.updateCartItem(_authRepository.currentUser!.uid, updatedItem);
        } else {
          await removeFromCart(itemId);
        }
      }
    }
  }

  Future<void> clearCart() async {
    if (_authRepository.currentUser != null) {
      await _cartRepository.clearCart(_authRepository.currentUser!.uid);
    }
  }

    void updateUser() {
    _onAuthChanged();
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    _authRepository.removeListener(_onAuthChanged);
    super.dispose();
  }
}
