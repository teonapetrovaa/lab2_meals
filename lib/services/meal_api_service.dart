import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<MealCategory>> getCategories() async {
    final res = await http.get(Uri.parse('$_baseUrl/categories.php'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load categories');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final List list = data['categories'];

    return list.map((e) => MealCategory.fromJson(e)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final res =
    await http.get(Uri.parse('$_baseUrl/filter.php?c=$category'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load meals');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final List list = data['meals'];

    return list.map((e) => Meal.fromShortJson(e)).toList();
  }

  Future<Meal> getMealDetail(String id) async {
    final res =
    await http.get(Uri.parse('$_baseUrl/lookup.php?i=$id'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load meal detail');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final List list = data['meals'];

    return Meal.fromDetailJson(list.first);
  }

  Future<Meal> getRandomMeal() async {
    final res = await http.get(Uri.parse('$_baseUrl/random.php'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load random meal');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final List list = data['meals'];

    return Meal.fromDetailJson(list.first);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final res =
    await http.get(Uri.parse('$_baseUrl/search.php?s=$query'));

    if (res.statusCode != 200) {
      throw Exception('Failed to search meals');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final List? list = data['meals'];

    if (list == null) return [];

    return list.map((e) => Meal.fromDetailJson(e)).toList();
  }
}
