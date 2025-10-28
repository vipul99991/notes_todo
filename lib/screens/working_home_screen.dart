import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/working_notes_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/enhanced_app_theme.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/simple_add_note_fab.dart';
import '../widgets/category_selector.dart';
import '../screens/working_note_editor.dart';
import '../screens/enhanced_settings_screen.dart';
import '../models/note.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

class WorkingHomeScreen extends StatefulWidget {
  const WorkingHomeScreen({super.key});

  @override
  State<WorkingHomeScreen> createState() => _WorkingHomeScreenState();
}

class _WorkingHomeScreenState extends State<WorkingHomeScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Initialize data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notesProvider =
          Provider.of<WorkingNotesProvider>(context, listen: false);
      notesProvider.initialize().then((_) {
        // Add sample data if no notes exist
        notesProvider.addSampleData();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context, theme),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.background,
              settings.themeVariant.colors['primary']!.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Search Bar
              if (_isSearching) _buildSearchBar(context, theme),

              // Stats Section
              if (!_isSearching) _buildStatsSection(context, theme),

              const SizedBox(height: 16),

              // Tab Bar
              _buildTabBar(context, theme),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildNotesTab(context),
                    _buildCategoriesTab(context),
                    _buildCalendarTab(context),
                    _buildArchiveTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: const SimpleAddNoteFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      title: Text(
        _isSearching ? 'Search Notes' : 'My Notes',
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search),
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                _searchController.clear();
                Provider.of<WorkingNotesProvider>(context, listen: false)
                    .clearSearch();
              }
            });
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () => _navigateToSettings(context),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GlassmorphicContainer(
        child: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search notes...',
            prefixIcon: Icon(Icons.search, color: theme.primaryColor),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      Provider.of<WorkingNotesProvider>(context, listen: false)
                          .clearSearch();
                    },
                  )
                : null,
          ),
          onChanged: (query) {
            Provider.of<WorkingNotesProvider>(context, listen: false)
                .setSearchQuery(query);
          },
        ),
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, ThemeData theme) {
    return Consumer<WorkingNotesProvider>(
      builder: (context, notesProvider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassmorphicContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You have ${notesProvider.totalNotes} notes in ${notesProvider.totalCategories} categories',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        Icons.today,
                        'Today',
                        notesProvider.todayNotesCount.toString(),
                        theme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        Icons.push_pin,
                        'Pinned',
                        notesProvider.pinnedNotesCount.toString(),
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        Icons.access_time,
                        'Recent',
                        notesProvider.recentNotes.length.toString(),
                        Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().slideY(begin: -0.3, duration: 500.ms).fadeIn();
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GlassmorphicContainer(
        padding: const EdgeInsets.all(4),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: theme.primaryColor,
            borderRadius: BorderRadius.circular(12),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.7),
          tabs: const [
            Tab(
              icon: Icon(Icons.note, size: 20),
              text: 'Notes',
            ),
            Tab(
              icon: Icon(Icons.category, size: 20),
              text: 'Categories',
            ),
            Tab(
              icon: Icon(Icons.calendar_today, size: 20),
              text: 'Calendar',
            ),
            Tab(
              icon: Icon(Icons.archive, size: 20),
              text: 'Archive',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesTab(BuildContext context) {
    return Consumer<WorkingNotesProvider>(
      builder: (context, notesProvider, child) {
        if (notesProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final notes = notesProvider.filteredNotes;

        if (notes.isEmpty) {
          return _buildEmptyState(
            context,
            Icons.note_add,
            'No notes yet',
            'Create your first note by tapping the + button',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return _buildNoteCard(context, note)
                .animate()
                .slideY(begin: 0.3, delay: (index * 50).ms, duration: 300.ms)
                .fadeIn();
          },
        );
      },
    );
  }

  Widget _buildNoteCard(BuildContext context, Note note) {
    final theme = Theme.of(context);

    return GlassmorphicCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => _openNoteEditor(context, note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: note.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  note.typeIcon,
                  color: note.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (note.isPinned)
                          Icon(
                            Icons.push_pin,
                            size: 16,
                            color: Colors.orange,
                          ),
                      ],
                    ),
                    if (note.content.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.content,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                note.formattedCreatedDate,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (note.reminderAt != null)
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: theme.primaryColor,
                    ),
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.label,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: note.priorityColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      note.priorityText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: note.priorityColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(BuildContext context) {
    return Consumer<WorkingNotesProvider>(
      builder: (context, notesProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: CategorySelector(
            categories: notesProvider.categories,
            selectedCategoryId: notesProvider.selectedCategoryId.isEmpty
                ? null
                : notesProvider.selectedCategoryId,
            onCategorySelected: (categoryId) {
              notesProvider.setSelectedCategory(categoryId);
              _tabController.animateTo(0); // Switch to notes tab
            },
            onCategoryCreated: (category) {
              notesProvider.addCategory(category);
            },
            onCategoryEdited: (category) {
              notesProvider.updateCategory(category);
            },
            onCategoryDeleted: (categoryId) {
              notesProvider.deleteCategory(categoryId);
            },
          ),
        );
      },
    );
  }

  Widget _buildCalendarTab(BuildContext context) {
    return Consumer<WorkingNotesProvider>(
      builder: (context, notesProvider, child) {
        final notesWithReminders = notesProvider.notes
            .where((note) => note.reminderAt != null)
            .toList();

        if (notesWithReminders.isEmpty) {
          return _buildEmptyState(
            context,
            Icons.calendar_today,
            'No scheduled notes',
            'Set reminders on your notes to see them here',
          );
        }

        // Group notes by date
        final groupedNotes = <String, List<Note>>{};
        for (final note in notesWithReminders) {
          final dateKey = DateFormat('yyyy-MM-dd').format(note.reminderAt!);
          groupedNotes[dateKey] = (groupedNotes[dateKey] ?? [])..add(note);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groupedNotes.length,
          itemBuilder: (context, index) {
            final dateKey = groupedNotes.keys.elementAt(index);
            final notes = groupedNotes[dateKey]!;
            final date = DateTime.parse(dateKey);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    DateFormat('EEEE, MMM dd, yyyy').format(date),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                ...notes.map((note) => _buildNoteCard(context, note)),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildArchiveTab(BuildContext context) {
    return Consumer<WorkingNotesProvider>(
      builder: (context, notesProvider, child) {
        final archivedNotes =
            notesProvider.notes.where((note) => note.isArchived).toList();

        if (archivedNotes.isEmpty) {
          return _buildEmptyState(
            context,
            Icons.archive,
            'No archived notes',
            'Archived notes will appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: archivedNotes.length,
          itemBuilder: (context, index) {
            final note = archivedNotes[index];
            return _buildNoteCard(context, note);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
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
                icon,
                size: 50,
                color: theme.primaryColor.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          .animate()
          .scale(delay: 200.ms, duration: 600.ms, curve: Curves.elasticOut),
    );
  }

  void _openNoteEditor(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkingNoteEditor(note: note),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EnhancedSettingsScreen(),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning! ☀️';
    } else if (hour < 17) {
      return 'Good Afternoon! 🌤️';
    } else {
      return 'Good Evening! 🌙';
    }
  }
}
