import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/tutorial_card.dart';
import 'tutorial_detail_screen.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  @override
  void initState() {
    super.initState();
    // Clear search when entering tutorial screen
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
          'Tutorial',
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
                await appProvider.refreshTutorials();
              },
              color: AppColors.primaryGreen,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildTutorialContent(context, appProvider),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTutorialContent(BuildContext context, AppProvider appProvider) {
    if (appProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            AppColors.primaryGreen,
          ),
        ),
      );
    }

    final tutorials = appProvider.getFilteredTutorials();
    
    if (tutorials.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada tutorial yang ditemukan',
          style: TextStyle(
            color: AppColors.gray600,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: tutorials.length,
      itemBuilder: (context, index) {
        final tutorial = tutorials[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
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
    );
  }

}
