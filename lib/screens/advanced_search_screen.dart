import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/note.dart' as models;
import '../providers/notes_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/note_card.dart';

class AdvancedSearchScreen extends StatefulWidget {
  const AdvancedSearchScreen({super.key});

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerAnimation;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();

  bool _showFilters = false;
  String _searchQuery = '';
  List<String> _selectedTags = [];
  models.Priority? _selectedPriority;
  models.NoteType? _selectedType;
  String? _selectedCategoryId;
  DateTimeRange? _dateRange;
  bool _pinnedOnly = false;
  bool _favoritesOnly = false;
  String _sortBy = 'updated';
  bool _sortDescending = true;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _searchController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildSearchSection(context),
          if (_showFilters) _buildFiltersSection(context),
          _buildResultsSection(context),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: FadeTransition(
          opacity: _headerAnimation,
          child: Text(
            'Advanced Search',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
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
        IconButton(
          icon: Icon(
            _showFilters ? Icons.filter_list_off : Icons.filter_list,
            color: AppTheme.textPrimaryColor,
          ),
          onPressed: () {
            setState(() => _showFilters = !_showFilters);
          },
        ),
        IconButton(
          icon: Icon(
            Icons.clear_all,
            color: AppTheme.textPrimaryColor,
          ),
          onPressed: _clearAllFilters,
        ),
      ],
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search notes by title, content, or tags...',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryColor,
                      ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.textSecondaryColor,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),

            const SizedBox(height: 16),

