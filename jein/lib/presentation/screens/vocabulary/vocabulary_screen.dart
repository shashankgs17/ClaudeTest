/// Jein - German Vocabulary App
///
/// Vocabulary list screen displaying all words for a level.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/vocabulary.dart';
import '../../viewmodels/vocabulary_viewmodel.dart';

/// Vocabulary list screen widget.
///
/// Displays a searchable list of vocabulary words for a specific level.
///
/// TODO: Add sorting options
/// TODO: Add category filtering
/// TODO: Add word details bottom sheet
class VocabularyScreen extends StatefulWidget {
  final VocabularyLevel level;

  const VocabularyScreen({
    super.key,
    required this.level,
  });

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabularyViewModel>().loadVocabularyByLevel(widget.level);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.level.displayName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildSearchBar(),
          ),

          // Vocabulary list
          Expanded(
            child: Consumer<VocabularyViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.state == VocabularyState.loading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (viewModel.state == VocabularyState.error) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          viewModel.errorMessage ?? 'An error occurred',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => viewModel
                              .loadVocabularyByLevel(widget.level),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (viewModel.state == VocabularyState.empty ||
                    viewModel.filteredVocabulary.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          viewModel.searchQuery.isEmpty
                              ? 'No vocabulary available'
                              : 'No results found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: viewModel.filteredVocabulary.length,
                  itemBuilder: (context, index) {
                    return _VocabularyCard(
                      vocabulary: viewModel.filteredVocabulary[index],
                      onFavoriteToggle: () {
                        viewModel.toggleFavorite(
                          viewModel.filteredVocabulary[index].id,
                        );
                      },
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

  /// Builds the search bar.
  Widget _buildSearchBar() {
    return Consumer<VocabularyViewModel>(
      builder: (context, viewModel, child) {
        return TextField(
          controller: _searchController,
          onChanged: viewModel.setSearchQuery,
          decoration: InputDecoration(
            hintText: 'Search vocabulary...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      viewModel.setSearchQuery('');
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        );
      },
    );
  }
}

/// Vocabulary card widget displaying a single word.
class _VocabularyCard extends StatelessWidget {
  final Vocabulary vocabulary;
  final VoidCallback onFavoriteToggle;

  const _VocabularyCard({
    required this.vocabulary,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showWordDetails(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Status indicator
                Container(
                  width: 4,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Color(vocabulary.learningStatus.colorValue),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 16),

                // Word content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            vocabulary.germanWithArticle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (vocabulary.pronunciation != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '[${vocabulary.pronunciation}]',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vocabulary.english,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Favorite button
                IconButton(
                  icon: Icon(
                    vocabulary.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: vocabulary.isFavorite
                        ? AppColors.secondary
                        : Colors.grey[400],
                  ),
                  onPressed: onFavoriteToggle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Shows word details in a bottom sheet.
  void _showWordDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // German word
                  Text(
                    vocabulary.germanWithArticle,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Pronunciation
                  if (vocabulary.pronunciation != null)
                    Text(
                      '[${vocabulary.pronunciation}]',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 16),

                  // English translation
                  Text(
                    vocabulary.english,
                    style: const TextStyle(
                      fontSize: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Part of speech
                  _buildInfoRow(
                    'Part of Speech',
                    vocabulary.partOfSpeech.displayName,
                  ),

                  // Gender for nouns
                  if (vocabulary.gender != null)
                    _buildInfoRow(
                      'Gender',
                      vocabulary.gender!.displayName,
                    ),

                  // Plural
                  if (vocabulary.plural != null)
                    _buildInfoRow('Plural', vocabulary.plural!),

                  // Example sentence
                  if (vocabulary.exampleGerman != null) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Example',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vocabulary.exampleGerman!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (vocabulary.exampleEnglish != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              vocabulary.exampleEnglish!,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Learning status
                  const SizedBox(height: 24),
                  _buildInfoRow(
                    'Status',
                    vocabulary.learningStatus.displayName,
                  ),
                  _buildInfoRow(
                    'Reviews',
                    '${vocabulary.reviewCount}',
                  ),
                  _buildInfoRow(
                    'Accuracy',
                    '${vocabulary.accuracy.toStringAsFixed(0)}%',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds an info row for word details.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
