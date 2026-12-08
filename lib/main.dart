import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'src/data/the_meal_db_repository.dart';
import 'src/viewmodels/meal_planner_view_model.dart';
import 'src/views/meal_planner_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider<MealPlannerViewModel>(
      create: (_) => MealPlannerViewModel(
        mealRepository: TheMealDbRepository(),
      ),
      child: const RecipePlannerApp(),
    ),
  );
}

class RecipePlannerApp extends StatelessWidget {
  const RecipePlannerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF376B59),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F5EF),
          cardTheme: const CardThemeData(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: Colors.white,
          ),
        ),
        home: const MealPlannerScreen(),
      );
}
