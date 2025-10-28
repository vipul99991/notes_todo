import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/priority_selector.dart';
import '../widgets/type_selector.dart';
import '../widgets/tag_input.dart';
import '../widgets/reminder_widget.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen>
    with TickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late FocusNode _titleFocusNode;
  late FocusNode _contentFocusNode;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  Color _selectedColor = AppTheme.categoryColors[0];
  Priority _selectedPriority = Priority.low;
  NoteType _selectedType = NoteType.text;
  List<String> _tags = [];
  String _selectedCategoryId = '';
  DateTime? _reminderAt;

  bool _hasChanges = false;
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
    _titleFocusNode = FocusNode();
    _contentFocusNode = FocusNode();

    if (widget.note != null) {
      _selectedColor = widget.note!.color;
      _selectedPriority = widget.note!.priority;
      _selectedType = widget.note!.type;
      _tags = List.from(widget.note!.tags);
      _selectedCategoryId = widget.note!.categoryId;
      _reminderAt = widget.note!.reminderAt;
    }

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _slideController.forward();

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);

    // Auto-focus title for new notes
    if (widget.note == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _titleFocusNode.requestFocus();
      });
    }

    // Listen for keyboard visibility
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MediaQuery.of(context).viewInsets.bottom > 0
          ? setState(() => _isKeyboardVisible = true)
          : setState(() => _isKeyboardVisible = false);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _titleFocusNode.dispose();
    _contentFocusNode.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _hasChanges) {
          _showDiscardDialog();
        }
      },
      child: Scaffold(
        backgroundColor: _selectedColor.withOpacity(0.05),
        appBar: _buildAppBar(context),
        body: SlideTransition(
          position: _slideAnimation,
          child: _buildBody(context),
        ),
        bottomNavigationBar: _buildBottomBar(context),
        floatingActionButton: _buildSaveFab(context),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (_hasChanges) {
            _showDiscardDialog();
          } else {
            Navigator.pop(context);
          }
        },
      ),
      title: Text(
        widget.note == null ? 'New Note' : 'Edit Note',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      )
          .animate()
          .fadeIn(delay: 200.ms, duration: 600.ms)
          .slideX(begin: -0.2, end: 0),
      actions: [
        IconButton(
          icon: Icon(
            _reminderAt != null
                ? Icons.notifications_active
                : Icons.notifications_outlined,
            color: _reminderAt != null ? AppTheme.primaryColor : null,
          ),
          onPressed: _showReminderDialog,
        ),
        if (widget.note != null)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _showDeleteDialog,
          ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: _showOptionsMenu,
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Color Selector
          _buildColorSelector(),
          const SizedBox(height: 20),

          // Title Field
          _buildTitleField(),
          const SizedBox(height: 20),

          // Metadata Row
          _buildMetadataRow(),
          const SizedBox(height: 20),

          // Content Field
          Expanded(child: _buildContentField()),

          // Tags Section
          if (_tags.isNotEmpty || _isKeyboardVisible) ...[
            const SizedBox(height: 20),
            _buildTagsSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildColorSelector() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppTheme.categoryColors.length,
        itemBuilder: (context, index) {
          final color = AppTheme.categoryColors[index];
          final isSelected = color == _selectedColor;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedColor = color);
              _onTextChanged();
              HapticFeedback.lightImpact();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.transparent,
                  width: 3,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      color: Colors.black,
                      size: 20,
                    )
                  : null,
            ),
          );
        },
      ),
    )
        .animate()
        .fadeIn(delay: 300.ms, duration: 600.ms)
        .slideY(begin: -0.3, end: 0);
  }

  Widget _buildTitleField() {
    return Container(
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
        controller: _titleController,
        focusNode: _titleFocusNode,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
        decoration: InputDecoration(
          hintText: 'Note title...',
          hintStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.black38,
                fontWeight: FontWeight.w400,
              ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        textCapitalization: TextCapitalization.sentences,
        maxLines: 2,
      ),
    )
        .animate()
        .fadeIn(delay: 400.ms, duration: 600.ms)
        .slideY(begin: -0.2, end: 0);
  }

  Widget _buildMetadataRow() {
    return Row(
      children: [
        Expanded(
          child: TypeSelector(
            selectedType: _selectedType,
            onChanged: (type) {
              setState(() => _selectedType = type);
              _onTextChanged();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PrioritySelector(
            selectedPriority: _selectedPriority,
            onChanged: (priority) {
              setState(() => _selectedPriority = priority);
              _onTextChanged();
            },
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: 500.ms, duration: 600.ms)
        .slideY(begin: -0.1, end: 0);
  }

  Widget _buildContentField() {
    return Container(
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
        controller: _contentController,
        focusNode: _contentFocusNode,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.black87,
              height: 1.5,
            ),
        decoration: InputDecoration(
          hintText: 'Start writing...',
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.black38,
              ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        textCapitalization: TextCapitalization.sentences,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
      ),
    )
        .animate()
        .fadeIn(delay: 600.ms, duration: 600.ms)
        .slideY(begin: 0.1, end: 0);
  }

  Widget _buildTagsSection() {
    return TagInput(
      tags: _tags,
      onTagsChanged: (tags) {
        setState(() => _tags = tags);
        _onTextChanged();
      },
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            widget.note?.formattedCreatedDate ?? 'New note',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          ),
          const Spacer(),
          Text(
            '${_titleController.text.length + _contentController.text.length} characters',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: _saveNote,
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.save),
      label: const Text('Save'),
    )
        .animate()
        .fadeIn(delay: 800.ms, duration: 600.ms)
        .slideY(begin: 1, end: 0, curve: Curves.elasticOut);
  }

  void _saveNote() async {
    if (_titleController.text.trim().isEmpty &&
        _contentController.text.trim().isEmpty) {
      Navigator.pop(context);
      return;
    }

    final notesProvider = context.read<NotesProvider>();

    if (widget.note == null) {
      // Create new note
      final note = Note(
        title: _titleController.text.trim().isEmpty
            ? 'Untitled Note'
            : _titleController.text.trim(),
        content: _contentController.text.trim(),
        type: _selectedType,
        priority: _selectedPriority,
        color: _selectedColor,
        categoryId: _selectedCategoryId,
        tags: _tags,
        reminderAt: _reminderAt,
      );
      await notesProvider.addNote(note);
    } else {
      // Update existing note
      final updatedNote = widget.note!.copyWith(
        title: _titleController.text.trim().isEmpty
            ? 'Untitled Note'
            : _titleController.text.trim(),
        content: _contentController.text.trim(),
        type: _selectedType,
        priority: _selectedPriority,
        color: _selectedColor,
        categoryId: _selectedCategoryId,
        tags: _tags,
        reminderAt: _reminderAt,
      );
      await notesProvider.updateNote(updatedNote);
    }

    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text(
            'You have unsaved changes. Are you sure you want to discard them?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close editor
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note?'),
        content:
            Text('Are you sure you want to delete "${widget.note?.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<NotesProvider>().deleteNote(widget.note!.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close editor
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

  void _showOptionsMenu() {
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
            ListTile(
              leading: const Icon(Icons.color_lens),
              title: const Text('Custom Color'),
              onTap: _showColorPicker,
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Change Category'),
              onTap: _showCategoryPicker,
            ),
            if (widget.note != null) ...[
              ListTile(
                leading: Icon(
                  widget.note!.isPinned
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
                ),
                title: Text(widget.note!.isPinned ? 'Unpin' : 'Pin'),
                onTap: () {
                  context.read<NotesProvider>().togglePin(widget.note!.id);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(
                  widget.note!.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                title: Text(widget.note!.isFavorite
                    ? 'Remove from Favorites'
                    : 'Add to Favorites'),
                onTap: () {
                  context.read<NotesProvider>().toggleFavorite(widget.note!.id);
                  Navigator.pop(context);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showColorPicker() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pick a Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _selectedColor,
            onColorChanged: (color) {
              setState(() => _selectedColor = color);
              _onTextChanged();
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker() {
    Navigator.pop(context);
    // TODO: Implement category picker
  }

  void _showReminderDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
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
              ReminderWidget(
                currentReminder: _reminderAt,
                onReminderChanged: (DateTime? reminder) {
                  setState(() {
                    _reminderAt = reminder;
                    _hasChanges = true;
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
