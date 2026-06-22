import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecases.dart';
import '../../data/model/product_model.dart';
import '../../domain/usecases/get_products.dart';

// Events
@immutable
sealed class ProductEvent {}

class ProductFetch extends ProductEvent {}

// States
@immutable
sealed class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductSuccess extends ProductState {
  final List<ProductModel> products;
  ProductSuccess(this.products);
}

class ProductFailure extends ProductState {
  final String message;
  ProductFailure(this.message);
}

// BLoC
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts _getProducts;

  ProductBloc({required GetProducts getProducts})
      : _getProducts = getProducts,
        super(ProductInitial()) {
    on<ProductFetch>((event, emit) async {
      emit(ProductLoading());
      final result = await _getProducts(NoParams());
      result.fold(
        (failure) => emit(ProductFailure(failure.message)),
        (products) => emit(ProductSuccess(products)),
      );
    });
  }
}
