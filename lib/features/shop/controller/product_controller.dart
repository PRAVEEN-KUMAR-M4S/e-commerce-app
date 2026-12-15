import 'package:get/get.dart';

import '../models/product_model.dart';
import '../services/shop_service.dart';

/// Holds the product list. Search, category and sort run on the device,
/// so the list stays fast and the server is called once.
class ProductController extends GetxController {
  ProductController({ShopService? service}) : _service = service ?? ShopService();

  final ShopService _service;

  final RxList<EAppProduct> products = <EAppProduct>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString query = ''.obs;
  final RxnString category = RxnString();
  final RxString sort = 'newest'.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  List<String> get categories {
    final seen = <String>{};
    for (final product in products) {
      if (product.category.isNotEmpty) seen.add(product.category);
    }
    final list = seen.toList()..sort();
    return list;
  }

  /// Products after the search text, the category and the sort choice.
  List<EAppProduct> get filtered {
    final text = query.value.trim().toLowerCase();
    final only = category.value;

    final list = products.where((product) {
      final matchesText = text.isEmpty ||
          product.name.toLowerCase().contains(text) ||
          product.category.toLowerCase().contains(text);
      final matchesCategory = only == null || product.category == only;
      return matchesText && matchesCategory;
    }).toList();

    switch (sort.value) {
      case 'price_asc':
        list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
      case 'price_desc':
        list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
      case 'name':
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      default:
        break;
    }
    return list;
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final page = await _service.products(pageSize: 100);
      products.assignAll(page.items);
    } on ShopException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Could not load products. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void setQuery(String text) => query.value = text;

  void setCategory(String? value) => category.value = value;

  void setSort(String value) => sort.value = value;
}
