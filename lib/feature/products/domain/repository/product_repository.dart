import 'package:fpdart/fpdart.dart';
import '../../../../core/error/Failure.dart';
import '../../data/model/cart_item_model.dart';
import '../../data/model/product_model.dart';

abstract interface class ProductRepository {
  Future<Either<Failure, List<ProductModel>>> getProducts();
  Future<Either<Failure, List<CartItemModel>>> getCart();
  Future<Either<Failure, List<CartItemModel>>> addToCart(ProductModel product);
  Future<Either<Failure, List<CartItemModel>>> removeFromCart(int productId);
  Future<Either<Failure, List<CartItemModel>>> updateCartQuantity(int productId, int quantity);
  Future<Either<Failure, void>> clearCart();
}
