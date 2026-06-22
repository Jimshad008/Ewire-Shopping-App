import 'package:fpdart/fpdart.dart';
import '../../../../core/error/Failure.dart';
import '../../../../core/usecases/usecases.dart';
import '../../data/model/category_data_model.dart';
import '../repository/home_repository.dart';

class FetchDishesAndCategory implements UseCase<List<CategoryModel>,String> {
  final HomeRepository homeRepository;
  const FetchDishesAndCategory(this.homeRepository);

  @override
  Future<Either<Failure, List<CategoryModel>>> call( String a) async{
    return await homeRepository.fetchDishesAndCategory();

  }

}