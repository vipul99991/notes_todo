import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final bool isListView;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    this.isListView = false,
    required this.onTap,
    required this.onPin,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: note.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              _buildTitle(context),
              const SizedBox(height: 8),
              _buildContent(context),
              if (!isListView) ...[
                const Spacer(),
                _buildFooter(context),
              ] else ...[
                const SizedBox(height: 12),
                _buildFooter(context),
              ],
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1))
        .slideY(begin: 0.1, end: 0);
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                note.typeIcon,
                size: 12,
                color: Colors.black.withOpacity(0.7),
              ),
              const SizedBox(width: 4),
              Text(
                note.type.name.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.black.withOpacity(0.7),
                    ),
              ),
            ],
          ),
        ),
        const Spacer(),
        if (note.isPinned)
          Icon(
            Icons.push_pin,
            size: 16,
            color: Colors.black.withOpacity(0.6),
          )
              .animate()
              .scale(delay: 100.ms, duration: 200.ms)
              .then()
              .shake(hz: 2),
        if (note.isFavorite) ...[
          if (note.isPinned) const SizedBox(width: 4),
          Icon(
            Icons.favorite,
            size: 16,
            color: AppTheme.errorColor.withOpacity(0.8),
          )
              .animate()
              .scale(delay: 150.ms, duration: 200.ms)
              .then()
              .shake(hz: 2),
        ],
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 18,
            color: Colors.black.withOpacity(0.6),
          ),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'pin',
              child: Row(
                children: [
                  Icon(
                      note.isPinned ? Icons.push_pin_outlined : Icons.push_pin),
                  const SizedBox(width: 12),
                  Text(note.isPinned ? 'Unpin' : 'Pin'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'favorite',
              child: Row(
                children: [
                  Icon(
                      note.isFavorite ? Icons.favorite : Icons.favorite_border),
                  const SizedBox(width: 12),
                  Text(note.isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 12),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      note.title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.black.withOpacity(0.9),
          ),
      maxLines: isListView ? 1 : 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildContent(BuildContext context) {
    return Text(
      note.content,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.black.withOpacity(0.7),
            height: 1.4,
          ),
      maxLines: isListView ? 2 : 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        if (note.priority != Priority.low) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: note.priorityColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              note.priorityText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: note.priorityColor,
                  ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (note.tags.isNotEmpty) ...[
          Icon(
            Icons.local_offer,
            size: 12,
            color: Colors.black.withOpacity(0.5),
          ),
          const SizedBox(width: 4),
          Text(
            note.tags.length.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color: Colors.black.withOpacity(0.5),
                ),
          ),
          const SizedBox(width: 8),
        ],
        const Spacer(),
        Text(
          note.formattedCreatedDate,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10,
                color: Colors.black.withOpacity(0.5),
              ),
        ),
      ],
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'pin':
        onPin();
        break;
      case 'favorite':
        onFavorite();
        break;
      case 'delete':
        onDelete();
        break;
    }
  }
}
