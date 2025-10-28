import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/working_notes_provider.dart';
import '../models/note.dart';
import '../widgets/glassmorphic_widgets.dart';
import '../widgets/emoji_picker.dart';
import '../widgets/voice_recording_widget.dart';

class WorkingNoteEditor extends StatefulWidget {
  final Note? note;
  final String? initialCategory;
  final String? initialTitle;
  final String? attachmentPath;
  final String? noteType;

  const WorkingNoteEditor({
    super.key,
    this.note,
    this.initialCategory,
    this.initialTitle,
    this.attachmentPath,
    this.noteType,
  });

  @override
  State<WorkingNoteEditor> createState() => _WorkingNoteEditorState();
}

class _WorkingNoteEditorState extends State<WorkingNoteEditor>
    with TickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  String _selectedEmoji = '📝';
  Color _selectedColor = Colors.blue;
  DateTime? _reminderDateTime;
  String _category = '';
  bool _isPinned = false;
  bool _isProtected = false;
  bool _hasUnsavedChanges = false;
  String? _attachmentPath;
  String _noteType = 'text';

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
    Colors.deepOrange,
    Colors.lightGreen,
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _initializeNote();
    _animationController.forward();
  }

  void _initializeNote() {
    if (widget.note != null) {
      final note = widget.note!;
      _titleController = TextEditingController(text: note.title);
      _contentController = TextEditingController(text: note.content);
      _selectedEmoji =
          '📝'; // Default emoji since Note model doesn't have emoji field
      _selectedColor = note.color;
      _reminderDateTime = note.reminderAt;
      _category = note.categoryId;
      _isPinned = note.isPinned;
      _isProtected =
          false; // Default since Note model doesn't have isProtected field
    } else {
      _titleController = TextEditingController(text: widget.initialTitle ?? '');
      _contentController = TextEditingController();
      _category = widget.initialCategory ?? '';
      _attachmentPath = widget.attachmentPath;
      _noteType = widget.noteType ?? 'text';
    }

    // Listen for changes
    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _handleBackButton();
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.background,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context, theme),
        body: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.background,
                      _selectedColor.withOpacity(0.05),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // Note Header
                        _buildNoteHeader(context, theme),

                        const SizedBox(height: 24),

                        // Title Input
                        _buildTitleInput(context, theme),

                        const SizedBox(height: 16),

                        // Content Input
                        _buildContentInput(context, theme),

                        const SizedBox(height: 16),

                        // Add Attachment Button
                        _buildAddAttachmentButton(context, theme),

                        if (_attachmentPath != null) ...[
                          const SizedBox(height: 12),
                          // Attachments Section
                          _buildAttachmentSection(context, theme),
                        ],

                        const SizedBox(height: 24),

                        // Options Section
                        _buildOptionsSection(context, theme),

                        const SizedBox(height: 24),

                        // Action Buttons
                        _buildActionButtons(context, theme),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    final currentTime = DateTime.now();
    final createdTime = widget.note?.createdAt ?? currentTime;

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface.withOpacity(0.9),
              theme.colorScheme.surface.withOpacity(0.7),
              Colors.transparent,
            ],
          ),
        ),
      ),
      leading: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 200),
        child: IconButton(
          icon: Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.primaryColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: theme.primaryColor,
              size: 16,
            ),
          ),
          onPressed: () => _handleBackButton(),
        ),
      ),
      title: Column(
        children: [
          Text(
            widget.note != null ? 'Edit Note' : 'New Note',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2),
          Text(
            widget.note != null
                ? 'Created ${DateFormat('MMM dd, yyyy • hh:mm a').format(createdTime)}'
                : DateFormat('MMM dd, yyyy • hh:mm a').format(currentTime),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontSize: 11,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (_hasUnsavedChanges)
          Container(
            margin: const EdgeInsets.only(right: 4),
            child: AnimatedScale(
              scale: _hasUnsavedChanges ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.save,
                      key: ValueKey('save'),
                      color: theme.primaryColor,
                      size: 20,
                    ),
                  ),
                  onPressed: _saveNote,
                  tooltip: 'Save Note',
                ),
              ),
            ),
          ),
        IconButton(
          icon: Icon(
            _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            color: _isPinned ? theme.primaryColor : theme.colorScheme.onSurface,
          ),
          onPressed: () {
            setState(() {
              _isPinned = !_isPinned;
              _hasUnsavedChanges = true;
            });
          },
          tooltip: _isPinned ? 'Unpin Note' : 'Pin Note',
        ),
      ],
    );
  }

  Widget _buildNoteHeader(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Emoji Selector
              GestureDetector(
                onTap: () => _showEmojiPicker(context),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _selectedColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedColor.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _selectedEmoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Note Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Created: ${_formatDateTime(widget.note?.createdAt ?? DateTime.now())}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    if (widget.note != null)
                      Text(
                        'Modified: ${_formatDateTime(widget.note!.updatedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Color Selector
          _buildColorSelector(theme),
        ],
      ),
    ).animate().slideY(begin: -0.3, duration: 500.ms).fadeIn();
  }

  Widget _buildColorSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Note Color',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _colorPalette.length,
            itemBuilder: (context, index) {
              final color = _colorPalette[index];
              final isSelected = _selectedColor == color;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                    _hasUnsavedChanges = true;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: theme.colorScheme.onSurface,
                            width: 3,
                          )
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20,
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTitleInput(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.title,
                color: theme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Title',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Enter note title...',
              hintStyle: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              filled: true,
              fillColor: _selectedColor.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _selectedColor,
                  width: 2,
                ),
              ),
            ),
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
        ],
      ),
    ).animate().slideX(begin: -0.3, delay: 200.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildContentInput(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description,
                color: theme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Content',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            maxLines: 12,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Write your note here...',
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              filled: true,
              fillColor: _selectedColor.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _selectedColor,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: 0.3, delay: 300.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildAttachmentSection(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getAttachmentIcon(),
                color: theme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Attachment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  setState(() {
                    _attachmentPath = null;
                    _hasUnsavedChanges = true;
                  });
                },
                tooltip: 'Remove attachment',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAttachmentPreview(context, theme),
        ],
      ),
    ).animate().slideY(begin: 0.3, delay: 350.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildAttachmentPreview(BuildContext context, ThemeData theme) {
    switch (_noteType) {
      case 'voice':
        return _buildVoiceAttachment(context, theme);
      case 'camera':
      case 'photo':
        return _buildImageAttachment(context, theme);
      case 'drawing':
        return _buildDrawingAttachment(context, theme);
      case 'video':
        return _buildVideoAttachment(context, theme);
      case 'file':
        return _buildFileAttachment(context, theme);
      default:
        return _buildGenericAttachment(context, theme);
    }
  }

  Widget _buildVoiceAttachment(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.mic,
              color: Colors.orange,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Voice Recording',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _attachmentPath?.split('/').last ?? 'Unknown file',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Playing voice recording (simulated)')),
              );
            },
            icon: const Icon(Icons.play_arrow),
            style: IconButton.styleFrom(
              backgroundColor: Colors.orange.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageAttachment(BuildContext context, ThemeData theme) {
    final isCamera = _noteType == 'camera';
    final color = isCamera ? Colors.green : Colors.blue;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCamera ? Icons.camera_alt : Icons.photo,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCamera ? 'Camera Photo' : 'Photo',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _attachmentPath?.split('/').last ?? 'Unknown file',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to view full size',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingAttachment(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.purple.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.brush,
              color: Colors.purple,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Drawing',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Tap to edit drawing',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.purple,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Opening drawing editor (simulated)')),
              );
            },
            icon: const Icon(Icons.edit),
            style: IconButton.styleFrom(
              backgroundColor: Colors.purple.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoAttachment(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.video_camera_back,
              color: Colors.red,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Video Recording',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _attachmentPath?.split('/').last ?? 'Unknown file',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to play video',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Playing video (simulated)')),
              );
            },
            icon: const Icon(Icons.play_circle_outline),
            style: IconButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.1),
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.indigo.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getFileIcon(),
              color: Colors.indigo,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'File Attachment',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _attachmentPath?.split('_').last ?? 'Unknown file',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to open file',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.indigo,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening file (simulated)')),
                  );
                },
                icon: const Icon(Icons.open_in_new),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.indigo.withOpacity(0.1),
                  foregroundColor: Colors.indigo,
                ),
                iconSize: 20,
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sharing file (simulated)')),
                  );
                },
                icon: const Icon(Icons.share),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.indigo.withOpacity(0.1),
                  foregroundColor: Colors.indigo,
                ),
                iconSize: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getFileIcon() {
    final fileName = _attachmentPath ?? '';
    if (fileName.contains('document')) return Icons.description;
    if (fileName.contains('spreadsheet')) return Icons.table_chart;
    if (fileName.contains('presentation')) return Icons.slideshow;
    return Icons.insert_drive_file;
  }

  Widget _buildGenericAttachment(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.attach_file,
            color: theme.primaryColor,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _attachmentPath?.split('/').last ?? 'Attachment',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAttachmentIcon() {
    switch (_noteType) {
      case 'voice':
        return Icons.mic;
      case 'camera':
        return Icons.camera_alt;
      case 'photo':
        return Icons.photo;
      case 'drawing':
        return Icons.brush;
      case 'video':
        return Icons.video_camera_back;
      case 'file':
        return Icons.attach_file;
      default:
        return Icons.attach_file;
    }
  }

  Widget _buildAddAttachmentButton(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attachments',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildAttachmentTypeButton(
                context,
                Icons.mic,
                'Voice',
                Colors.orange,
                () => _addVoiceAttachment(context),
              ),
              _buildAttachmentTypeButton(
                context,
                Icons.camera_alt,
                'Camera',
                Colors.green,
                () => _addCameraAttachment(context),
              ),
              _buildAttachmentTypeButton(
                context,
                Icons.photo,
                'Photo',
                Colors.blue,
                () => _addPhotoAttachment(context),
              ),
              _buildAttachmentTypeButton(
                context,
                Icons.video_camera_back,
                'Video',
                Colors.red,
                () => _addVideoAttachment(context),
              ),
              _buildAttachmentTypeButton(
                context,
                Icons.attach_file,
                'File',
                Colors.indigo,
                () => _addFileAttachment(context),
              ),
              _buildAttachmentTypeButton(
                context,
                Icons.brush,
                'Drawing',
                Colors.purple,
                () => _addDrawingAttachment(context),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 0.2, delay: 400.ms, duration: 400.ms).fadeIn();
  }

  Widget _buildAttachmentTypeButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Attachment methods
  void _addVoiceAttachment(BuildContext context) async {
    try {
      final recordingPath = await showVoiceRecordingBottomSheet(context);
      if (recordingPath != null) {
        setState(() {
          _attachmentPath = recordingPath;
          _noteType = 'voice';
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      _showErrorSnackBar(context, 'Error adding voice recording: $e');
    }
  }

  void _addCameraAttachment(BuildContext context) async {
    try {
      final imagePath = await _takePicture(context);
      if (imagePath != null) {
        setState(() {
          _attachmentPath = imagePath;
          _noteType = 'camera';
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      _showErrorSnackBar(context, 'Error taking photo: $e');
    }
  }

  void _addPhotoAttachment(BuildContext context) async {
    try {
      final imagePath = await _pickImage(context);
      if (imagePath != null) {
        setState(() {
          _attachmentPath = imagePath;
          _noteType = 'photo';
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      _showErrorSnackBar(context, 'Error selecting photo: $e');
    }
  }

  void _addVideoAttachment(BuildContext context) async {
    try {
      final videoPath = await _recordVideo(context);
      if (videoPath != null) {
        setState(() {
          _attachmentPath = videoPath;
          _noteType = 'video';
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      _showErrorSnackBar(context, 'Error adding video: $e');
    }
  }

  void _addFileAttachment(BuildContext context) async {
    try {
      final filePath = await _pickFile(context);
      if (filePath != null) {
        setState(() {
          _attachmentPath = filePath;
          _noteType = 'file';
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      _showErrorSnackBar(context, 'Error attaching file: $e');
    }
  }

  void _addDrawingAttachment(BuildContext context) {
    setState(() {
      _noteType = 'drawing';
      _hasUnsavedChanges = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Drawing mode activated (simulated)')),
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Placeholder methods - these would use the same implementations as in SimpleAddNoteFAB
  Future<String?> _takePicture(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📸 Camera opened (simulated)')),
    );
    await Future.delayed(const Duration(seconds: 1));
    return 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  Future<String?> _pickImage(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🖼️ Photo gallery opened (simulated)')),
    );
    await Future.delayed(const Duration(seconds: 1));
    return 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  Future<String?> _recordVideo(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🎥 Video recording (simulated)')),
    );
    await Future.delayed(const Duration(seconds: 1));
    return 'video_${DateTime.now().millisecondsSinceEpoch}.mp4';
  }

  Future<String?> _pickFile(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📎 File picker opened (simulated)')),
    );
    await Future.delayed(const Duration(seconds: 1));
    return 'file_${DateTime.now().millisecondsSinceEpoch}';
  }

  Widget _buildOptionsSection(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Options',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Reminder Option
          _buildOptionTile(
            context,
            theme,
            Icons.schedule,
            'Set Reminder',
            _reminderDateTime != null
                ? 'Reminder: ${_formatDateTime(_reminderDateTime!)}'
                : 'No reminder set',
            () => _showDateTimePicker(context),
            trailing: _reminderDateTime != null
                ? IconButton(
                    icon: Icon(Icons.clear, size: 20),
                    onPressed: () {
                      setState(() {
                        _reminderDateTime = null;
                        _hasUnsavedChanges = true;
                      });
                    },
                  )
                : null,
          ),

          const Divider(height: 24),

          // Category Option
          _buildOptionTile(
            context,
            theme,
            Icons.category,
            'Category',
            _category.isNotEmpty ? _category : 'No category',
            () => _showCategoryPicker(context),
          ),

          const Divider(height: 24),

          // Protection Option
          _buildOptionTile(
            context,
            theme,
            Icons.lock,
            'Protect Note',
            'Require PIN to view this note',
            () {
              setState(() {
                _isProtected = !_isProtected;
                _hasUnsavedChanges = true;
              });
            },
            trailing: Switch.adaptive(
              value: _isProtected,
              onChanged: (value) {
                setState(() {
                  _isProtected = value;
                  _hasUnsavedChanges = true;
                });
              },
              activeColor: theme.primaryColor,
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, delay: 400.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildOptionTile(
    BuildContext context,
    ThemeData theme,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: theme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        // Save Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed:
                _titleController.text.trim().isNotEmpty ? _saveNote : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              shadowColor: _selectedColor.withOpacity(0.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.save, size: 24),
                const SizedBox(width: 8),
                Text(
                  widget.note != null ? 'Update Note' : 'Save Note',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Cancel Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: TextButton(
            onPressed: () => _handleBackButton(),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.outline,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
      ],
    ).animate().slideY(begin: 0.5, delay: 500.ms, duration: 500.ms).fadeIn();
  }

  Future<void> _showEmojiPicker(BuildContext context) async {
    final emoji = await showEmojiPickerBottomSheet(
      context,
      currentEmoji: _selectedEmoji,
    );

    if (emoji != null) {
      setState(() {
        _selectedEmoji = emoji;
        _hasUnsavedChanges = true;
      });
    }
  }

  Future<void> _showDateTimePicker(BuildContext context) async {
    // Pick date first
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      // Then pick time
      final time = await showTimePicker(
        context: context,
        initialTime:
            TimeOfDay.fromDateTime(_reminderDateTime ?? DateTime.now()),
      );

      if (time != null) {
        final result = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        setState(() {
          _reminderDateTime = result;
          _hasUnsavedChanges = true;
        });
      }
    }
  }

  Future<void> _showCategoryPicker(BuildContext context) async {
    final categories = [
      'Personal',
      'Work',
      'Study',
      'Ideas',
      'Shopping',
      'Health'
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        child: GlassmorphicContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Category',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              ...categories.map((category) => ListTile(
                    title: Text(category),
                    onTap: () => Navigator.pop(context, category),
                    selected: _category == category,
                  )),
              ListTile(
                title: const Text('No Category'),
                onTap: () => Navigator.pop(context, ''),
                selected: _category.isEmpty,
              ),
            ],
          ),
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _category = selected;
        _hasUnsavedChanges = true;
      });
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title for your note')),
      );
      return;
    }

    final notesProvider =
        Provider.of<WorkingNotesProvider>(context, listen: false);
    final now = DateTime.now();

    final note = Note(
      id: widget.note?.id,
      title: title,
      content: content,
      color: _selectedColor,
      categoryId: _category,
      reminderAt: _reminderDateTime,
      isPinned: _isPinned,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.note != null) {
        await notesProvider.updateNote(note);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Note updated successfully!'),
            backgroundColor: _selectedColor,
          ),
        );
      } else {
        await notesProvider.addNote(note);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Note saved successfully!'),
            backgroundColor: _selectedColor,
          ),
        );
      }

      setState(() {
        _hasUnsavedChanges = false;
      });

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleBackButton() async {
    if (_hasUnsavedChanges) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsaved Changes'),
          content: const Text(
              'You have unsaved changes. Do you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Discard'),
            ),
          ],
        ),
      );

      if (shouldDiscard == true) {
        Navigator.pop(context);
      }
    } else {
      Navigator.pop(context);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }
}
