import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecases.dart';
import '../../data/model/cart_item_model.dart';
import '../../data/model/product_model.dart';
import '../../domain/usecases/cart_usecases.dart';

// Events
@immutable
sealed class CartEvent {}

class CartLoad extends CartEvent {}

class CartAddItem extends CartEvent {
  final ProductModel product;
  CartAddItem(this.product);
}

class CartRemoveItem extends CartEvent {
  final int productId;
  CartRemoveItem(this.productId);
}

class CartUpdateQuantity extends CartEvent {
  final int productId;
  final int quantity;
  CartUpdateQuantity({required this.productId, required this.quantity});
}

class CartClear extends CartEvent {}

// States
@immutable
sealed class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItemModel> items;

  CartLoaded(this.items);

  double get totalAmount => items.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}

class CartFailure extends CartState {
  final String message;
  CartFailure(this.message);
}

// BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCart _getCart;
  final AddToCart _addToCart;
  final RemoveFromCart _removeFromCart;
  final UpdateCartQuantity _updateCartQuantity;
  final ClearCart _clearCart;

  CartBloc({
    required GetCart getCart,
    required AddToCart addToCart,
    required RemoveFromCart removeFromCart,
    required UpdateCartQuantity updateCartQuantity,
    required ClearCart clearCart,
  })  : _getCart = getCart,
        _addToCart = addToCart,
        _removeFromCart = removeFromCart,
        _updateCartQuantity = updateCartQuantity,
        _clearCart = clearCart,
        super(CartInitial()) {
    on<CartLoad>((event, emit) async {
      emit(CartLoading());
      final result = await _getCart(NoParams());
      result.fold(
        (failure) => emit(CartFailure(failure.message)),
        (items) => emit(CartLoaded(items)),
      );
    });

    on<CartAddItem>((event, emit) async {
      final result = await _addToCart(event.product);
      result.fold(
        (failure) => emit(CartFailure(failure.message)),
        (items) => emit(CartLoaded(items)),
      );
    });

    on<CartRemoveItem>((event, emit) async {
      final result = await _removeFromCart(event.productId);
      result.fold(
        (failure) => emit(CartFailure(failure.message)),
        (items) => emit(CartLoaded(items)),
      );
    });

    on<CartUpdateQuantity>((event, emit) async {
      final result = await _updateCartQuantity(UpdateCartQuantityParams(
        productId: event.productId,
        quantity: event.quantity,
      ));
      result.fold(
        (failure) => emit(CartFailure(failure.message)),
        (items) => emit(CartLoaded(items)),
      );
    });

    on<CartClear>((event, emit) async {
      final result = await _clearCart(NoParams());
      result.fold(
        (failure) => emit(CartFailure(failure.message)),
        (_) => emit(CartLoaded(const [])),
      );
    });
  }
}
