import 'package:fpdart/fpdart.dart';

import '../../../../core/error/Failure.dart';
import '../../../../core/usecases/usecases.dart';
import '../repository/auth_repository.dart';

class GoogleLogin implements UseCase<String, NoParams> {
  final AuthRepository authRepository;
  const GoogleLogin(this.authRepository);

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
    return await authRepository.loginWithGoogle();
  }
}