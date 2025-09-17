class CategoryModel {
  final List<String> categories;
  final String description;
  final String status;

  CategoryModel({
    required this.categories,
    required this.description,
    required this.status,
  });

  // Factory constructor to parse JSON response
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final dynamic categoriesRaw = json['categories'];
    final List<String> categoriesList = categoriesRaw is List
        ? categoriesRaw.map((e) => e.toString()).toList()
        : const <String>[];

    return CategoryModel(
      categories: categoriesList,
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
    );
  }
}
