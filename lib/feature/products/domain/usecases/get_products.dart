import 'package:fpdart/fpdart.dart';
import '../../../../core/error/Failure.dart';
import '../../../../core/usecases/usecases.dart';
import '../../data/model/product_model.dart';
import '../repository/product_repository.dart';

class GetProducts implements UseCase<List<ProductModel>, NoParams> {
  final ProductRepository repository;

  GetProducts(this.repository);

  @override
  Future<Either<Failure, List<ProductModel>>> call(NoParams params) async {
    return await repository.getProducts();
  }
}
