import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _api = MealApiService();
  Meal? _meal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    try {
      final meal = await _api.getMealDetail(widget.mealId);
      setState(() {
        _meal = meal;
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

  Future<void> _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open YouTube link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Recipe'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _meal == null
          ? const Center(child: Text('Meal not found'))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              _meal!.thumbnail,
              height: 250,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                _meal!.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Padding(
              padding:
              EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
              child: Text(
                'Ingredients',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _meal!.ingredients.entries
                    .map(
                      (e) => Text(
                    '• ${e.key} - ${e.value}',
                    style: const TextStyle(fontSize: 14),
                  ),
                )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding:
              EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
              child: Text(
                'Instructions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 12.0),
              child: Text(
                _meal!.instructions ?? '',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 12),
            if (_meal!.youtube != null &&
                _meal!.youtube!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: ElevatedButton.icon(
                  onPressed: () => _openYoutube(_meal!.youtube!),
                  icon: const Icon(Icons.video_library),
                  label: const Text('Watch on YouTube'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
