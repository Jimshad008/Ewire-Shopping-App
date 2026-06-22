import 'package:fpdart/fpdart.dart';
import '../../../../core/error/Failure.dart';
import '../../../../core/usecases/usecases.dart';
import '../../data/model/cart_item_model.dart';
import '../../data/model/product_model.dart';
import '../repository/product_repository.dart';

class GetCart implements UseCase<List<CartItemModel>, NoParams> {
  final ProductRepository repository;

  GetCart(this.repository);

  @override
  Future<Either<Failure, List<CartItemModel>>> call(NoParams params) async {
    return await repository.getCart();
  }
}

class AddToCart implements UseCase<List<CartItemModel>, ProductModel> {
  final ProductRepository repository;

  AddToCart(this.repository);

  @override
  Future<Either<Failure, List<CartItemModel>>> call(ProductModel product) async {
    return await repository.addToCart(product);
  }
}

class RemoveFromCart implements UseCase<List<CartItemModel>, int> {
  final ProductRepository repository;

  RemoveFromCart(this.repository);

  @override
  Future<Either<Failure, List<CartItemModel>>> call(int productId) async {
    return await repository.removeFromCart(productId);
  }
}

class UpdateCartQuantityParams {
  final int productId;
  final int quantity;

  UpdateCartQuantityParams({required this.productId, required this.quantity});
}

class UpdateCartQuantity implements UseCase<List<CartItemModel>, UpdateCartQuantityParams> {
  final ProductRepository repository;

  UpdateCartQuantity(this.repository);

  @override
  Future<Either<Failure, List<CartItemModel>>> call(UpdateCartQuantityParams params) async {
    return await repository.updateCartQuantity(params.productId, params.quantity);
  }
}

class ClearCart implements UseCase<void, NoParams> {
  final ProductRepository repository;

  ClearCart(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.clearCart();
  }
}
