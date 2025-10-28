import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  @override
  void initState() {
    super.initState();
    // Clear search when entering recipe screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().clearSearch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Resep',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            return RefreshIndicator(
              onRefresh: () async {
                await appProvider.refreshRecipes();
              },
              color: AppColors.primaryGreen,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildRecipeContent(context, appProvider),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecipeContent(BuildContext context, AppProvider appProvider) {
    final contentProvider = appProvider.contentProvider;
    
    if (contentProvider.recipesLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            AppColors.primaryGreen,
          ),
        ),
      );
    }

    if (contentProvider.recipesError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.gray400,
            ),
            const SizedBox(height: 16),
            Text(
              contentProvider.recipesError!,
              style: const TextStyle(
                color: AppColors.gray600,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                contentProvider.loadRecipes(refresh: true);
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final recipes = appProvider.getFilteredRecipes();
    
    if (recipes.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada resep yang ditemukan',
          style: TextStyle(
            color: AppColors.gray600,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: RecipeCard(
            recipe: recipe,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => RecipeDetailScreen(recipe: recipe),
                ),
              );
            },
          ),
        );
      },
    );
  }

}
