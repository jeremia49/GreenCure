import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/menu_card.dart';
import '../widgets/search_bar.dart' as custom;
import '../widgets/tutorial_card.dart';
import '../widgets/recipe_card.dart';
import '../widgets/gallery_item.dart';
import 'auth/login_screen.dart';
import 'profile_screen.dart';
import 'tutorial_screen.dart';
import 'recipe_screen.dart';
import 'consultation_screen.dart';
import 'gallery_screen.dart';
import 'tutorial_detail_screen.dart';
import 'recipe_detail_screen.dart';
import 'gallery_detail_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize app data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initializeData();
    });
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray50,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.backgroundGreen,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Green Cure',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ProfileScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.account_circle,
                          color: AppColors.darkGreen,
                          size: 28,
                        ),
                      ),
                      IconButton(
                        onPressed: _handleLogout,
                        icon: const Icon(
                          Icons.logout,
                          color: AppColors.darkGreen,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Search Bar
            const Padding(
              padding: EdgeInsets.all(16),
              child: custom.SearchBar(),
            ),
            // Content Area
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, appProvider, child) {
                  if (appProvider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryGreen,
                        ),
                      ),
                    );
                  }

                  // Show search results if there's a search query
                  if (appProvider.searchQuery.isNotEmpty) {
                    return _buildSearchResults(context, appProvider);
                  }

                  // Show menu cards when no search
                  return _buildMenuCards(context, appProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, AppProvider appProvider) {
    final tutorials = appProvider.getFilteredTutorials();
    final recipes = appProvider.getFilteredRecipes();
    final galleries = appProvider.getFilteredGalleryItems();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Results Header
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Hasil Pencarian untuk "${appProvider.searchQuery}"',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          
          // Tutorials Section
          if (tutorials.isNotEmpty) ...[
            _buildSectionHeader('Tutorial', tutorials.length),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 180,
                maxHeight: 250,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.25,
                child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: tutorials.length,
                itemBuilder: (context, index) {
                  final tutorial = tutorials[index];
                  return Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    constraints: const BoxConstraints(
                      minWidth: 250,
                      maxWidth: 300,
                    ),
                    margin: const EdgeInsets.only(right: 12),
                    child: TutorialCard(
                      tutorial: tutorial,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => TutorialDetailScreen(tutorial: tutorial),
                          ),
                        );
                      },
                    ),
                  );
                },
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Recipes Section
          if (recipes.isNotEmpty) ...[
            _buildSectionHeader('Resep', recipes.length),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 180,
                maxHeight: 250,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.25,
                child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    constraints: const BoxConstraints(
                      minWidth: 250,
                      maxWidth: 300,
                    ),
                    margin: const EdgeInsets.only(right: 12),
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
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Galleries Section
          if (galleries.isNotEmpty) ...[
            _buildSectionHeader('Galeri', galleries.length),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 180,
                maxHeight: 250,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.25,
                child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: galleries.length,
                itemBuilder: (context, index) {
                  final gallery = galleries[index];
                  return Container(
                    width: MediaQuery.of(context).size.width * 0.5,
                    constraints: const BoxConstraints(
                      minWidth: 180,
                      maxWidth: 220,
                    ),
                    margin: const EdgeInsets.only(right: 12),
                    child: GalleryItem(
                      item: gallery,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => GalleryDetailScreen(item: gallery),
                          ),
                        );
                      },
                    ),
                  );
                },
                ),
              ),
            ),
          ],

          // No Results
          if (tutorials.isEmpty && recipes.isEmpty && galleries.isEmpty) ...[
            const SizedBox(height: 40),
            const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: AppColors.gray400,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada hasil ditemukan',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.gray600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Coba kata kunci yang berbeda',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCards(BuildContext context, AppProvider appProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive grid based on screen width
          int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
          double childAspectRatio = constraints.maxWidth > 600 ? 0.9 : 0.8;
          
          return GridView.count(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
        children: [
          MenuCard(
            icon: Icons.menu_book,
            title: 'Tutorial',
            description: 'Lihat tutorial pembuatan obat herbal',
            onTap: () async {
              // Clear search before navigating
              appProvider.clearSearch();
              
              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryGreen,
                    ),
                  ),
                ),
              );
              
              try {
                // Refresh tutorials content immediately
                await appProvider.refreshTutorials();
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const TutorialScreen(),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memuat tutorial: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          MenuCard(
            icon: Icons.local_dining,
            title: 'Resep',
            description: 'Jelajahi resep herbal',
            onTap: () async {
              // Clear search before navigating
              appProvider.clearSearch();
              
              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryGreen,
                    ),
                  ),
                ),
              );
              
              try {
                // Refresh recipes content immediately
                await appProvider.refreshRecipes();
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const RecipeScreen(),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memuat resep: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          MenuCard(
            icon: Icons.chat,
            title: 'Konsultasi',
            description: 'Konsultasi kesehatan herbal',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ConsultationScreen(),
                ),
              );
            },
          ),
          MenuCard(
            icon: Icons.photo_library,
            title: 'Galeri',
            description: 'Informasi dan gambar tanaman herbal',
            onTap: () async {
              // Clear search before navigating
              appProvider.clearSearch();
              
              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryGreen,
                    ),
                  ),
                ),
              );
              
              try {
                // Refresh galleries content immediately
                await appProvider.refreshGalleries();
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const GalleryScreen(),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memuat galeri: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ],
          );
        },
      ),
    );
  }
}
