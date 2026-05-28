import 'package:flutter/material.dart';
import 'package:myapp/src/auth/data/repositories/auth_repository.dart';
import 'package:myapp/src/auth/domain/entities/user_entity.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserEntity? get user => _authRepository.currentUser;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final user = await _authRepository.signInWithEmailAndPassword(email, password);
      if (user == null) {
        _setErrorMessage('Error en el inicio de sesión. Por favor, comprueba tus credenciales.');
        return false;
      }
      return true;
    } catch (e) {
      _setErrorMessage(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createUserWithEmailAndPassword(String email, String password) async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final user = await _authRepository.createUserWithEmailAndPassword(email, password);
      if (user == null) {
        _setErrorMessage('Error en el registro. Por favor, inténtalo de nuevo.');
        return false;
      }
      return true;
    } catch (e) {
      _setErrorMessage(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}
