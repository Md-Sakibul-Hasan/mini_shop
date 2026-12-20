class ProductCategoryModel {
  const ProductCategoryModel({
    required this.slug,
    required this.name,
    this.url,
  });

  final String slug;
  final String name;
  final String? url;

  factory ProductCategoryModel.fromJson(dynamic json) {
    if (json is String) {
      return ProductCategoryModel(
        slug: json,
        name: _titleize(json),
      );
    }

    if (json is Map) {
      final slug = _asString(json['slug']);
      final name = _asString(json['name']);
      final fallback = slug.isNotEmpty ? slug : name;
      return ProductCategoryModel(
        slug: fallback,
        name: name.isNotEmpty ? name : _titleize(fallback),
        url: _asNullableString(json['url']),
      );
    }

    return const ProductCategoryModel(slug: '', name: '');
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'name': name,
      'url': url,
    };
  }
}

String _asString(dynamic value) => value?.toString() ?? '';

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String _titleize(String value) {
  return value
      .split(RegExp(r'[-_\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}
