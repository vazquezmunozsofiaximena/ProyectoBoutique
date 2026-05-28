import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/src/auth/data/repository/auth_repository.dart';
import 'package:myapp/src/auth/presentation/views/login_screen.dart';
import 'package:myapp/src/auth/presentation/views/register_screen.dart';
import 'package:myapp/src/auth/presentation/views/role_selection_screen.dart';
import 'package:myapp/src/auth/presentation/views/admin_login_screen.dart';
import 'package:myapp/src/home/presentation/views/home_screen.dart';
import 'package:myapp/src/products/data/models/product_model.dart';
import 'package:myapp/src/product_detail/presentation/views/product_detail_screen.dart';
import 'package:myapp/src/cart/presentation/views/cart_screen.dart';
import 'package:myapp/src/checkout/presentation/views/checkout_screen.dart';
import 'package:myapp/src/orders/presentation/views/my_orders_screen.dart';
import 'package:myapp/src/profile/presentation/views/profile_screen.dart';
import 'package:myapp/src/admin/presentation/views/admin_dashboard_screen.dart';
import 'package:myapp/src/admin/presentation/views/add_product_screen.dart';
import 'package:myapp/src/admin/presentation/views/edit_product_screen.dart';
import 'package:myapp/src/shared/widgets/main_scaffold.dart';

class AppRouter {
  final AuthRepository _authRepository;
  AppRouter(this._authRepository);

  late final GoRouter router = GoRouter(
    initialLocation: '/welcome',
    refreshListenable: _authRepository,
    routes: <RouteBase>[
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
       GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: GlobalKey<NavigatorState>(),
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/product/:id',
            builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const MyOrdersScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/add-product',
        builder: (context, state) => const AddProductScreen(),
      ),
      GoRoute(
        path: '/edit-product',
        builder: (context, state) => EditProductScreen(product: state.extra as Product),
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final bool loggedIn = _authRepository.isAuthenticated;
      final bool isAdmin = _authRepository.isAdmin;
      final bool isPublicRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register' || state.matchedLocation == '/admin-login' || state.matchedLocation == '/welcome' || state.matchedLocation == '/home';

      final adminPaths = ['/admin', '/add-product', '/edit-product'];
      final bool isAdminPath = adminPaths.any((path) => state.matchedLocation.startsWith(path));

      if (isAdminPath && !isAdmin) {
        return '/home'; 
      }

      if (!loggedIn && !isPublicRoute) {
         return '/welcome';
      }

      return null;
    },
  );
}
