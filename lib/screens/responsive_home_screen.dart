import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../theme/app_theme.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/premium_search_bar.dart';
import '../widgets/premium_fab.dart';
import '../widgets/premium_note_card.dart';
import '../screens/note_editor_screen.dart';
import '../screens/templates_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/advanced_search_screen.dart';
import '../screens/statistics_screen.dart';

class ResponsiveHomeScreen extends StatefulWidget {
  const ResponsiveHomeScreen({super.key});

  @override
  State<ResponsiveHomeScreen> createState() => _ResponsiveHomeScreenState();
}

class _ResponsiveHomeScreenState extends State<ResponsiveHomeScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late AnimationController _fabAnimationController;
  late AnimationController _headerAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<double> _headerAnimation;

  bool _isGridView = true;
  bool _isScrolled = false;
  String _selectedCategory = '';
  List<String> _selectedNoteIds = [];

  @override
  void initState() {
    super.initState();

    _fabAnimationController = AnimationController(
      duration: AppTheme.mediumAnimation,
      vsync: this,
    );

    _headerAnimationController = AnimationController(
      duration: AppTheme.slowAnimation,
      vsync: this,
    );

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: AppTheme.bounceCurve,
    ));

    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerAnimationController,
      curve: AppTheme.smoothCurve,
    ));

    _fabAnimationController.forward();
    _headerAnimationController.forward();

    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 100 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _fabAnimationController.dispose();
    _headerAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsivePadding = AppTheme.getResponsivePadding(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: theme.brightness == Brightness.light
              ? AppTheme.backgroundGradient
              : AppTheme.darkBackgroundGradient,
        ),
        child: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildGlassmorphicAppBar(context, responsivePadding),
              _buildQuickActions(context, responsivePadding),
              _buildCategoriesSection(context, responsivePadding),
              _buildNotesSection(context, responsivePadding),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildPremiumFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildGlassmorphicAppBar(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return SliverAppBar(
      expandedHeight: 140,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: AnimatedBuilder(
        animation: _headerAnimation,
        builder: (context, child) {
          return FlexibleSpaceBar(
            background: Container(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes & Todo',
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            )
                                .animate()
                                .slideX(begin: -0.3, duration: 600.ms)
                                .fadeIn(),
                            const SizedBox(height: 4),
                            Consumer<NotesProvider>(
                              builder: (context, provider, _) {
                                return Text(
                                  '${provider.allNotes.length} notes',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.7),
                                  ),
                                )
                                    .animate()
                                    .slideX(
                                        begin: -0.3,
                                        delay: 100.ms,
                                        duration: 600.ms)
                                    .fadeIn();
                              },
                            ),
                          ],
                        ),
                      ),

                      // Action buttons
                      GlassmorphicContainer(
                        padding: const EdgeInsets.all(4),
                        borderRadius: 16,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                _isGridView ? Icons.view_list : Icons.grid_view,
                                color: theme.primaryColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isGridView = !_isGridView;
                                });
                              },
                              tooltip: _isGridView ? 'List View' : 'Grid View',
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.tune,
                                color: theme.primaryColor,
                              ),
                              onPressed: () =>
                                  _navigateToAdvancedSearch(context),
                              tooltip: 'Advanced Search',
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.settings,
                                color: theme.primaryColor,
                              ),
                              onPressed: () => _navigateToSettings(context),
                              tooltip: 'Settings',
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .slideX(begin: 0.3, delay: 200.ms, duration: 600.ms)
                          .fadeIn(),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Search bar
                  PremiumSearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<NotesProvider>().setSearchQuery(value);
                    },
                    onClear: () {
                      context.read<NotesProvider>().setSearchQuery('');
                    },
                    showMicButton: true,
                    suggestions: _getSearchSuggestions(),
                  )
                      .animate()
                      .slideY(begin: 0.3, delay: 300.ms, duration: 600.ms)
                      .fadeIn(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(padding),
        child: GlassmorphicContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickActionCard(
                      context,
                      icon: Icons.add_circle_outline,
                      title: 'New Note',
                      subtitle: 'Create a note',
                      color: theme.primaryColor,
                      onTap: () => _openNoteEditor(context, null),
                    ),
                    const SizedBox(width: 12),
                    _buildQuickActionCard(
                      context,
                      icon: Icons.description_outlined,
                      title: 'Templates',
                      subtitle: 'Use template',
                      color: AppTheme.successColor,
                      onTap: () =>
                          _navigateToTemplates(context, selectMode: true),
                    ),
                    const SizedBox(width: 12),
                    _buildQuickActionCard(
                      context,
                      icon: Icons.category_outlined,
                      title: 'Categories',
                      subtitle: 'Organize notes',
                      color: AppTheme.warningColor,
                      onTap: () => _navigateToCategories(context),
                    ),
                    const SizedBox(width: 12),
                    _buildQuickActionCard(
                      context,
                      icon: Icons.analytics_outlined,
                      title: 'Statistics',
                      subtitle: 'View insights',
                      color: AppTheme.accentColor,
                      onTap: () => _navigateToStatistics(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate().slideY(begin: 0.2, delay: 400.ms, duration: 600.ms).fadeIn(),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        if (provider.categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return SliverToBoxAdapter(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Categories',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: provider.categories.length + 1,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildCategoryChip(
                          context,
                          'All',
                          Icons.all_inclusive,
                          theme.primaryColor,
                          _selectedCategory.isEmpty,
                          () => setState(() => _selectedCategory = ''),
                        );
                      }

                      final category = provider.categories[index - 1];
                      return _buildCategoryChip(
                        context,
                        category.name,
                        Icons.circle,
                        category.color,
                        _selectedCategory == category.id,
                        () => setState(() => _selectedCategory = category.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          )
              .animate()
              .slideY(begin: 0.2, delay: 500.ms, duration: 600.ms)
              .fadeIn(),
        );
      },
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.fastAnimation,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? color : theme.colorScheme.outline.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? color
                  : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? color
                    : theme.colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context, double padding) {
    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        var notes = provider.filteredNotes;

        if (_selectedCategory.isNotEmpty) {
          notes = notes
              .where((note) => note.categoryId == _selectedCategory)
              .toList();
        }

        if (notes.isEmpty) {
          return _buildEmptyState(context, padding);
        }

        return _buildNotesGrid(context, notes, padding);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Container(
        padding: EdgeInsets.all(padding),
        child: Center(
          child: GlassmorphicContainer(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        theme.primaryColor.withOpacity(0.2),
                        theme.primaryColor.withOpacity(0.05),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.note_add_outlined,
                    size: 60,
                    color: theme.primaryColor.withOpacity(0.7),
                  ),
                ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),
                const SizedBox(height: 24),
                Text(
                  'No notes yet',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
                const SizedBox(height: 12),
                Text(
                  'Tap the + button to create your first note',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ).animate().fadeIn(delay: 500.ms, duration: 600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesGrid(
      BuildContext context, List<Note> notes, double padding) {
    final crossAxisCount = AppTheme.getGridCrossAxisCount(context);

    if (_isGridView) {
      return SliverPadding(
        padding: EdgeInsets.all(padding),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppTheme.spacingM,
            mainAxisSpacing: AppTheme.spacingM,
            childAspectRatio: 0.8,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final note = notes[index];
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 375),
                columnCount: crossAxisCount,
                child: ScaleAnimation(
                  child: FadeInAnimation(
                    child: PremiumNoteCard(
                      note: note,
                      onTap: () => _openNoteEditor(context, note),
                      onLongPress: () => _toggleNoteSelection(note.id),
                      isSelected: _selectedNoteIds.contains(note.id),
                      isGridView: true,
                    ),
                  ),
                ),
              );
            },
            childCount: notes.length,
          ),
        ),
      );
    } else {
      return SliverPadding(
        padding: EdgeInsets.all(padding),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final note = notes[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                      child: PremiumNoteCard(
                        note: note,
                        onTap: () => _openNoteEditor(context, note),
                        onLongPress: () => _toggleNoteSelection(note.id),
                        isSelected: _selectedNoteIds.contains(note.id),
                        isGridView: false,
                      ),
                    ),
                  ),
                ),
              );
            },
            childCount: notes.length,
          ),
        ),
      );
    }
  }

  Widget _buildPremiumFAB(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabAnimation.value,
          child: PremiumFloatingActionButton(
            items: [
              FloatingActionButtonItem(
                icon: Icons.note_add,
                tooltip: 'New Note',
                onPressed: () => _openNoteEditor(context, null),
                backgroundColor: Theme.of(context).primaryColor,
              ),
              FloatingActionButtonItem(
                icon: Icons.description,
                tooltip: 'From Template',
                onPressed: () =>
                    _navigateToTemplates(context, selectMode: true),
                backgroundColor: AppTheme.successColor,
              ),
              FloatingActionButtonItem(
                icon: Icons.camera_alt,
                tooltip: 'Scan Document',
                onPressed: () {
                  // TODO: Implement document scanning
                },
                backgroundColor: AppTheme.warningColor,
              ),
            ],
          ),
        );
      },
    );
  }

  List<String> _getSearchSuggestions() {
    final provider = context.read<NotesProvider>();
    final suggestions = <String>[];

    for (final note in provider.allNotes) {
      if (note.title.isNotEmpty) {
        suggestions.add(note.title);
      }
      suggestions.addAll(note.tags);
    }

    return suggestions.toSet().toList();
  }

  void _toggleNoteSelection(String noteId) {
    setState(() {
      if (_selectedNoteIds.contains(noteId)) {
        _selectedNoteIds.remove(noteId);
      } else {
        _selectedNoteIds.add(noteId);
      }
    });
  }

  void _openNoteEditor(BuildContext context, Note? note) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NoteEditorScreen(note: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: AppTheme.smoothCurve,
            )),
            child: child,
          );
        },
        transitionDuration: AppTheme.mediumAnimation,
      ),
    );
  }

  void _navigateToCategories(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
    );
  }

  void _navigateToTemplates(BuildContext context, {bool selectMode = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TemplatesScreen(selectMode: selectMode),
      ),
    );
  }

  void _navigateToAdvancedSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdvancedSearchScreen()),
    );
  }

  void _navigateToStatistics(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StatisticsScreen()),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }
}
