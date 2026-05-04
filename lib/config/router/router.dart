import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../features/presentation/screens/auth/otp_verify_screen.dart';
import '../../features/presentation/screens/auth/phone_input_screen.dart';
import '../../features/presentation/screens/cart/cart_screen.dart';
import '../../features/presentation/screens/home/home_shell.dart';
import '../../features/presentation/screens/products/product_detail_screen.dart';
import '../../features/presentation/screens/products/products_list_screen.dart';
import '../../features/presentation/screens/products/search_screen.dart';
import '../../features/presentation/screens/profile/profile_screen.dart';
import '../../features/presentation/screens/splash_screen.dart';

part 'router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true, path: '/'),
    AutoRoute(page: PhoneInputRoute.page, path: '/auth/phone'),
    AutoRoute(page: OtpVerifyRoute.page, path: '/auth/otp'),
    AutoRoute(
      page: HomeRoute.page,
      path: '/home',
      children: [
        AutoRoute(page: ProductsListRoute.page, path: 'products'),
        AutoRoute(page: CartRoute.page, path: 'cart'),
        AutoRoute(page: ProfileRoute.page, path: 'profile'),
      ],
    ),
    AutoRoute(page: ProductDetailRoute.page, path: '/products/:id'),
    AutoRoute(page: SearchRoute.page, path: '/search'),
  ];
}
