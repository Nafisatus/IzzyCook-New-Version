/// A single ingredient with its measure.
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});
}

/// Data model for a recipe from TheMealDB.
class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<String> tags;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.tags,
    required this.ingredients,
  });

  /// Converts a JSON map from the API into a [Meal] object.
  factory Meal.fromJson(Map<String, dynamic> json) {
    // The API stores ingredients as strIngredient1..20 and strMeasure1..20.
    // Combine them into one list and skip the empty ones.
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    // strArea can be null, so fall back to strCountry.
    final area = (json['strArea'] as String?) ??
        (json['strCountry'] as String?) ??
        'Other';

    final rawTags = (json['strTags'] as String?) ?? '';
    final tags = rawTags
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      category: (json['strCategory'] as String?) ?? '-',
      area: area,
      instructions: ((json['strInstructions'] as String?) ?? '')
          .replaceAll('\r\n', '\n')
          .trim(),
      thumbnail: (json['strMealThumb'] as String?) ?? '',
      tags: tags,
      ingredients: ingredients,
    );
  }

  /// Converts this meal into a map so it can be stored locally.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'area': area,
        'instructions': instructions,
        'thumbnail': thumbnail,
        'tags': tags,
        'ingredients': ingredients
            .map((i) => {'name': i.name, 'measure': i.measure})
            .toList(),
      };

  /// Rebuilds a [Meal] from the map created by [toJson].
  factory Meal.fromStoredJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      area: json['area'] as String,
      instructions: json['instructions'] as String,
      thumbnail: json['thumbnail'] as String,
      tags: List<String>.from(json['tags'] as List),
      ingredients: (json['ingredients'] as List).map((e) {
        final map = e as Map<String, dynamic>;
        return Ingredient(
          name: map['name'] as String,
          measure: map['measure'] as String,
        );
      }).toList(),
    );
  }
}