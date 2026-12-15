import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/app.dart';
import 'package:grocery_app/features/auth/controller/auth_controller.dart';
import 'package:grocery_app/features/payment/controllers/payment_controller.dart';
import 'package:grocery_app/features/shop/controller/cart_controller.dart';
import 'package:grocery_app/features/shop/controller/order_controller.dart';
import 'package:grocery_app/features/shop/controller/product_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthController());
  Get.put(ProductController(), permanent: true);
  Get.put(CartController(), permanent: true);
  Get.put(OrderController(), permanent: true);
  Get.put(PaymentController(), permanent: true);
  runApp(const MyApp());
}
