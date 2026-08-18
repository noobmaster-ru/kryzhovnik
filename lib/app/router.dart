import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/orders_screen.dart';
import '../features/account/presentation/profile_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/blog/presentation/blog_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/catalog/data/catalog_models.dart';
import '../features/catalog/presentation/catalog_screen.dart';
import '../features/chat/presentation/chat_screen.dart';
import '../features/checkout/presentation/checkout_screen.dart';
import '../features/checkout/presentation/order_success_screen.dart';
import '../features/contacts/presentation/contacts_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/legal/presentation/web_page_screen.dart';
import '../features/product/presentation/product_screen.dart';
import 'shell/tab_shell.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Маршруты повторяют URL сайта → deep links `https://крыжовник.рф/...` открываются напрямую.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, __) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                builder: (_, state) => CatalogScreen(
                  initialQuery: CatalogQuery.fromUri(state.uri.queryParametersAll),
                  key: ValueKey(state.uri.query),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/cart', builder: (_, __) => const CartScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (_, __) => const ProfileScreen(),
                routes: [
                  GoRoute(path: 'orders', builder: (_, __) => const OrdersScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/product/:id',
        builder: (_, state) => ProductScreen(
          productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
          preview: state.extra is Variation ? state.extra! as Variation : null,
        ),
      ),
      GoRoute(
          parentNavigatorKey: _rootKey,
          path: '/login',
          builder: (_, s) => LoginScreen(redirect: s.uri.queryParameters['next'])),
      GoRoute(
          parentNavigatorKey: _rootKey,
          path: '/register',
          builder: (_, __) => const RegisterScreen()),
      GoRoute(
          parentNavigatorKey: _rootKey,
          path: '/checkout',
          builder: (_, __) => const CheckoutScreen()),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/checkout/success',
        builder: (_, s) => OrderSuccessScreen(
          orderId: s.uri.queryParameters['order'] ?? '',
          total: double.tryParse(s.uri.queryParameters['total'] ?? '') ?? 0,
        ),
      ),
      GoRoute(parentNavigatorKey: _rootKey, path: '/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(
          parentNavigatorKey: _rootKey,
          path: '/contacts',
          builder: (_, __) => const ContactsScreen()),
      GoRoute(parentNavigatorKey: _rootKey, path: '/blog', builder: (_, __) => const BlogScreen()),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/privacy',
        builder: (_, __) =>
            const WebPageScreen(title: 'Политика конфиденциальности', path: '/privacy'),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/offer',
        builder: (_, __) => const WebPageScreen(title: 'Публичная оферта', path: '/offer'),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Крыжовник')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Страница не найдена'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => context.go('/'), child: const Text('На главную')),
            ],
          ),
        ),
      ),
    ),
  );
});
