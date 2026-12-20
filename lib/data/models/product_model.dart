class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    this.tags = const [],
    this.brand,
    this.sku = '',
    this.weight = 0,
    this.dimensions = const ProductDimensionsModel(),
    this.warrantyInformation = '',
    this.shippingInformation = '',
    this.availabilityStatus = '',
    this.reviews = const [],
    this.returnPolicy = '',
    this.minimumOrderQuantity = 0,
    this.meta = const ProductMetaModel(),
    this.thumbnail,
    this.images = const [],
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String? brand;
  final String sku;
  final double weight;
  final ProductDimensionsModel dimensions;
  final String warrantyInformation;
  final String shippingInformation;
  final String availabilityStatus;
  final List<ProductReviewModel> reviews;
  final String returnPolicy;
  final int minimumOrderQuantity;
  final ProductMetaModel meta;
  final String? thumbnail;
  final List<String> images;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      description: _asString(json['description']),
      category: _asString(json['category']),
      price: _asDouble(json['price']),
      discountPercentage: _asDouble(json['discountPercentage']),
      rating: _asDouble(json['rating']),
      stock: _asInt(json['stock']),
      tags: _asStringList(json['tags']),
      brand: _asNullableString(json['brand']),
      sku: _asString(json['sku']),
      weight: _asDouble(json['weight']),
      dimensions: ProductDimensionsModel.fromJson(json['dimensions']),
      warrantyInformation: _asString(json['warrantyInformation']),
      shippingInformation: _asString(json['shippingInformation']),
      availabilityStatus: _asString(json['availabilityStatus']),
      reviews: _asReviewList(json['reviews']),
      returnPolicy: _asString(json['returnPolicy']),
      minimumOrderQuantity: _asInt(json['minimumOrderQuantity']),
      meta: ProductMetaModel.fromJson(json['meta']),
      thumbnail: _asNullableString(json['thumbnail']),
      images: _asStringList(json['images']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'tags': tags,
      'brand': brand,
      'sku': sku,
      'weight': weight,
      'dimensions': dimensions.toJson(),
      'warrantyInformation': warrantyInformation,
      'shippingInformation': shippingInformation,
      'availabilityStatus': availabilityStatus,
      'reviews': reviews.map((review) => review.toJson()).toList(),
      'returnPolicy': returnPolicy,
      'minimumOrderQuantity': minimumOrderQuantity,
      'meta': meta.toJson(),
      'thumbnail': thumbnail,
      'images': images,
    };
  }

  ProductModel copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    double? discountPercentage,
    double? rating,
    int? stock,
    List<String>? tags,
    String? brand,
    String? sku,
    double? weight,
    ProductDimensionsModel? dimensions,
    String? warrantyInformation,
    String? shippingInformation,
    String? availabilityStatus,
    List<ProductReviewModel>? reviews,
    String? returnPolicy,
    int? minimumOrderQuantity,
    ProductMetaModel? meta,
    String? thumbnail,
    List<String>? images,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      tags: tags ?? this.tags,
      brand: brand ?? this.brand,
      sku: sku ?? this.sku,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
      warrantyInformation: warrantyInformation ?? this.warrantyInformation,
      shippingInformation: shippingInformation ?? this.shippingInformation,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      reviews: reviews ?? this.reviews,
      returnPolicy: returnPolicy ?? this.returnPolicy,
      minimumOrderQuantity: minimumOrderQuantity ?? this.minimumOrderQuantity,
      meta: meta ?? this.meta,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
    );
  }
}

class ProductDimensionsModel {
  const ProductDimensionsModel({
    this.width = 0,
    this.height = 0,
    this.depth = 0,
  });

  final double width;
  final double height;
  final double depth;

  factory ProductDimensionsModel.fromJson(dynamic json) {
    if (json is Map) {
      return ProductDimensionsModel(
        width: _asDouble(json['width']),
        height: _asDouble(json['height']),
        depth: _asDouble(json['depth']),
      );
    }
    return const ProductDimensionsModel();
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'depth': depth,
    };
  }
}

class ProductReviewModel {
  const ProductReviewModel({
    this.rating = 0,
    this.comment = '',
    this.date = '',
    this.reviewerName = '',
    this.reviewerEmail = '',
  });

  final int rating;
  final String comment;
  final String date;
  final String reviewerName;
  final String reviewerEmail;

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      rating: _asInt(json['rating']),
      comment: _asString(json['comment']),
      date: _asString(json['date']),
      reviewerName: _asString(json['reviewerName']),
      reviewerEmail: _asString(json['reviewerEmail']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'date': date,
      'reviewerName': reviewerName,
      'reviewerEmail': reviewerEmail,
    };
  }
}

class ProductMetaModel {
  const ProductMetaModel({
    this.createdAt,
    this.updatedAt,
    this.barcode,
    this.qrCode,
  });

  final String? createdAt;
  final String? updatedAt;
  final String? barcode;
  final String? qrCode;

  factory ProductMetaModel.fromJson(dynamic json) {
    if (json is Map) {
      return ProductMetaModel(
        createdAt: _asNullableString(json['createdAt']),
        updatedAt: _asNullableString(json['updatedAt']),
        barcode: _asNullableString(json['barcode']),
        qrCode: _asNullableString(json['qrCode']),
      );
    }
    return const ProductMetaModel();
  }

  Map<String, dynamic> toJson() {
    return {
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'barcode': barcode,
      'qrCode': qrCode,
    };
  }
}

List<ProductReviewModel> _asReviewList(dynamic value) {
  if (value is List) {
    return value
        .whereType<Map>()
        .map((item) => ProductReviewModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }
  return const [];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  }
  return 0;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

String _asString(dynamic value) => value?.toString() ?? '';

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

List<String> _asStringList(dynamic value) {
  if (value is List) {
    return value
        .where((item) => item != null)
        .map((item) => item.toString())
        .toList(growable: false);
  }
  return const [];
}
