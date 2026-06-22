import 'package:fpdart/fpdart.dart';
import '../../../../core/error/Failure.dart';
import '../../../../core/error/exception.dart';
import '../../domain/repository/product_repository.dart';
import '../dataSource/product_local_data_source.dart';
import '../dataSource/product_remote_data_source.dart';
import '../model/cart_item_model.dart';
import '../model/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<ProductModel>>> getProducts() async {
    try {
      final products = await remoteDataSource.fetchProducts();
      return right(products);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CartItemModel>>> getCart() async {
    try {
      final cart = await localDataSource.getCart();
      return right(cart);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CartItemModel>>> addToCart(ProductModel product) async {
    try {
      final cart = await localDataSource.getCart();
      final index = cart.indexWhere((item) => item.product.id == product.id);

      if (index != -1) {
        cart[index] = cart[index].copyWith(quantity: cart[index].quantity + 1);
      } else {
        cart.add(CartItemModel(product: product, quantity: 1));
      }

      await localDataSource.saveCart(cart);
      return right(cart);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CartItemModel>>> removeFromCart(int productId) async {
    try {
      final cart = await localDataSource.getCart();
      cart.removeWhere((item) => item.product.id == productId);
      await localDataSource.saveCart(cart);
      return right(cart);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CartItemModel>>> updateCartQuantity(int productId, int quantity) async {
    try {
      final cart = await localDataSource.getCart();
      final index = cart.indexWhere((item) => item.product.id == productId);

      if (index != -1) {
        if (quantity <= 0) {
          cart.removeAt(index);
        } else {
          cart[index] = cart[index].copyWith(quantity: quantity);
        }
        await localDataSource.saveCart(cart);
      }
      return right(cart);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await localDataSource.clearCart();
      return right(null);
    } on ServerException catch (e) {
      return left(Failure(message: e.message));
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }
}
