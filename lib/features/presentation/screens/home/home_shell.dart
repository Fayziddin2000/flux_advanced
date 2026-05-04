import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/router.dart';
import '../../../../core/di/injection_container.dart';
import '../../bloc/cart/cart_bloc.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CartBloc>.value(
      value: sl<CartBloc>()..add(const CartLoadRequested()),
      child: AutoTabsScaffold(
        routes: const [ProductsListRoute(), CartRoute(), ProfileRoute()],
        bottomNavigationBuilder: (context, tabsRouter) {
          return BlocBuilder<CartBloc, CartState>(
            builder: (_, cartState) {
              return NavigationBar(
                selectedIndex: tabsRouter.activeIndex,
                onDestinationSelected: tabsRouter.setActiveIndex,
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon: Icon(Icons.storefront),
                    label: 'Shop',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      label: cartState.itemCount > 0
                          ? Text('${cartState.itemCount}')
                          : null,
                      isLabelVisible: cartState.itemCount > 0,
                      child: const Icon(Icons.shopping_bag_outlined),
                    ),
                    selectedIcon: const Icon(Icons.shopping_bag),
                    label: 'Cart',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
