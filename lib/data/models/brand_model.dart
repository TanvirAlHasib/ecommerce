/// Brand data model.
class BrandModel {
  final String id;
  final String title;
  final String slug;
  final String? description;
  final String? icon;

  const BrandModel({
    required this.id,
    required this.title,
    required this.slug,
    this.description,
    this.icon,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'slug': slug,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
    };
  }
}
