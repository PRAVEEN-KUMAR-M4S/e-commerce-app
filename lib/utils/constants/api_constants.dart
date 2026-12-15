/// Backend API URLs.
///
/// [baseUrl] uses the USB tunnel, so the phone reaches the PC without Wi-Fi.
/// Run `adb reverse tcp:8000 tcp:8000` once after you plug in the phone.
/// For Wi-Fi, use the PC IPv4 address, for example http://192.168.1.42:8000.
/// For the Android emulator, use http://10.0.2.2:8000.
class EApiConstants {
  EApiConstants._();

  static const String baseUrl = 'http://192.168.1.42:8000/api/v1';

  // Auth
  static const String signup = '$baseUrl/auth/signup';
  static const String login = '$baseUrl/auth/login';
  static const String refresh = '$baseUrl/auth/refresh';
  static const String logout = '$baseUrl/auth/logout';
  static const String me = '$baseUrl/auth/me';

  // Products
  static const String products = '$baseUrl/products';

  static String product(String id) => '$baseUrl/products/$id';

  // Cart
  static const String cart = '$baseUrl/cart';
  static const String cartItems = '$cart/items';

  static String cartItem(String productId) => '$cart/items/$productId';

  // Orders
  static const String orders = '$baseUrl/orders';

  // Payments
  static String orderPayment(String id) => '$orders/$id/payment';
  static String orderPaymentVerify(String id) => '$orders/$id/payment/verify';
}