            // Quick filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickFilterChip(
                    'Pinned',
                    Icons.push_pin,
                    _pinnedOnly,
                    () => setState(() => _pinnedOnly = !_pinnedOnly),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickFilterChip(
                    'Favorites',
                    Icons.favorite,
                    _favoritesOnly,
                    () => setState(() => _favoritesOnly = !_favoritesOnly),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickFilterChip(
                    'Date Range',
                    Icons.date_range,
                    _dateRange != null,
                    _selectDateRange,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(),
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: 300.ms, duration: 600.ms)
          .slideY(begin: -0.2, end: 0),
    );
  }

  Widget _buildQuickFilterChip(
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor
              : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : AppTheme.textSecondaryColor.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppTheme.textSecondaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isSelected ? Colors.white : AppTheme.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value.startsWith('sort:')) {
          setState(() => _sortBy = value.substring(5));
        } else if (value == 'toggle_order') {
          setState(() => _sortDescending = !_sortDescending);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'sort:updated',
          child: Text('Sort by Updated'),
        ),
        const PopupMenuItem(
          value: 'sort:created',
          child: Text('Sort by Created'),
        ),
        const PopupMenuItem(
          value: 'sort:title',
          child: Text('Sort by Title'),
        ),
        const PopupMenuItem(
          value: 'sort:priority',
          child: Text('Sort by Priority'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'toggle_order',
          child: Text(_sortDescending ? 'Ascending' : 'Descending'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.textSecondaryColor.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _sortDescending ? Icons.arrow_downward : Icons.arrow_upward,
              size: 16,
              color: AppTheme.textSecondaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              'Sort',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Advanced Filters',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
            const SizedBox(height: 20),

            // Priority filter
            _buildFilterSection(
              'Priority',
              DropdownButton<models.Priority?>(
                value: _selectedPriority,
                hint: const Text('Any Priority'),
                isExpanded: true,
                underline: const SizedBox(),
                onChanged: (value) => setState(() => _selectedPriority = value),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Any Priority'),
                  ),
                  ...models.Priority.values.map(
                    (priority) => DropdownMenuItem(
                      value: priority,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: priority.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(priority.displayName),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Type filter
            _buildFilterSection(
              'Type',
              DropdownButton<models.NoteType?>(
                value: _selectedType,
                hint: const Text('Any Type'),
                isExpanded: true,
                underline: const SizedBox(),
                onChanged: (value) => setState(() => _selectedType = value),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Any Type'),
                  ),
                  ...models.NoteType.values.map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(type.icon, size: 16),
                          const SizedBox(width: 8),
                          Text(type.displayName),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Category filter
            _buildFilterSection(
              'Category',
              Consumer<NotesProvider>(
                builder: (context, notesProvider, _) {
                  return DropdownButton<String?>(
                    value: _selectedCategoryId,
                    hint: const Text('Any Category'),
                    isExpanded: true,
                    underline: const SizedBox(),
                    onChanged: (value) =>
                        setState(() => _selectedCategoryId = value),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Any Category'),
                      ),
                      ...notesProvider.categories.map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Row(
                            children: [
                              Text(category.emoji),
                              const SizedBox(width: 8),
                              Text(category.name),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Tags filter
            _buildFilterSection(
              'Tags',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _tagController,
                    decoration: InputDecoration(
                      hintText: 'Add tag to filter',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addTag,
                      ),
                    ),
                    onSubmitted: (_) => _addTag(),
                  ),
                  if (_selectedTags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _selectedTags
                          .map(
                            (tag) => Chip(
                              label: Text(tag),
                              onDeleted: () => _removeTag(tag),
                              deleteIconColor: AppTheme.errorColor,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: 500.ms, duration: 600.ms)
          .slideY(begin: -0.3, end: 0),
    );
  }

  Widget _buildFilterSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimaryColor,
              ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildResultsSection(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        var filteredNotes = _getFilteredNotes(notesProvider.allNotes);

        if (filteredNotes.isEmpty) {
          return SliverFillRemaining(
            child: _buildEmptyState(context),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final note = filteredNotes[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 600),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: NoteCard(
                          note: note,
                          onTap: () => _openNote(context, note),
                          onPin: () =>
                              context.read<NotesProvider>().togglePin(note.id),
                          onFavorite: () => context
                              .read<NotesProvider>()
                              .toggleFavorite(note.id),
                          onDelete: () =>
                              context.read<NotesProvider>().deleteNote(note.id),
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: filteredNotes.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
              Icons.search_off,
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
            'No notes found',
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
            'Try adjusting your search filters',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 800.ms)
              .slideY(begin: 0.3, end: 0),
        ],
      ),
    );
  }

  List<models.Note> _getFilteredNotes(List<models.Note> notes) {
    var filtered = notes.where((note) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!note.title.toLowerCase().contains(query) &&
            !note.content.toLowerCase().contains(query) &&
            !note.tags.any((tag) => tag.toLowerCase().contains(query))) {
          return false;
        }
      }

      // Priority filter
      if (_selectedPriority != null && note.priority != _selectedPriority) {
        return false;
      }

      // Type filter
      if (_selectedType != null && note.type != _selectedType) {
        return false;
      }

      // Category filter
      if (_selectedCategoryId != null &&
          note.categoryId != _selectedCategoryId) {
        return false;
      }

      // Tags filter
      if (_selectedTags.isNotEmpty) {
        if (!_selectedTags.every((tag) => note.tags.contains(tag))) {
          return false;
        }
      }

      // Date range filter
      if (_dateRange != null) {
        if (note.createdAt.isBefore(_dateRange!.start) ||
            note.createdAt
                .isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }

      // Pinned filter
      if (_pinnedOnly && !note.isPinned) {
        return false;
      }

      // Favorites filter
      if (_favoritesOnly && !note.isFavorite) {
        return false;
      }

      return true;
    }).toList();

    // Sort results
    filtered.sort((a, b) {
      int comparison = 0;

      switch (_sortBy) {
        case 'title':
          comparison = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          break;
        case 'created':
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case 'priority':
          comparison = a.priority.index.compareTo(b.priority.index);
          break;
        case 'updated':
        default:
          comparison = a.updatedAt.compareTo(b.updatedAt);
          break;
      }

      return _sortDescending ? -comparison : comparison;
    });

    return filtered;
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_selectedTags.contains(tag)) {
      setState(() {
        _selectedTags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() => _selectedTags.remove(tag));
  }

  void _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _clearAllFilters() {
    setState(() {
      _searchQuery = '';
      _selectedTags.clear();
      _selectedPriority = null;
      _selectedType = null;
      _selectedCategoryId = null;
      _dateRange = null;
      _pinnedOnly = false;
      _favoritesOnly = false;
      _sortBy = 'updated';
      _sortDescending = true;
    });
    _searchController.clear();
    _tagController.clear();
  }

  void _openNote(BuildContext context, models.Note note) {
    Navigator.pushNamed(
      context,
      '/note-editor',
      arguments: note,
    );
  }
}
