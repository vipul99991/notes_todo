import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/premium_search_bar.dart';
import '../widgets/premium_fab.dart';
import '../widgets/premium_note_card.dart';
import '../widgets/category_selector.dart';
import '../widgets/emoji_picker.dart';
import '../widgets/calendar_datetime_picker.dart';
import '../screens/enhanced_settings_screen.dart';
import '../screens/working_note_editor.dart';

class EnhancedHomeScreen extends StatefulWidget {
  const EnhancedHomeScreen({super.key});

  @override
  State<EnhancedHomeScreen> createState() => _EnhancedHomeScreenState();
}

class _EnhancedHomeScreenState extends State<EnhancedHomeScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  bool _isGridView = true;
  List<String> _selectedNoteIds = [];
  String? _selectedCategoryId;
  Priority? _selectedPriority;
  bool _showOnlyPinned = false;
  bool _showOnlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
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
          child: Column(
            children: [
              // Header with Stats
              _buildEnhancedHeader(context, responsivePadding),

              // Quick Actions Bar
              _buildQuickActionsBar(context, responsivePadding),

              // Tabs
              _buildTabBar(context),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildNotesTab(context, responsivePadding),
                    _buildCategoriesTab(context, responsivePadding),
                    _buildCalendarTab(context, responsivePadding),
                    _buildArchiveTab(context, responsivePadding),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildEnhancedFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Enhanced Header with Statistics
  Widget _buildEnhancedHeader(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(padding),
      child: GlassmorphicContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // App Title & Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes & Todo 📝',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      )
                          .animate()
                          .slideX(begin: -0.3, duration: 600.ms)
                          .fadeIn(),
                      const SizedBox(height: 4),
                      Text(
                        _getTimeGreeting(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      )
                          .animate()
                          .slideX(begin: -0.3, delay: 100.ms, duration: 600.ms)
                          .fadeIn(),
                    ],
                  ),
                ),

                // Action Buttons
                Row(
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
                      onPressed: () => _showFilterDialog(context),
                      tooltip: 'Filters',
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
              ],
            ),

            const SizedBox(height: 16),

            // Statistics Cards
            Consumer<NotesProvider>(
              builder: (context, provider, _) {
                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        '📝',
                        '${provider.allNotes.length}',
                        'Total Notes',
                        theme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        '📌',
                        '${provider.pinnedNotesCount}',
                        'Pinned',
                        AppTheme.warningColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        '⭐',
                        '${provider.favoriteNotesCount}',
                        'Favorites',
                        AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        '🗂️',
                        '${provider.categories.length}',
                        'Categories',
                        AppTheme.accentColor,
                      ),
                    ),
                  ],
                );
              },
            )
                .animate()
                .slideY(begin: 0.3, delay: 200.ms, duration: 600.ms)
                .fadeIn(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String emoji, String value,
      String label, Color color) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _onStatCardTap(label),
      child: Container(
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
            Text(
              emoji,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Quick Actions Bar
  Widget _buildQuickActionsBar(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padding),
      height: 60,
      child: Row(
        children: [
          // Search Bar
          Expanded(
            child: PremiumSearchBar(
              controller: _searchController,
              onChanged: (value) {
                context.read<NotesProvider>().setSearchQuery(value);
              },
              onClear: () {
                context.read<NotesProvider>().setSearchQuery('');
              },
              showMicButton: true,
              suggestions: _getSearchSuggestions(),
            ),
          ),

          const SizedBox(width: 8),

          // Quick Filter Buttons
          IconButton(
            icon: Icon(
              Icons.calendar_today,
              color: theme.primaryColor,
            ),
            onPressed: () => _showCalendarPicker(context),
            tooltip: 'Set Reminder',
          ),

          IconButton(
            icon: Icon(
              Icons.emoji_emotions,
              color: theme.primaryColor,
            ),
            onPressed: () => _showQuickEmojiPicker(context),
            tooltip: 'Quick Emoji',
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, delay: 300.ms, duration: 600.ms).fadeIn();
  }

  // Tab Bar
  Widget _buildTabBar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TabBar(
        controller: _tabController,
        labelColor: theme.primaryColor,
        unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
        indicatorColor: theme.primaryColor,
        indicatorWeight: 3,
        tabs: const [
          Tab(icon: Icon(Icons.note), text: 'Notes'),
          Tab(icon: Icon(Icons.category), text: 'Categories'),
          Tab(icon: Icon(Icons.calendar_today), text: 'Calendar'),
          Tab(icon: Icon(Icons.archive), text: 'Archive'),
        ],
      ),
    ).animate().slideY(begin: -0.3, delay: 400.ms, duration: 600.ms).fadeIn();
  }

  // Notes Tab
  Widget _buildNotesTab(BuildContext context, double padding) {
    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        var notes = provider.filteredNotes;

        // Apply additional filters
        if (_selectedCategoryId != null) {
          notes = notes
              .where((note) => note.categoryId == _selectedCategoryId)
              .toList();
        }

        if (_selectedPriority != null) {
          notes = notes
              .where((note) => note.priority == _selectedPriority)
              .toList();
        }

        if (_showOnlyPinned) {
          notes = notes.where((note) => note.isPinned).toList();
        }

        if (_showOnlyFavorites) {
          notes = notes.where((note) => note.isFavorite).toList();
        }

        if (notes.isEmpty) {
          return _buildEmptyState(context, padding);
        }

        return _buildNotesGrid(context, notes, padding);
      },
    );
  }

  // Categories Tab
  Widget _buildCategoriesTab(BuildContext context, double padding) {
    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: EdgeInsets.all(padding),
          child: CategorySelector(
            categories: provider.categories,
            selectedCategoryId: _selectedCategoryId,
            onCategorySelected: (categoryId) {
              setState(() {
                _selectedCategoryId = categoryId;
              });
              _tabController.animateTo(0); // Switch to Notes tab
            },
            onCategoryCreated: (category) {
              provider.addCategory(category);
            },
            onCategoryEdited: (category) {
              provider.updateCategory(category);
            },
            onCategoryDeleted: (categoryId) {
              provider.deleteCategory(categoryId);
            },
          ),
        );
      },
    );
  }

  // Calendar Tab
  Widget _buildCalendarTab(BuildContext context, double padding) {
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        children: [
          CalendarDateTimePicker(
            selectedDate: DateTime.now(),
            onDateChanged: (date) {
              // Handle date selection for filtering notes by date
            },
            onTimeChanged: (time) {
              // Handle time selection
            },
            title: 'View Notes by Date',
          ),

          const SizedBox(height: 16),

          // Notes with reminders
          Expanded(
            child: Consumer<NotesProvider>(
              builder: (context, provider, _) {
                final notesWithReminders = provider.allNotes
                    .where((note) => note.reminderAt != null)
                    .toList();

                if (notesWithReminders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '📅',
                          style: TextStyle(fontSize: 48),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No scheduled notes',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create notes with reminders to see them here',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.7),
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: notesWithReminders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final note = notesWithReminders[index];
                    return PremiumNoteCard(
                      note: note,
                      onTap: () => _openNoteEditor(context, note),
                      onLongPress: () => _toggleNoteSelection(note.id),
                      isSelected: _selectedNoteIds.contains(note.id),
                      isGridView: false,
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

  // Archive Tab
  Widget _buildArchiveTab(BuildContext context, double padding) {
    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        final archivedNotes = provider.archivedNotes;

        if (archivedNotes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '🗄️',
                  style: TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  'No archived notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Archived notes will appear here',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.all(padding),
          child: ListView.separated(
            itemCount: archivedNotes.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final note = archivedNotes[index];
              return PremiumNoteCard(
                note: note,
                onTap: () => _openNoteEditor(context, note),
                onLongPress: () => _showArchiveOptions(context, note),
                isSelected: false,
                isGridView: false,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding),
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
    );
  }

  Widget _buildNotesGrid(
      BuildContext context, List<Note> notes, double padding) {
    final crossAxisCount = AppTheme.getGridCrossAxisCount(context);

    if (_isGridView) {
      return Padding(
        padding: EdgeInsets.all(padding),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppTheme.spacingM,
            mainAxisSpacing: AppTheme.spacingM,
            childAspectRatio: 0.8,
          ),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return PremiumNoteCard(
              note: note,
              onTap: () => _openNoteEditor(context, note),
              onLongPress: () => _toggleNoteSelection(note.id),
              isSelected: _selectedNoteIds.contains(note.id),
              isGridView: true,
            )
                .animate()
                .slideY(begin: 0.3, delay: (index * 50).ms, duration: 600.ms)
                .fadeIn();
          },
        ),
      );
    } else {
      return Padding(
        padding: EdgeInsets.all(padding),
        child: ListView.separated(
          itemCount: notes.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppTheme.spacingM),
          itemBuilder: (context, index) {
            final note = notes[index];
            return PremiumNoteCard(
              note: note,
              onTap: () => _openNoteEditor(context, note),
              onLongPress: () => _toggleNoteSelection(note.id),
              isSelected: _selectedNoteIds.contains(note.id),
              isGridView: false,
            )
                .animate()
                .slideX(begin: 0.3, delay: (index * 50).ms, duration: 600.ms)
                .fadeIn();
          },
        ),
      );
    }
  }

  Widget _buildEnhancedFAB(BuildContext context) {
    return PremiumFloatingActionButton(
      items: [
        FloatingActionButtonItem(
          icon: Icons.note_add,
          tooltip: 'Text Note',
          onPressed: () => _createNote(context, NoteType.text),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        FloatingActionButtonItem(
          icon: Icons.check_box,
          tooltip: 'Todo List',
          onPressed: () => _createNote(context, NoteType.todo),
          backgroundColor: AppTheme.successColor,
        ),
        FloatingActionButtonItem(
          icon: Icons.checklist,
          tooltip: 'Checklist',
          onPressed: () => _createNote(context, NoteType.checklist),
          backgroundColor: AppTheme.warningColor,
        ),
        FloatingActionButtonItem(
          icon: Icons.mic,
          tooltip: 'Voice Note',
          onPressed: () => _createNote(context, NoteType.voice),
          backgroundColor: AppTheme.accentColor,
        ),
        FloatingActionButtonItem(
          icon: Icons.camera_alt,
          tooltip: 'Photo Note',
          onPressed: () => _createNote(context, NoteType.image),
          backgroundColor: Colors.deepPurple,
        ),
        FloatingActionButtonItem(
          icon: Icons.brush,
          tooltip: 'Sketch',
          onPressed: () => _createNote(context, NoteType.sketch),
          backgroundColor: Colors.deepOrange,
        ),
      ],
    );
  }

  // Helper Methods
  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 🌅';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }

  void _onStatCardTap(String label) {
    switch (label) {
      case 'Pinned':
        setState(() {
          _showOnlyPinned = !_showOnlyPinned;
          _showOnlyFavorites = false;
        });
        break;
      case 'Favorites':
        setState(() {
          _showOnlyFavorites = !_showOnlyFavorites;
          _showOnlyPinned = false;
        });
        break;
    }
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        child: GlassmorphicContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Filter Notes',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 16),

              // Priority Filter
              DropdownButtonFormField<Priority?>(
                value: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  prefixIcon: Icon(Icons.priority_high),
                ),
                items: [
                  const DropdownMenuItem(
                      value: null, child: Text('All Priorities')),
                  ...Priority.values.map((priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority.displayName),
                      )),
                ],
                onChanged: (priority) {
                  setState(() {
                    _selectedPriority = priority;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCalendarPicker(BuildContext context) {
    // Implement calendar picker for reminders
  }

  void _showQuickEmojiPicker(BuildContext context) async {
    final emoji = await showEmojiPickerBottomSheet(context);
    if (emoji != null) {
      // Use emoji for quick categorization or tagging
    }
  }

  void _showArchiveOptions(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        child: GlassmorphicContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.unarchive),
                title: const Text('Restore Note'),
                onTap: () {
                  context.read<NotesProvider>().toggleArchive(note.id);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete,
                    color: Theme.of(context).colorScheme.error),
                title: const Text('Delete Permanently'),
                onTap: () {
                  context.read<NotesProvider>().deleteNote(note.id);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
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

  void _createNote(BuildContext context, NoteType type) {
    final note = Note(
      title: '',
      content: '',
      type: type,
      categoryId: _selectedCategoryId ?? '',
    );
    _openNoteEditor(context, note);
  }

  void _openNoteEditor(BuildContext context, Note? note) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            WorkingNoteEditor(note: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EnhancedSettingsScreen()),
    );
  }
}
