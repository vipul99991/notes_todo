import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import 'glassmorphic_widgets.dart';

class PremiumNoteCard extends StatefulWidget {
  final Note note;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool isGridView;

  const PremiumNoteCard({
    super.key,
    required this.note,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.isGridView = true,
  });

  @override
  State<PremiumNoteCard> createState() => _PremiumNoteCardState();
}

class _PremiumNoteCardState extends State<PremiumNoteCard>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  late Animation<double> _pulseAnimation;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.note.isFavorite || widget.note.isPinned) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PremiumNoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isImportant = widget.note.isFavorite || widget.note.isPinned;
    final wasImportant = oldWidget.note.isFavorite || oldWidget.note.isPinned;

    if (isImportant && !wasImportant) {
      _pulseController.repeat(reverse: true);
    } else if (!isImportant && wasImportant) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  void _onHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });

    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  Color _getCategoryColor() {
    if (widget.note.categoryId.isEmpty) {
      return AppTheme.primaryColor;
    }

    // Use the note's color or derive from categoryId
    return widget.note.color;
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();
    final cardHeight = widget.isGridView ? 200.0 : 120.0;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: AnimatedBuilder(
            animation: (widget.note.isFavorite || widget.note.isPinned)
                ? _pulseAnimation
                : _hoverController,
            builder: (context, child) {
              final pulseScale =
                  (widget.note.isFavorite || widget.note.isPinned)
                      ? _pulseAnimation.value
                      : 1.0;

              return Transform.scale(
                scale: pulseScale,
                child: MouseRegion(
                  onEnter: (_) => _onHover(true),
                  onExit: (_) => _onHover(false),
                  child: GlassmorphicCard(
                    onTap: widget.onTap,
                    margin: const EdgeInsets.all(8),
                    borderRadius: 20,
                    isSelected: widget.isSelected,
                    selectedColor: categoryColor,
                    child: Container(
                      height: cardHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: widget.isSelected || _isHovered
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  categoryColor.withOpacity(0.1),
                                  categoryColor.withOpacity(0.05),
                                ],
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with category and actions
                          _buildHeader(context, categoryColor),

                          // Title
                          if (widget.note.title.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildTitle(context),
                          ],

                          // Content preview
                          const SizedBox(height: 8),
                          Expanded(child: _buildContent(context)),

                          // Footer with date and priority
                          _buildFooter(context, categoryColor),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildHeader(BuildContext context, Color categoryColor) {
    final theme = Theme.of(context);

    return Row(
      children: [
        // Category chip
        if (widget.note.categoryId.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: categoryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: categoryColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: categoryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  widget.note.categoryId,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: categoryColor,
                  ),
                ),
              ],
            ),
          ).animate().scale(delay: 100.ms, duration: 300.ms),

        const Spacer(),

        // Important indicator
        if (widget.note.isFavorite || widget.note.isPinned)
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.star_rounded,
              size: 16,
              color: Colors.amber,
            ),
          ).animate().scale(delay: 200.ms, duration: 300.ms).shimmer(
            delay: 500.ms,
            duration: 2000.ms,
            colors: [Colors.amber, Colors.orange],
          ),

        // Reminder indicator
        if (widget.note.reminderAt != null)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.notifications_active_rounded,
              size: 16,
              color: theme.primaryColor,
            ),
          ).animate().scale(delay: 300.ms, duration: 300.ms),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        widget.note.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
        maxLines: widget.isGridView ? 2 : 1,
        overflow: TextOverflow.ellipsis,
      ),
    ).animate().fadeIn(delay: 150.ms, duration: 300.ms);
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.note.content.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          'No content',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.5),
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        widget.note.content,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withOpacity(0.8),
          height: 1.4,
        ),
        maxLines: widget.isGridView ? 4 : 2,
        overflow: TextOverflow.ellipsis,
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 300.ms);
  }

  Widget _buildFooter(BuildContext context, Color categoryColor) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final createdDate = widget.note.createdAt;
    final isToday = createdDate.year == now.year &&
        createdDate.month == now.month &&
        createdDate.day == now.day;

    final dateText = isToday
        ? 'Today ${TimeOfDay.fromDateTime(createdDate).format(context)}'
        : '${createdDate.day}/${createdDate.month}/${createdDate.year}';

    return Container(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          // Date
          Expanded(
            child: Text(
              dateText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
          ),

          // Priority indicator
          if (widget.note.priority != Priority.medium)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: widget.note.priority.color,
                shape: BoxShape.circle,
              ),
            ).animate().scale(delay: 250.ms, duration: 300.ms),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 300.ms);
  }
}

class ShimmerNoteCard extends StatelessWidget {
  final bool isGridView;

  const ShimmerNoteCard({
    super.key,
    this.isGridView = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardHeight = isGridView ? 200.0 : 120.0;

    return Container(
      margin: const EdgeInsets.all(8),
      child: Shimmer.fromColors(
        baseColor: theme.colorScheme.surface,
        highlightColor: theme.colorScheme.onSurface.withOpacity(0.1),
        child: GlassmorphicContainer(
          height: cardHeight,
          borderRadius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header shimmer
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Title shimmer
              Container(
                width: double.infinity,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(height: 12),

              // Content shimmer
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity * 0.8,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity * 0.6,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),

              // Footer shimmer
              Container(
                width: 100,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
