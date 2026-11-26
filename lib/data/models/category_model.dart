/// Category data model for product categorization.
class CategoryModel {
  final String id;
  final String title;
  final String slug;
  final String? description;
  final String? icon;
  final String? parent;

  const CategoryModel({
    required this.id,
    required this.title,
    required this.slug,
    this.description,
    this.icon,
    this.parent,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Category',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
      parent: json['parent'] is Map ? json['parent']['_id'] : json['parent']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'slug': slug,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
      if (parent != null) 'parent': parent,
    };
  }
}
