import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/network/dio_client.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:grocery_app/features/auth/data/repositories/auth_repository_imp.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';
import 'package:grocery_app/features/auth/domain/usecases/cached_user_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grocery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:grocery_app/features/payment/data/datasource/payment_remote_data_source.dart';
import 'package:grocery_app/features/payment/data/gateway/razorpay_payment_gateway.dart';
import 'package:grocery_app/features/payment/data/repositories/payment_repository_imp.dart';
import 'package:grocery_app/features/payment/domain/gateway/payment_gateway.dart';
import 'package:grocery_app/features/payment/domain/repository/payment_repository.dart';
import 'package:grocery_app/features/payment/domain/usecases/create_payment_usecase.dart';
import 'package:grocery_app/features/payment/domain/usecases/verify_payment_usecase.dart';
import 'package:grocery_app/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:grocery_app/features/shop/data/datasource/order_remote_data_source.dart';
import 'package:grocery_app/features/shop/data/datasource/shop_remote_data_source.dart';
import 'package:grocery_app/features/shop/data/repositories/order_repository_imp.dart';
import 'package:grocery_app/features/shop/data/repositories/shop_repository_imp.dart';
import 'package:grocery_app/features/shop/domain/repository/order_repository.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';
import 'package:grocery_app/features/shop/domain/usecases/add_to_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/clear_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_order_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_orders_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_products_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/place_order_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/remove_from_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/set_cart_quantity_usecase.dart';
import 'package:grocery_app/features/shop/presentation/bloc/cart_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/cart_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/order_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_bloc.dart';

/// The one box that holds every object the app shares.
final serviceLocator = GetIt.instance;

/// Builds the app objects. Call it in main() after GetStorage.init().
void initDependencies() {
  _initCore();
  _initAuth();
  _initShop();
  _initPayment();
  _initSessionCallbacks();
}

/// Connects the network token handling to the session BLoC.
void _initSessionCallbacks() {
  onTokensRefreshed = () async {
    serviceLocator<AuthBloc>().add(const AuthSessionRefreshed());
  };
  onSessionExpired = () async {
    serviceLocator<AuthBloc>().add(const AuthLogoutRequested());
    serviceLocator<CartBloc>().add(const CartResetRequested());
    if (Get.key.currentState != null) {
      Get.offAll(() => const LoginScreen());
    }
  };
}

/// Objects that every feature can use.
void _initCore() {
  serviceLocator
    ..registerLazySingleton<GetStorage>(() => GetStorage())
    ..registerLazySingleton<SessionStorage>(
      () => SessionStorage(storage: serviceLocator()),
    );
}

void _initAuth() {
  serviceLocator
    // Data source
    ..registerFactory<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(),
    )
    // Repository
    ..registerFactory<AuthRepository>(
      () => AuthRepositoryImp(
        remote: serviceLocator(),
        storage: serviceLocator(),
      ),
    )
    // Use cases
    ..registerFactory(() => LoginUsecase(serviceLocator()))
    ..registerFactory(() => SignupUsecase(serviceLocator()))
    ..registerFactory(() => LogoutUsecase(serviceLocator()))
    ..registerFactory(() => CachedUserUsecase(serviceLocator()))
    // The app session and the login/signup screens. One object for all.
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(
        cachedUser: serviceLocator(),
        login: serviceLocator(),
        signup: serviceLocator(),
        logout: serviceLocator(),
        storage: serviceLocator(),
      ),
    );
}

void _initShop() {
  serviceLocator
    // Data sources
    ..registerFactory<ShopRemoteDataSource>(
      () => ShopRemoteDataSourceImpl(),
    )
    ..registerFactory<OrderRemoteDataSource>(
      () => OrderRemoteDataSourceImpl(),
    )
    // Repositories
    ..registerFactory<ShopRepository>(
      () => ShopRepositoryImp(remote: serviceLocator()),
    )
    ..registerFactory<OrderRepository>(
      () => OrderRepositoryImp(remote: serviceLocator()),
    )
    // Use cases
    ..registerFactory(() => GetProductsUsecase(serviceLocator()))
    ..registerFactory(() => GetCartUsecase(serviceLocator()))
    ..registerFactory(() => AddToCartUsecase(serviceLocator()))
    ..registerFactory(() => SetCartQuantityUsecase(serviceLocator()))
    ..registerFactory(() => RemoveFromCartUsecase(serviceLocator()))
    ..registerFactory(() => ClearCartUsecase(serviceLocator()))
    ..registerFactory(() => PlaceOrderUsecase(serviceLocator()))
    ..registerFactory(() => GetOrdersUsecase(serviceLocator()))
    ..registerFactory(() => GetOrderUsecase(serviceLocator()))
    // Shop BLoCs. One object for all screens, like the old controllers.
    ..registerLazySingleton<ProductBloc>(
      () => ProductBloc(serviceLocator()),
    )
    ..registerLazySingleton<CartBloc>(
      () => CartBloc(
        getCart: serviceLocator(),
        addItem: serviceLocator(),
        setQuantity: serviceLocator(),
        removeItem: serviceLocator(),
        clearCart: serviceLocator(),
        storage: serviceLocator(),
      ),
    )
    ..registerLazySingleton<OrderBloc>(
      () => OrderBloc(
        placeOrder: serviceLocator(),
        getOrders: serviceLocator(),
        getOrder: serviceLocator(),
        storage: serviceLocator(),
      ),
    );
}

void _initPayment() {
  serviceLocator
    // Data source and payment gateway
    ..registerFactory<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSourceImpl(),
    )
    ..registerFactory<PaymentGateway>(
      () => RazorpayPaymentGateway(),
    )
    // Repository
    ..registerFactory<PaymentRepository>(
      () => PaymentRepositoryImp(remote: serviceLocator()),
    )
    // Use cases
    ..registerFactory(() => CreatePaymentUsecase(serviceLocator()))
    ..registerFactory(() => VerifyPaymentUsecase(serviceLocator()))
    // Payment BLoC. One object for all screens.
    ..registerLazySingleton<PaymentBloc>(
      () => PaymentBloc(
        createPayment: serviceLocator(),
        verifyPayment: serviceLocator(),
        gateway: serviceLocator(),
        storage: serviceLocator(),
      ),
    );
}
