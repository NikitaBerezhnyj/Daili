class Category {
  const Category({this.id, required this.name, required this.color});

  final int? id;
  final String name;

  /// ARGB seed of the category's color scheme.
  final int color;
}
