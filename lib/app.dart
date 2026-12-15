import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/auth/screens/login/screens/login_screen.dart';
import 'package:grocery_app/features/auth/controller/auth_controller.dart';
import 'package:grocery_app/navigation_menu.dart';
import 'package:grocery_app/utils/theme/theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        title: 'Flutter Demo',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: EAppTheme.lightTheme,
        darkTheme: EAppTheme.darkTheme,
        // Get 4.6.6 looks for an Overlay with Get.overlayContext.
        // On Flutter 3.38 that fails, so add a root Overlay above the app.
        // This lets Get.snackbar work.
        builder: (context, child) => Overlay(
          initialEntries: [OverlayEntry(builder: (_) => child ?? const SizedBox.shrink())],
        ),
        home: Get.find<AuthController>().isLoggedIn
            ? const NavigationMenu()
            : const LoginScreen());
  }
}
