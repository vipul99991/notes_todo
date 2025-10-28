import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/emoji_picker.dart';

class CategorySelector extends StatefulWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final Function(String?) onCategorySelected;
  final Function(Category)? onCategoryCreated;
  final Function(Category)? onCategoryEdited;
  final Function(String)? onCategoryDeleted;
  final bool allowEdit;

  const CategorySelector({
    super.key,
    required this.categories,
    this.selectedCategoryId,
    required this.onCategorySelected,
    this.onCategoryCreated,
    this.onCategoryEdited,
    this.onCategoryDeleted,
    this.allowEdit = true,
  });

  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  bool _showCreateForm = false;
  String? _editingCategoryId;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedEmoji = '📝';
  Color _selectedColor = Colors.blue;

  // Predefined color palette - reduced for better fit
  final List<Color> _colorPalette = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.amber,
    Colors.cyan,
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassmorphicContainer(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Categories',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.allowEdit)
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showCreateForm = !_showCreateForm;
                      _editingCategoryId = null;
                      _clearForm();
                    });
                  },
                  icon: Icon(
                    _showCreateForm ? Icons.close : Icons.add,
                    color: theme.primaryColor,
                  ),
                  tooltip: _showCreateForm ? 'Cancel' : 'Add Category',
                ),
            ],
          ).animate().slideY(begin: -0.2, duration: 400.ms).fadeIn(),

          const SizedBox(height: 16),

          // Create/Edit Form
          if (_showCreateForm || _editingCategoryId != null)
            _buildCategoryForm(context, theme),

          // Categories Grid
          if (widget.categories.isEmpty)
            _buildEmptyState(context, theme)
          else
            _buildCategoriesGrid(context, theme),
        ],
      ),
    );
  }

  Widget _buildCategoryForm(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editingCategoryId != null
                ? 'Edit Category'
                : 'Create New Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 16),

          // Emoji Selection
          Row(
            children: [
              GestureDetector(
                onTap: () => _showEmojiPicker(context),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _selectedColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedColor.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _selectedEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Category Name',
                    prefixIcon: Icon(Icons.category, color: theme.primaryColor),
                    filled: true,
                    fillColor: theme.primaryColor.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: theme.primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Description
          TextField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Description (Optional)',
              prefixIcon: Icon(Icons.description, color: theme.primaryColor),
              filled: true,
              fillColor: theme.primaryColor.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: theme.primaryColor,
                  width: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Color Selection
          Text(
            'Choose Color',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final itemSize = screenWidth < 400 ? 28.0 : 32.0;
              final spacing = screenWidth < 400 ? 6.0 : 8.0;

              return Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: 200, // Prevent vertical overflow
                ),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: _colorPalette.map((color) {
                      final isSelected = _selectedColor == color;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: itemSize,
                          height: itemSize,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: theme.colorScheme.onSurface,
                                    width: 2,
                                  )
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.withOpacity(0.5),
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: itemSize * 0.5,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _showCreateForm = false;
                      _editingCategoryId = null;
                      _clearForm();
                    });
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saveCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(_editingCategoryId != null ? 'Update' : 'Create'),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: -0.3, duration: 500.ms).fadeIn();
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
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
              Icons.category_outlined,
              size: 40,
              color: theme.primaryColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No categories yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create categories to organize your notes',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      )
          .animate()
          .scale(delay: 200.ms, duration: 600.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildCategoriesGrid(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        // All Categories option
        _buildCategoryTile(
          context,
          theme,
          null,
          '📋',
          'All Notes',
          'View all notes',
          theme.primaryColor,
          widget.categories.fold(0, (sum, cat) => sum + cat.noteCount),
        ),

        const SizedBox(height: 8),

        // Categories
        ...widget.categories.map((category) {
          return _buildCategoryTile(
            context,
            theme,
            category.id,
            category.emoji,
            category.name,
            category.description,
            category.color,
            category.noteCount,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildCategoryTile(
    BuildContext context,
    ThemeData theme,
    String? categoryId,
    String emoji,
    String name,
    String description,
    Color color,
    int noteCount,
  ) {
    final isSelected = widget.selectedCategoryId == categoryId;
    final isAll = categoryId == null;

    return GestureDetector(
      onTap: () => widget.onCategorySelected(categoryId),
      onLongPress: !isAll && widget.allowEdit
          ? () => _showCategoryOptions(context, categoryId)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? color : theme.colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Emoji Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Category Info
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: Text(
                          name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? color : null,
                            fontSize: constraints.maxWidth < 200 ? 14 : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth,
                          ),
                          child: Text(
                            description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7),
                              fontSize: constraints.maxWidth < 200 ? 11 : null,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),

            // Note Count
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$noteCount',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .slideX(
            begin: 0.3,
            delay: (widget.categories.indexOf(
                      widget.categories.firstWhere(
                        (cat) => cat.id == categoryId,
                        orElse: () => widget.categories.first,
                      ),
                    ) *
                    100)
                .ms,
            duration: 500.ms)
        .fadeIn();
  }

  void _showEmojiPicker(BuildContext context) async {
    final emoji = await showEmojiPickerBottomSheet(
      context,
      currentEmoji: _selectedEmoji,
    );

    if (emoji != null) {
      setState(() {
        _selectedEmoji = emoji;
      });
    }
  }

  void _showCategoryOptions(BuildContext context, String categoryId) {
    final category =
        widget.categories.firstWhere((cat) => cat.id == categoryId);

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
                leading:
                    Icon(Icons.edit, color: Theme.of(context).primaryColor),
                title: const Text('Edit Category'),
                onTap: () {
                  Navigator.pop(context);
                  _editCategory(category);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete,
                    color: Theme.of(context).colorScheme.error),
                title: const Text('Delete Category'),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(context, category);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editCategory(Category category) {
    setState(() {
      _editingCategoryId = category.id;
      _showCreateForm = true;
      _nameController.text = category.name;
      _descriptionController.text = category.description;
      _selectedEmoji = category.emoji;
      _selectedColor = category.color;
    });
  }

  void _showDeleteConfirmation(BuildContext context, Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "${category.name}"? Notes in this category will be moved to "All Notes".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              widget.onCategoryDeleted?.call(category.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _saveCategory() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a category name')),
      );
      return;
    }

    final category = Category(
      id: _editingCategoryId,
      name: name,
      emoji: _selectedEmoji,
      color: _selectedColor,
      description: _descriptionController.text.trim(),
    );

    if (_editingCategoryId != null) {
      widget.onCategoryEdited?.call(category);
    } else {
      widget.onCategoryCreated?.call(category);
    }

    setState(() {
      _showCreateForm = false;
      _editingCategoryId = null;
      _clearForm();
    });
  }

  void _clearForm() {
    _nameController.clear();
    _descriptionController.clear();
    _selectedEmoji = '📝';
    _selectedColor = Colors.blue;
  }
}
