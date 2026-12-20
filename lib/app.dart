import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:grocery_app/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/cart_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/order_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_bloc.dart';
import 'package:grocery_app/navigation_menu.dart';
import 'package:grocery_app/utils/theme/theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final authBloc = serviceLocator<AuthBloc>();
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<ProductBloc>.value(value: serviceLocator<ProductBloc>()),
        BlocProvider<CartBloc>.value(value: serviceLocator<CartBloc>()),
        BlocProvider<OrderBloc>.value(value: serviceLocator<OrderBloc>()),
        BlocProvider<PaymentBloc>.value(value: serviceLocator<PaymentBloc>()),
      ],
      child: GetMaterialApp(
        title: 'Grocery App',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: EAppTheme.lightTheme,
        darkTheme: EAppTheme.darkTheme,
        // Get 4.6.6 looks for an Overlay with Get.overlayContext.
        // On Flutter 3.38 that fails, so add a root Overlay above the app.
        // This lets Get.snackbar work.
        builder: (context, child) => Overlay(
          initialEntries: [
            OverlayEntry(builder: (_) => child ?? const SizedBox.shrink()),
          ],
        ),
        home: authBloc.state.isLoggedIn
            ? const NavigationMenu()
            : const LoginScreen(),
      ),
    );
  }
}
