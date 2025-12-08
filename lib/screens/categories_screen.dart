import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import 'meals_by_category_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final void Function(Meal meal) onToggleFavorite;
  final bool Function(Meal meal) isFavorite;
  final List<Meal> favoriteMeals;

  const CategoriesScreen({
    super.key,
    required this.onToggleFavorite,
    required this.isFavorite,
    required this.favoriteMeals,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _api = MealApiService();

  List<MealCategory> _categories = [];
  List<MealCategory> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await _api.getCategories();
      setState(() {
        _categories = list;
        _filtered = list;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _searchCategories(String query) {
    setState(() {
      _filtered = _categories
          .where(
            (c) =>
            c.name.toLowerCase().contains(query.toLowerCase().trim()),
      )
          .toList();
    });
  }

  Future<void> _openRandomMeal() async {
    try {
      final Meal randomMeal = await _api.getRandomMeal();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(mealId: randomMeal.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(
          favoriteMeals: widget.favoriteMeals,
          onToggleFavorite: widget.onToggleFavorite,
          isFavorite: widget.isFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Categories'),
        actions: [
          IconButton(
            onPressed: _openRandomMeal,
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe of the day',
          ),
          IconButton(
            onPressed: _openFavorites,
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorite meals',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _searchCategories,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final category = _filtered[index];
                return CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealsByCategoryScreen(
                          categoryName: category.name,
                          onToggleFavorite: widget.onToggleFavorite,
                          isFavorite: widget.isFavorite,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
