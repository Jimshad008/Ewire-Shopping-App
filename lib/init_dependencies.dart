import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/theme_cubit.dart';
import 'feature/auth/data/dataSource/auth_remote_data_source.dart';
import 'feature/auth/data/reposiotry/auth_repository_implement.dart';
import 'feature/auth/domain/repository/auth_repository.dart';
import 'feature/auth/domain/usecase/google_login.dart';
import 'feature/auth/presentation/bloc/auth_bloc.dart';
import 'feature/home/data/dataSource/home_remote_data_source.dart';
import 'feature/home/data/repository/home_repository_implement.dart';
import 'feature/home/domain/repository/home_repository.dart';
import 'feature/home/domain/usecase/add_remove_update_item_to_cart.dart';
import 'feature/home/domain/usecase/fetch_dishes_and_category.dart';
import 'feature/home/domain/usecase/get_user_cart.dart';
import 'feature/home/presentation/bloc/home_bloc.dart';
import 'feature/products/data/dataSource/product_local_data_source.dart';
import 'feature/products/data/dataSource/product_remote_data_source.dart';
import 'feature/products/data/repository/product_repository_impl.dart';
import 'feature/products/domain/repository/product_repository.dart';
import 'feature/products/domain/usecases/cart_usecases.dart';
import 'feature/products/domain/usecases/get_products.dart';
import 'feature/products/presentation/bloc/cart_bloc.dart';
import 'feature/products/presentation/bloc/product_bloc.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  serviceLocator.registerLazySingleton(() => sharedPreferences);

  final httpClient = http.Client();
  serviceLocator.registerLazySingleton(() => httpClient);

  _initAuth();
  _initHome();
  _initProducts();

  final firebaseAuth = FirebaseAuth.instance;
  final firestore=FirebaseFirestore.instance;
  final googleSignIn = GoogleSignIn(
    serverClientId: '160067532567-jclivuulnsmuhte1mgtg9ma7ph1eofn2.apps.googleusercontent.com',
  );

  serviceLocator.registerLazySingleton(() => firebaseAuth);
  serviceLocator.registerLazySingleton(() => firestore);
  serviceLocator.registerLazySingleton(() => googleSignIn);
}
_initAuth(){
  serviceLocator.registerFactory<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(
      serviceLocator(),serviceLocator(),serviceLocator()
    ),
  );
  serviceLocator.registerFactory<AuthRepository>(
        () => AuthRepositoryImpl(
      serviceLocator(),
    ),
  );






  serviceLocator.registerFactory(
        () => GoogleLogin(
      serviceLocator(),
    ),

  );
  serviceLocator.registerLazySingleton(
        () => AuthBloc(googleLogin: serviceLocator(),
    ),
  );
}
_initHome(){
  serviceLocator.registerFactory<HomeRemoteDataSource>(
        () => HomeRemoteDataSourceImpl(
       serviceLocator()
    ),
  );
  serviceLocator.registerFactory<HomeRepository>(
        () => HomeRepositoryImpl(
      serviceLocator(),
    ),
  );
  serviceLocator.registerFactory(
        () => AddRemoveUpdateItemToCart(
      serviceLocator(),
    ),

  );
  serviceLocator.registerFactory(
        () => GetUserCart(
      serviceLocator(),
    ),

  );
  serviceLocator.registerFactory(
        () => FetchDishesAndCategory(
      serviceLocator(),
    ),

  );
  serviceLocator.registerLazySingleton(
        () => HomeBloc(fetchDishesAndCategory:serviceLocator(), getUserCart: serviceLocator() ,addRemoveUpdateItemToCart: serviceLocator()
    ),
  );
}

void _initProducts() {
  // Data Sources
  serviceLocator.registerFactory<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(serviceLocator()),
  );
  serviceLocator.registerFactory<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(serviceLocator()),
  );

  // Repository
  serviceLocator.registerFactory<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: serviceLocator(),
      localDataSource: serviceLocator(),
    ),
  );

  // Use Cases
  serviceLocator.registerFactory(() => GetProducts(serviceLocator()));
  serviceLocator.registerFactory(() => GetCart(serviceLocator()));
  serviceLocator.registerFactory(() => AddToCart(serviceLocator()));
  serviceLocator.registerFactory(() => RemoveFromCart(serviceLocator()));
  serviceLocator.registerFactory(() => UpdateCartQuantity(serviceLocator()));
  serviceLocator.registerFactory(() => ClearCart(serviceLocator()));

  // Theme, Product & Cart BLoCs
  serviceLocator.registerLazySingleton(() => ThemeCubit());
  serviceLocator.registerLazySingleton(() => ProductBloc(getProducts: serviceLocator()));
  serviceLocator.registerLazySingleton(
    () => CartBloc(
      getCart: serviceLocator(),
      addToCart: serviceLocator(),
      removeFromCart: serviceLocator(),
      updateCartQuantity: serviceLocator(),
      clearCart: serviceLocator(),
    ),
  );
}

