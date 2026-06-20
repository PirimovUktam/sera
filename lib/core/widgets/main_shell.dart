import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../router/route_names.dart';

/// BottomNavigationBar bilan asosiy konteyner.
/// 5 ta tab: Home, Categories, Cart, Orders, Profile.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const List<_NavItem> _items = [
    _NavItem(RouteNames.home, Icons.home_outlined, Icons.home),
    _NavItem(RouteNames.categories, Icons.category_outlined, Icons.category),
    _NavItem(RouteNames.cart, Icons.shopping_bag_outlined, Icons.shopping_bag),
    _NavItem(
      RouteNames.orders,
      Icons.receipt_long_outlined,
      Icons.receipt_long,
    ),
    _NavItem(RouteNames.profile, Icons.person_outline, Icons.person),
  ];

  int _indexFor(String location) {
    for (var i = 0; i < _items.length; i++) {
      if (location.startsWith(_items[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFor(location);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => context.go(_items[i].path),
        items: [
          for (var i = 0; i < _items.length; i++)
            BottomNavigationBarItem(
              icon: _items[i].path == RouteNames.cart
                  ? _CartIcon(icon: _items[i].icon)
                  : Icon(_items[i].icon),
              activeIcon: _items[i].path == RouteNames.cart
                  ? _CartIcon(icon: _items[i].activeIcon)
                  : Icon(_items[i].activeIcon),
              label: _labelFor(l10n, _items[i].path),
            ),
        ],
      ),
    );
  }

  String _labelFor(AppLocalizations l10n, String path) {
    switch (path) {
      case RouteNames.home:
        return l10n.navHome;
      case RouteNames.categories:
        return l10n.navCategories;
      case RouteNames.cart:
        return l10n.navCart;
      case RouteNames.orders:
        return l10n.navOrders;
      case RouteNames.profile:
        return l10n.navProfile;
      default:
        return '';
    }
  }
}

class _NavItem {
  const _NavItem(this.path, this.icon, this.activeIcon);

  final String path;
  final IconData icon;
  final IconData activeIcon;
}

/// Savat ikonkasi — savatdagi elementlar soni bilan reaktiv badge.
/// Global `CartCubit` ga obuna bo'ladi: savatga qo'shilganda darhol yangilanadi.
class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (p, n) => _count(p) != _count(n),
      builder: (context, state) {
        final count = _count(state);
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Icon(icon),
        );
      },
    );
  }

  /// Savatdagi jami miqdor (turli elementlar quantity yig'indisi).
  int _count(CartState state) {
    if (state is CartLoaded) {
      return state.items.fold<int>(0, (sum, e) => sum + e.quantity);
    }
    return 0;
  }
}
