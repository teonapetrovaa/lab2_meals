import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'models/meal.dart';
import 'screens/categories_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();


  await NotificationService.instance.init();

  runApp(const MealsApp());
}

class MealsApp extends StatefulWidget {
  const MealsApp({super.key});

  @override
  State<MealsApp> createState() => _MealsAppState();
}

class _MealsAppState extends State<MealsApp> {
  final List<Meal> _favoriteMeals = [];


  void _toggleFavorite(Meal meal) {
    final exists = _favoriteMeals.any((m) => m.id == meal.id);

    setState(() {
      if (exists) {
        _favoriteMeals.removeWhere((m) => m.id == meal.id);
      } else {
        _favoriteMeals.add(meal);
      }
    });
  }


  bool _isFavorite(Meal meal) {
    return _favoriteMeals.any((m) => m.id == meal.id);
  }

  @override
  void initState() {
    super.initState();


    NotificationService.instance.scheduleDailyReminder();
    NotificationService.instance.showTestNotificationNow();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meals App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: CategoriesScreen(
        onToggleFavorite: _toggleFavorite,
        isFavorite: _isFavorite,
        favoriteMeals: _favoriteMeals,
      ),
    );
  }
}
