import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/category_card.dart';
import '../widgets/error_view.dart';
import 'about_screen.dart';
import 'area_list_screen.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

/// Home tab: all meal categories in a grid.
class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error; // null means "no error"

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// Loads the categories from the API.
  /// [showLoading] is false for pull-to-refresh, because the
  /// RefreshIndicator already shows its own spinner.
  Future<void> _loadCategories({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return; // the screen was closed while waiting
      setState(() {
        _categories = categories;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _isLoading = false;
      });
    }
  }

  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealListScreen(
          title: category.name,
          category: category.name,
        ),
      ),
    );
  }

  /// Bonus: open a random recipe. A null mealId means "random".
  void _openRandomMeal() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MealDetailScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(appName),
        actions: [
          IconButton(
            tooltip: 'Browse by country',
            icon: const Icon(Icons.public),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AreaListScreen()),
            ),
          ),
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.onDarkModeChanged(!widget.isDarkMode),
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutScreen()),
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRandomMeal,
        icon: const Icon(Icons.shuffle),
        label: const Text('Random meal'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadCategories);
    }

    return RefreshIndicator(
      onRefresh: () => _loadCategories(showLoading: false),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 items per row
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.1,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return CategoryCard(
            category: category,
            onTap: () => _openCategory(category),
          );
        },
      ),
    );
  }
}
