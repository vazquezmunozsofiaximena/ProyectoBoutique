import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository with ChangeNotifier {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  bool _isAdmin = false;

  AuthRepository({required FirebaseAuth firebaseAuth, required FirebaseFirestore firestore})
      : _firebaseAuth = firebaseAuth,
        _firestore = firestore {
    _firebaseAuth.authStateChanges().listen((user) async {
      await checkAdminStatus();
      notifyListeners();
    });
  }

  User? get currentUser => _firebaseAuth.currentUser;
  bool get isAuthenticated => currentUser != null;
  bool get isAdmin => _isAdmin;

  Future<void> checkAdminStatus() async {
    final user = _firebaseAuth.currentUser;
    bool previousAdminStatus = _isAdmin;
    if (user == null) {
      _isAdmin = false;
    } else {
      try {
        final idTokenResult = await user.getIdTokenResult(true);
        _isAdmin = idTokenResult.claims?['admin'] == true;
      } catch (e) {
        debugPrint('Error checking admin status: $e');
        _isAdmin = false;
      }
    }
    if (_isAdmin != previousAdminStatus) {
      notifyListeners();
    }
  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await checkAdminStatus();
    return userCredential.user;
  }

  Future<User?> createUserWithEmailAndPassword(String email, String password) async {
    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await checkAdminStatus();
    return userCredential.user;
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
