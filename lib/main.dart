import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/app.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  initDependencies();
  // Load the tokens before any screen or request reads them.
  await serviceLocator<SessionStorage>().init();
  serviceLocator<ProductBloc>().add(const ProductLoadRequested());
  runApp(const MyApp());
}
