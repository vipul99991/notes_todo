import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../theme/app_theme.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/animated_search_bar.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/premium_search_bar.dart';
import '../widgets/premium_fab.dart';
import '../widgets/drag_drop_note_grid.dart';
import '../screens/note_editor_screen.dart';
import '../screens/templates_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/advanced_search_screen.dart';
import '../screens/statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  bool _isGridView = true;
  bool _showSearch = false;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();

    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeOut,
    ));

    _fabAnimationController.forward();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildAppBar(context),
          _buildQuickStats(context),
          _buildCategoriesSection(context),
          _buildNotesSection(context),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        return SliverAppBar(
          expandedHeight: 120,
          floating: true,
          pinned: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _showSearch
                  ? AnimatedSearchBar(
                      controller: _searchController,
                      onChanged: notesProvider.setSearchQuery,
                      onClosed: () => setState(() => _showSearch = false),
                    )
                  : Row(
                      children: [
                        Text(
                          'Notes',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _isScrolled
                                    ? Theme.of(context).colorScheme.onSurface
                                    : AppTheme.textPrimaryColor,
                              ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms)
                            .slideX(begin: -0.2, end: 0),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${notesProvider.totalNotesCount}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 600.ms)
                            .scale(
                                begin: const Offset(0.8, 0.8),
                                end: const Offset(1, 1)),
                      ],
                    ),
            ),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.05),
                    AppTheme.secondaryColor.withOpacity(0.02),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _showSearch
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () => setState(() => _showSearch = true),
                        )
                            .animate()
                            .fadeIn(delay: 400.ms, duration: 600.ms)
                            .scale(begin: const Offset(0.8, 0.8)),
                        IconButton(
                          icon: Icon(
                              _isGridView ? Icons.view_list : Icons.grid_view),
                          onPressed: () =>
                              setState(() => _isGridView = !_isGridView),
                        )
                            .animate()
                            .fadeIn(delay: 500.ms, duration: 600.ms)
                            .scale(begin: const Offset(0.8, 0.8)),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: _handleMenuSelection,
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'categories',
                              child: Row(
                                children: [
                                  Icon(Icons.category_outlined),
                                  SizedBox(width: 12),
                                  Text('Categories'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'templates',
                              child: Row(
                                children: [
                                  Icon(Icons.description_outlined),
                                  SizedBox(width: 12),
                                  Text('Templates'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'advanced_search',
                              child: Row(
                                children: [
                                  Icon(Icons.manage_search),
                                  SizedBox(width: 12),
                                  Text('Advanced Search'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'statistics',
                              child: Row(
                                children: [
                                  Icon(Icons.analytics_outlined),
                                  SizedBox(width: 12),
                                  Text('Statistics'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'settings',
                              child: Row(
                                children: [
                                  Icon(Icons.settings_outlined),
                                  SizedBox(width: 12),
                                  Text('Settings'),
                                ],
                              ),
                            ),
                          ],
                        )
                            .animate()
                            .fadeIn(delay: 600.ms, duration: 600.ms)
                            .scale(begin: const Offset(0.8, 0.8)),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        return SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Total',
                    notesProvider.totalNotesCount,
                    Icons.note_outlined,
                    AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Pinned',
                    notesProvider.pinnedNotesCount,
                    Icons.push_pin,
                    AppTheme.accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Favorites',
                    notesProvider.favoriteNotesCount,
                    Icons.favorite,
                    AppTheme.errorColor,
                  ),
                ),
              ],
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 800.ms)
                .slideY(begin: 0.3, end: 0),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        if (notesProvider.categories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Text(
                      'Categories',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 600.ms)
                        .slideX(begin: -0.2, end: 0),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _navigateToCategories(context),
                      child: const Text('See All'),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .scale(begin: const Offset(0.8, 0.8)),
                  ],
                ),
              ),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: notesProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = notesProvider.categories[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 600),
                      child: SlideAnimation(
                        horizontalOffset: 50,
                        child: FadeInAnimation(
                          child: CategoryChip(
                            category: category,
                            isSelected:
                                notesProvider.selectedCategoryId == category.id,
                            onTap: () {
                              if (notesProvider.selectedCategoryId ==
                                  category.id) {
                                notesProvider.setSelectedCategory('');
                              } else {
                                notesProvider.setSelectedCategory(category.id);
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        final notes = notesProvider.filteredNotes;

        if (notes.isEmpty) {
          return SliverFillRemaining(
            child: _buildEmptyState(context, notesProvider),
          );
        }

        return _isGridView
            ? _buildNotesGrid(context, notes)
            : _buildNotesList(context, notes);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, NotesProvider notesProvider) {
    final hasSearch = notesProvider.searchQuery.isNotEmpty;
    final hasFilters = notesProvider.selectedCategoryId.isNotEmpty ||
        notesProvider.selectedTags.isNotEmpty ||
        notesProvider.selectedType != null ||
        notesProvider.selectedPriority != null;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasSearch || hasFilters
                  ? Icons.search_off
                  : Icons.note_add_outlined,
              size: 60,
              color: AppTheme.primaryColor.withOpacity(0.6),
            ),
          )
              .animate()
              .scale(duration: 800.ms, curve: Curves.elasticOut)
              .then()
              .shimmer(duration: 2000.ms),
          const SizedBox(height: 32),
          Text(
            hasSearch || hasFilters ? 'No notes found' : 'No notes yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimaryColor,
                ),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 800.ms)
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 12),
          Text(
            hasSearch || hasFilters
                ? 'Try adjusting your search or filters'
                : 'Tap the + button to create your first note',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 800.ms)
              .slideY(begin: 0.3, end: 0),
          if (hasSearch || hasFilters) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => notesProvider.clearFilters(),
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear Filters'),
            )
                .animate()
                .fadeIn(delay: 700.ms, duration: 800.ms)
                .scale(begin: const Offset(0.8, 0.8)),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesGrid(BuildContext context, List<Note> notes) {
    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notes[index];
            return AnimationConfiguration.staggeredGrid(
              position: index,
              duration: const Duration(milliseconds: 600),
              columnCount: 2,
              child: ScaleAnimation(
                child: FadeInAnimation(
                  child: NoteCard(
                    note: note,
                    onTap: () => _openNoteEditor(context, note),
                    onPin: () =>
                        context.read<NotesProvider>().togglePin(note.id),
                    onFavorite: () =>
                        context.read<NotesProvider>().toggleFavorite(note.id),
                    onDelete: () => _showDeleteDialog(context, note),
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

  Widget _buildNotesList(BuildContext context, List<Note> notes) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notes[index];
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 600),
              child: SlideAnimation(
                verticalOffset: 50,
                child: FadeInAnimation(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: NoteCard(
                      note: note,
                      isListView: true,
                      onTap: () => _openNoteEditor(context, note),
                      onPin: () =>
                          context.read<NotesProvider>().togglePin(note.id),
                      onFavorite: () =>
                          context.read<NotesProvider>().toggleFavorite(note.id),
                      onDelete: () => _showDeleteDialog(context, note),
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

  Widget _buildFloatingActionButton(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabAnimation.value,
          child: FloatingActionButton.extended(
            onPressed: () => _showCreateNoteOptions(context),
            icon: const Icon(Icons.add),
            label: const Text('New Note'),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
        );
      },
    )
        .animate()
        .fadeIn(delay: 1000.ms, duration: 600.ms)
        .slideY(begin: 1, end: 0, curve: Curves.elasticOut);
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'categories':
        _navigateToCategories(context);
        break;
      case 'templates':
        _navigateToTemplates(context);
        break;
      case 'advanced_search':
        _navigateToAdvancedSearch(context);
        break;
      case 'statistics':
        _navigateToStatistics(context);
        break;
      case 'settings':
        _navigateToSettings(context);
        break;
    }
  }

  void _showCreateNoteOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Create New',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.note_outlined),
              title: const Text('Blank Note'),
              subtitle: const Text('Start with an empty note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteEditor(context, null);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('From Template'),
              subtitle: const Text('Choose from predefined templates'),
              onTap: () {
                Navigator.pop(context);
                _navigateToTemplates(context, selectMode: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: Text('Are you sure you want to delete "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<NotesProvider>().deleteNote(note.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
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
            ).animate(animation),
            child: child,
          );
        },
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
