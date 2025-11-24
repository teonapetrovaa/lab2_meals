class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String? instructions;
  final String? youtube;
  final String? category;
  final Map<String, String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.instructions,
    this.youtube,
    this.category,
    required this.ingredients,
  });


  factory Meal.fromShortJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'],
      name: json['strMeal'],
      thumbnail: json['strMealThumb'],
      instructions: null,
      youtube: null,
      category: null,
      ingredients: {},
    );
  }


  factory Meal.fromDetailJson(Map<String, dynamic> json) {
    final Map<String, String> ingredients = {};

    for (int i = 1; i <= 20; i++) {
      final ing = json['strIngredient$i'];
      final mea = json['strMeasure$i'];

      if (ing != null &&
          ing.toString().trim().isNotEmpty &&
          mea != null &&
          mea.toString().trim().isNotEmpty) {
        ingredients[ing.toString()] = mea.toString();
      }
    }

    return Meal(
      id: json['idMeal'],
      name: json['strMeal'],
      thumbnail: json['strMealThumb'],
      instructions: json['strInstructions'],
      youtube: json['strYoutube'],
      category: json['strCategory'],
      ingredients: ingredients,
    );
  }
}
