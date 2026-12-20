import 'package:equatable/equatable.dart';

/// What happens to the product list.
sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => const [];
}

/// Load or reload the product list from the server.
final class ProductLoadRequested extends ProductEvent {
  const ProductLoadRequested();
}

/// The search text changed.
final class ProductQueryChanged extends ProductEvent {
  const ProductQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// The user picked a category. Null means "All".
final class ProductCategoryChanged extends ProductEvent {
  const ProductCategoryChanged(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

/// The user picked a sort order.
final class ProductSortChanged extends ProductEvent {
  const ProductSortChanged(this.sort);

  final String sort;

  @override
  List<Object?> get props => [sort];
}
