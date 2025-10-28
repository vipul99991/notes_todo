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
import '../screens/note_editor_screen.dart';
import '../screens/settings_screen.dart';

class SimpleResponsiveHomeScreen extends StatefulWidget {
  const SimpleResponsiveHomeScreen({super.key});

  @override
  State<SimpleResponsiveHomeScreen> createState() =>
      _SimpleResponsiveHomeScreenState();
}

class _SimpleResponsiveHomeScreenState extends State<SimpleResponsiveHomeScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  bool _isGridView = true;
  List<String> _selectedNoteIds = [];

  @override
  void dispose() {
    _searchController.dispose();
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
              // Header
              _buildHeader(context, responsivePadding),

              // Search Bar
              _buildSearchSection(context, responsivePadding),

              // Notes List
              Expanded(
                child: _buildNotesSection(context, responsivePadding),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildPremiumFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildHeader(BuildContext context, double padding) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(padding),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notes & Todo',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),
                const SizedBox(height: 4),
                Consumer<NotesProvider>(
                  builder: (context, provider, _) {
                    return Text(
                      '${provider.allNotes.length} notes',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    )
                        .animate()
                        .slideX(begin: -0.3, delay: 100.ms, duration: 600.ms)
                        .fadeIn();
                  },
                ),
              ],
            ),
          ),

          // Action buttons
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
                  Icons.settings,
                  color: theme.primaryColor,
                ),
                onPressed: () => _navigateToSettings(context),
                tooltip: 'Settings',
              ),
            ],
          ),
        ],
      ).animate().slideY(begin: -0.3, delay: 200.ms, duration: 600.ms).fadeIn(),
    );
  }

  Widget _buildSearchSection(BuildContext context, double padding) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: padding),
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
      ).animate().slideY(begin: 0.3, delay: 300.ms, duration: 600.ms).fadeIn(),
    );
  }

  Widget _buildNotesSection(BuildContext context, double padding) {
    return Consumer<NotesProvider>(
      builder: (context, provider, _) {
        final notes = provider.filteredNotes;

        if (notes.isEmpty) {
          return _buildEmptyState(context, padding);
        }

        return _buildNotesGrid(context, notes, padding);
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

  Widget _buildPremiumFAB(BuildContext context) {
    return PremiumFloatingActionButton(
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
          onPressed: () {
            // TODO: Navigate to templates
          },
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

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }
}
