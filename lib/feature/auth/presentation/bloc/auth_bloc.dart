import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecases.dart';
import '../../domain/usecase/google_login.dart';



part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {

  final GoogleLogin _googleLogin;
  AuthBloc({
  required GoogleLogin googleLogin
}) :_googleLogin=googleLogin, super(AuthInitial()) {

    on<AuthGoogleLogin>((event,emit)async{
      emit(AuthLoading());
      final res=await _googleLogin(NoParams());
      res.fold(
            (l) => emit(AuthFailure( l.message)),
            (uid) => emit(AuthSuccess2( uid)),
      );
    });
  }
}
