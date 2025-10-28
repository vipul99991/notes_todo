import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'glassmorphic_widgets.dart';

class EmojiPicker extends StatefulWidget {
  final String? selectedEmoji;
  final Function(String) onEmojiSelected;
  final VoidCallback? onClose;

  const EmojiPicker({
    super.key,
    this.selectedEmoji,
    required this.onEmojiSelected,
    this.onClose,
  });

  @override
  State<EmojiPicker> createState() => _EmojiPickerState();
}

class _EmojiPickerState extends State<EmojiPicker> {
  String _selectedCategory = 'Recently Used';

  // Comprehensive emoji categories with popular emojis
  final Map<String, List<String>> _emojiCategories = {
    'Recently Used': ['📝', '📋', '💡', '⭐', '❤️', '🔥', '⚡'],
    'Smileys': [
      '😀',
      '😃',
      '😄',
      '😁',
      '😆',
      '😅',
      '😂',
      '🤣',
      '😊',
      '😇',
      '🙂',
      '🙃',
      '😉',
      '😌',
      '😍',
      '🥰',
      '😘',
      '😗',
      '😙',
      '😚',
      '😋',
      '😛',
      '😝',
      '😜',
      '🤪',
      '🤨',
      '🧐',
      '🤓',
      '😎',
      '🤩'
    ],
    'Work & Study': [
      '📝',
      '📚',
      '📖',
      '📓',
      '📔',
      '📒',
      '📕',
      '📗',
      '📘',
      '📙',
      '💼',
      '📊',
      '📈',
      '📉',
      '💻',
      '⌨️',
      '🖥️',
      '🖨️',
      '📱',
      '🔍',
      '💡',
      '🧠',
      '🎯',
      '📌',
      '📍',
      '✅',
      '❌',
      '⚠️',
      '🔴',
      '🟡'
    ],
    'Categories': [
      '🏠',
      '🏢',
      '🏫',
      '🏥',
      '🛒',
      '🍽️',
      '🎵',
      '🎬',
      '📷',
      '🎨',
      '✈️',
      '🚗',
      '🚲',
      '🏃',
      '💪',
      '❤️',
      '💰',
      '🎉',
      '🎁',
      '⭐',
      '🔥',
      '⚡',
      '🌟',
      '💎',
      '🏆',
      '🎖️',
      '🏅',
      '👑',
      '🎭',
      '🎪'
    ],
    'Colors': [
      '🔴',
      '🟠',
      '🟡',
      '🟢',
      '🔵',
      '🟣',
      '🟤',
      '⚫',
      '⚪',
      '🔘',
      '🟥',
      '🟧',
      '🟨',
      '🟩',
      '🟦',
      '🟪',
      '🟫',
      '⬛',
      '⬜',
      '◾',
      '💙',
      '💚',
      '💛',
      '🧡',
      '💜',
      '🤍',
      '🖤',
      '🤎',
      '💗',
      '💖'
    ],
    'Objects': [
      '📱',
      '💻',
      '⌚',
      '📷',
      '📹',
      '📞',
      '☎️',
      '📟',
      '📠',
      '📺',
      '🎵',
      '🔊',
      '📢',
      '🔔',
      '⏰',
      '🕰️',
      '⏲️',
      '⏱️',
      '🗓️',
      '📅',
      '🔑',
      '🗝️',
      '🔐',
      '🔒',
      '🔓',
      '🛡️',
      '⚔️',
      '🔫',
      '🏹',
      '🛠️'
    ],
    'Nature': [
      '🌟',
      '⭐',
      '🌙',
      '☀️',
      '⚡',
      '🔥',
      '💧',
      '❄️',
      '☁️',
      '🌈',
      '🌸',
      '🌺',
      '🌻',
      '🌹',
      '🌷',
      '🌼',
      '🌿',
      '🍀',
      '🌱',
      '🌳',
      '🐝',
      '🦋',
      '🐛',
      '🐞',
      '🕷️',
      '🐢',
      '🐠',
      '🐟',
      '🐡',
      '🦄'
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassmorphicContainer(
      width: double.infinity,
      height: 400,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Choose Emoji',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.onClose != null)
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
            ],
          ).animate().slideY(begin: -0.2, duration: 400.ms).fadeIn(),

          const SizedBox(height: 16),

          // Category tabs
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _emojiCategories.keys.map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: AnimatedContainer(
                      duration: AppTheme.fastAnimation,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.primaryColor.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? theme.primaryColor
                              : theme.colorScheme.outline.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        category,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? theme.primaryColor
                              : theme.colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          )
              .animate()
              .slideX(begin: -0.3, delay: 200.ms, duration: 500.ms)
              .fadeIn(),

          const SizedBox(height: 16),

          // Emoji Grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: _emojiCategories[_selectedCategory]?.length ?? 0,
              itemBuilder: (context, index) {
                final emoji = _emojiCategories[_selectedCategory]![index];
                final isSelected = widget.selectedEmoji == emoji;

                return GestureDetector(
                  onTap: () => widget.onEmojiSelected(emoji),
                  child: AnimatedContainer(
                    duration: AppTheme.fastAnimation,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.primaryColor.withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: theme.primaryColor, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(
                      delay: (index * 20).ms,
                      duration: 300.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function to show emoji picker in a dialog
Future<String?> showEmojiPickerDialog(BuildContext context,
    {String? currentEmoji}) {
  return showDialog<String>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
        child: EmojiPicker(
          selectedEmoji: currentEmoji,
          onEmojiSelected: (emoji) {
            Navigator.of(context).pop(emoji);
          },
          onClose: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    ),
  );
}

// Helper function to show emoji picker in a bottom sheet
Future<String?> showEmojiPickerBottomSheet(BuildContext context,
    {String? currentEmoji}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height * 0.6,
      margin: const EdgeInsets.all(16),
      child: EmojiPicker(
        selectedEmoji: currentEmoji,
        onEmojiSelected: (emoji) {
          Navigator.of(context).pop(emoji);
        },
        onClose: () {
          Navigator.of(context).pop();
        },
      ),
    ),
  );
}
