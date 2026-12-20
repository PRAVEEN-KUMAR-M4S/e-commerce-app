import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_products_usecase.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/product_state.dart';

/// Holds the product list. Search, category and sort run on the device,
/// so the list stays fast and the server is called once.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._getProducts) : super(const ProductState()) {
    on<ProductLoadRequested>(_onLoadRequested);
    on<ProductQueryChanged>(_onQueryChanged);
    on<ProductCategoryChanged>(_onCategoryChanged);
    on<ProductSortChanged>(_onSortChanged);
  }

  final GetProductsUsecase _getProducts;

  Future<void> _onLoadRequested(
    ProductLoadRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await _getProducts(const GetProductsParams(pageSize: 100));

    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (page) => emit(
        state.copyWith(
          isLoading: false,
          products: page.items,
          clearError: true,
        ),
      ),
    );
  }

  void _onQueryChanged(
    ProductQueryChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(query: event.query));
  }

  void _onCategoryChanged(
    ProductCategoryChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        category: event.category,
        clearCategory: event.category == null,
      ),
    );
  }

  void _onSortChanged(
    ProductSortChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(sort: event.sort));
  }
}
