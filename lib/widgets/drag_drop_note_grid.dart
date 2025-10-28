import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/note.dart';

import 'glassmorphic_widgets.dart';

class DragDropNoteGrid extends StatefulWidget {
  final List<Note> notes;
  final Function(Note) onNoteTap;
  final Function(Note) onNoteLongPress;
  final Function(int, int) onReorder;
  final bool isGridView;
  final List<String> selectedNoteIds;

  const DragDropNoteGrid({
    super.key,
    required this.notes,
    required this.onNoteTap,
    required this.onNoteLongPress,
    required this.onReorder,
    this.isGridView = true,
    this.selectedNoteIds = const [],
  });

  @override
  State<DragDropNoteGrid> createState() => _DragDropNoteGridState();
}

class _DragDropNoteGridState extends State<DragDropNoteGrid>
    with TickerProviderStateMixin {
  List<Note> _notes = [];
  int? _draggedIndex;
  int? _targetIndex;
  late AnimationController _dragAnimationController;
  late Animation<double> _dragAnimation;

  @override
  void initState() {
    super.initState();
    _notes = List.from(widget.notes);

    _dragAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _dragAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _dragAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(DragDropNoteGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notes != oldWidget.notes) {
      setState(() {
        _notes = List.from(widget.notes);
      });
    }
  }

  @override
  void dispose() {
    _dragAnimationController.dispose();
    super.dispose();
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    setState(() {
      final note = _notes.removeAt(oldIndex);
      _notes.insert(newIndex, note);
    });

    widget.onReorder(oldIndex, newIndex);
  }

  @override
  Widget build(BuildContext context) {
    if (_notes.isEmpty) {
      return _buildEmptyState();
    }

    if (widget.isGridView) {
      return _buildGridView();
    } else {
      return _buildListView();
    }
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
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
    );
  }

  Widget _buildGridView() {
    return ReorderableGridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      padding: const EdgeInsets.all(16),
      onReorder: _onReorder,
      children: _notes.asMap().entries.map((entry) {
        final index = entry.key;
        final note = entry.value;
        final isSelected = widget.selectedNoteIds.contains(note.id);

        return _buildDraggableNoteCard(
          key: ValueKey(note.id),
          note: note,
          index: index,
          isSelected: isSelected,
          isGridView: true,
        );
      }).toList(),
    );
  }

  Widget _buildListView() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      onReorder: _onReorder,
      itemCount: _notes.length,
      itemBuilder: (context, index) {
        final note = _notes[index];
        final isSelected = widget.selectedNoteIds.contains(note.id);

        return _buildDraggableNoteCard(
          key: ValueKey(note.id),
          note: note,
          index: index,
          isSelected: isSelected,
          isGridView: false,
        );
      },
    );
  }

  Widget _buildDraggableNoteCard({
    required Key key,
    required Note note,
    required int index,
    required bool isSelected,
    required bool isGridView,
  }) {
    return GestureDetector(
      key: key,
      onTap: () => widget.onNoteTap(note),
      onLongPress: () {
        widget.onNoteLongPress(note);
        _startDragAnimation();
      },
      child: AnimatedBuilder(
        animation: _dragAnimation,
        builder: (context, child) {
          final isDragged = _draggedIndex == index;
          final isTarget = _targetIndex == index;

          return Transform.scale(
            scale: isDragged ? _dragAnimation.value : 1.0,
            child: Container(
              margin: EdgeInsets.only(
                bottom: isGridView ? 0 : 8,
                top: isTarget ? 4 : 0,
              ),
              child: DragTarget<int>(
                onWillAccept: (draggedIndex) {
                  if (draggedIndex != null && draggedIndex != index) {
                    setState(() {
                      _targetIndex = index;
                    });
                    return true;
                  }
                  return false;
                },
                onLeave: (_) {
                  setState(() {
                    _targetIndex = null;
                  });
                },
                onAccept: (draggedIndex) {
                  _onReorder(draggedIndex, index);
                  _stopDragAnimation();
                },
                builder: (context, candidateData, rejectedData) {
                  return Draggable<int>(
                    data: index,
                    onDragStarted: () {
                      setState(() {
                        _draggedIndex = index;
                      });
                      _startDragAnimation();
                    },
                    onDragEnd: (_) {
                      setState(() {
                        _draggedIndex = null;
                        _targetIndex = null;
                      });
                      _stopDragAnimation();
                    },
                    feedback: Material(
                      color: Colors.transparent,
                      child: Transform.scale(
                        scale: 1.1,
                        child: Container(
                          width: isGridView ? 180 : 350,
                          child: _buildNoteCard(
                            note: note,
                            isSelected: isSelected,
                            isGridView: isGridView,
                            isDragging: true,
                          ),
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: _buildNoteCard(
                        note: note,
                        isSelected: isSelected,
                        isGridView: isGridView,
                        isDragging: false,
                      ),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: isTarget
                            ? Border.all(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              )
                            : null,
                      ),
                      child: _buildNoteCard(
                        note: note,
                        isSelected: isSelected,
                        isGridView: isGridView,
                        isDragging: false,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoteCard({
    required Note note,
    required bool isSelected,
    required bool isGridView,
    required bool isDragging,
  }) {
    final theme = Theme.of(context);
    final cardHeight = isGridView ? 200.0 : 120.0;

    return GlassmorphicCard(
      borderRadius: 20,
      isSelected: isSelected,
      selectedColor: note.color,
      child: Container(
        height: cardHeight,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with category and indicators
            Row(
              children: [
                if (note.categoryId.isNotEmpty) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: note.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      note.categoryId,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: note.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Spacer(),
                if (note.isPinned)
                  Icon(
                    Icons.push_pin,
                    size: 16,
                    color: Colors.amber,
                  ).animate().rotate(duration: 300.ms),
                if (note.isFavorite)
                  Icon(
                    Icons.favorite,
                    size: 16,
                    color: Colors.red,
                  ).animate().scale(duration: 300.ms),
                if (note.reminderAt != null)
                  Icon(
                    Icons.notifications_active,
                    size: 16,
                    color: theme.primaryColor,
                  ).animate().shake(duration: 500.ms),
              ],
            ),

            const SizedBox(height: 12),

            // Title
            if (note.title.isNotEmpty) ...[
              Text(
                note.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: isGridView ? 2 : 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
            ],

            // Content
            Expanded(
              child: Text(
                note.content.isEmpty ? 'Empty note' : note.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: note.content.isEmpty
                      ? theme.colorScheme.onSurface.withOpacity(0.5)
                      : theme.colorScheme.onSurface.withOpacity(0.8),
                  fontStyle: note.content.isEmpty ? FontStyle.italic : null,
                ),
                maxLines: isGridView ? 4 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Footer with date and priority
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.formattedCreatedDate,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
                if (note.priority != Priority.medium)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: note.priority.color,
                      shape: BoxShape.circle,
                    ),
                  ).animate().scale(duration: 500.ms),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startDragAnimation() {
    _dragAnimationController.forward();
  }

  void _stopDragAnimation() {
    _dragAnimationController.reverse();
  }
}

// Custom ReorderableGridView implementation
class ReorderableGridView extends StatelessWidget {
  final int crossAxisCount;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final EdgeInsetsGeometry? padding;
  final ReorderCallback onReorder;
  final List<Widget> children;

  const ReorderableGridView({
    super.key,
    required this.crossAxisCount,
    this.crossAxisSpacing = 0,
    this.mainAxisSpacing = 0,
    this.padding,
    required this.onReorder,
    required this.children,
  });

  static Widget count({
    Key? key,
    required int crossAxisCount,
    double crossAxisSpacing = 0,
    double mainAxisSpacing = 0,
    EdgeInsetsGeometry? padding,
    required ReorderCallback onReorder,
    required List<Widget> children,
  }) {
    return ReorderableGridView(
      key: key,
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
      padding: padding,
      onReorder: onReorder,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
      padding: padding,
      children: children,
    );
  }
}
