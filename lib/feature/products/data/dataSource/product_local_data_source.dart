import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exception.dart';
import '../model/cart_item_model.dart';

abstract interface class ProductLocalDataSource {
  Future<List<CartItemModel>> getCart();
  Future<void> saveCart(List<CartItemModel> cart);
  Future<void> clearCart();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _cartKey = 'cached_cart_items';

  ProductLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<List<CartItemModel>> getCart() async {
    try {
      final jsonString = sharedPreferences.getString(_cartKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        return jsonList.map((item) => CartItemModel.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw ServerException(message: "Failed to read cart from local storage: ${e.toString()}");
    }
  }

  @override
  Future<void> saveCart(List<CartItemModel> cart) async {
    try {
      final jsonList = cart.map((item) => item.toMap()).toList();
      final jsonString = jsonEncode(jsonList);
      await sharedPreferences.setString(_cartKey, jsonString);
    } catch (e) {
      throw ServerException(message: "Failed to write cart to local storage: ${e.toString()}");
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await sharedPreferences.remove(_cartKey);
    } catch (e) {
      throw ServerException(message: "Failed to clear cart: ${e.toString()}");
    }
  }
}
