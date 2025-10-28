import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_widgets.dart';

class PremiumFloatingActionButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final List<FloatingActionButtonItem> items;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? tooltip;

  const PremiumFloatingActionButton({
    super.key,
    this.onPressed,
    this.items = const [],
    this.backgroundColor,
    this.foregroundColor,
    this.tooltip,
  });

  @override
  State<PremiumFloatingActionButton> createState() =>
      _PremiumFloatingActionButtonState();
}

class _PremiumFloatingActionButtonState
    extends State<PremiumFloatingActionButton> with TickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _backgroundAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.75,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    setState(() {
      _isOpen = true;
    });
    _animationController.forward();
    _backgroundController.forward();
  }

  void _close() {
    setState(() {
      _isOpen = false;
    });
    _animationController.reverse();
    _backgroundController.reverse();
  }

  void _onItemTapped(VoidCallback? onTap) {
    _close();
    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // Background overlay
        if (_isOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _close,
              child: AnimatedBuilder(
                animation: _backgroundAnimation,
                builder: (context, child) {
                  return Container(
                    color: Colors.black
                        .withOpacity(0.3 * _backgroundAnimation.value),
                  );
                },
              ),
            ),
          ),

        // Menu items
        ...widget.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final delay = index * 50;

          return AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              final offset = (index + 1) * 70.0;

              return Transform.translate(
                offset: Offset(0, -offset * _scaleAnimation.value),
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: GlassmorphicFloatingActionButton(
                    onPressed: () => _onItemTapped(item.onPressed),
                    mini: true,
                    backgroundColor:
                        item.backgroundColor ?? theme.colorScheme.secondary,
                    tooltip: item.tooltip,
                    heroTag: "premium_fab_item_$index",
                    child: Icon(
                      item.icon,
                      color:
                          item.foregroundColor ?? theme.colorScheme.onSecondary,
                    ),
                  ).animate().fadeIn(delay: delay.ms, duration: 200.ms),
                ),
              );
            },
          );
        }).toList(),

        // Main FAB
        GlassmorphicFloatingActionButton(
          onPressed: widget.items.isEmpty ? widget.onPressed : _toggle,
          backgroundColor: widget.backgroundColor ?? theme.primaryColor,
          tooltip: widget.tooltip,
          heroTag: "premium_fab_main",
          child: AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value * 2.0 * 3.14159,
                child: Icon(
                  widget.items.isEmpty
                      ? Icons.add
                      : (_isOpen ? Icons.close : Icons.add),
                  color: widget.foregroundColor ?? theme.colorScheme.onPrimary,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class FloatingActionButtonItem {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const FloatingActionButtonItem({
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });
}

class AnimatedFAB extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final String? tooltip;

  const AnimatedFAB({
    super.key,
    this.onPressed,
    required this.child,
    this.backgroundColor,
    this.tooltip,
  });

  @override
  State<AnimatedFAB> createState() => _AnimatedFABState();
}

class _AnimatedFABState extends State<AnimatedFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.backgroundColor ?? theme.primaryColor,
                      (widget.backgroundColor ?? theme.primaryColor)
                          .withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.backgroundColor ?? theme.primaryColor)
                          .withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(child: widget.child),
              ).animate().shimmer(
                duration: 2000.ms,
                colors: [
                  Colors.transparent,
                  Colors.white.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
