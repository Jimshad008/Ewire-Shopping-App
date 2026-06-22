class ProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final RatingModel rating;

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  ProductModel copyWith({
    int? id,
    String? title,
    double? price,
    String? description,
    String? category,
    String? image,
    RatingModel? rating,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      description: description ?? this.description,
      category: category ?? this.category,
      image: image ?? this.image,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': rating.toMap(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      title: map['title'] ?? "",
      price: map['price'] is double
          ? map['price'] as double
          : double.parse(map['price']?.toString() ?? "0.0"),
      description: map['description'] ?? "",
      category: map['category'] ?? "",
      image: map['image'] ?? "",
      rating: map['rating'] != null
          ? RatingModel.fromMap(map['rating'] as Map<String, dynamic>)
          : RatingModel(rate: 0.0, count: 0),
    );
  }
}

class RatingModel {
  final double rate;
  final int count;

  RatingModel({
    required this.rate,
    required this.count,
  });

  RatingModel copyWith({
    double? rate,
    int? count,
  }) {
    return RatingModel(
      rate: rate ?? this.rate,
      count: count ?? this.count,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rate': rate,
      'count': count,
    };
  }

  factory RatingModel.fromMap(Map<String, dynamic> map) {
    return RatingModel(
      rate: map['rate'] is double
          ? map['rate'] as double
          : double.parse(map['rate']?.toString() ?? "0.0"),
      count: map['count'] is int ? map['count'] as int : int.parse(map['count']?.toString() ?? "0"),
    );
  }
}
