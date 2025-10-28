import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_widgets.dart';

class PremiumSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onMicPressed;
  final String hintText;
  final bool showMicButton;
  final List<String> suggestions;

  const PremiumSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.onMicPressed,
    this.hintText = 'Search notes...',
    this.showMicButton = false,
    this.suggestions = const [],
  });

  @override
  State<PremiumSearchBar> createState() => _PremiumSearchBarState();
}

class _PremiumSearchBarState extends State<PremiumSearchBar>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _micController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<Color?> _colorAnimation;

  bool _hasFocus = false;
  bool _showSuggestions = false;
  List<String> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _micController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _micController,
      curve: Curves.elasticOut,
    ));

    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorAnimation = ColorTween(
      begin: Colors.grey.withOpacity(0.3),
      end: Theme.of(context).primaryColor.withOpacity(0.3),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _micController.dispose();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text;
    widget.onChanged(text);

    if (text.isNotEmpty && widget.suggestions.isNotEmpty) {
      setState(() {
        _filteredSuggestions = widget.suggestions
            .where((suggestion) =>
                suggestion.toLowerCase().contains(text.toLowerCase()))
            .take(5)
            .toList();
        _showSuggestions = _filteredSuggestions.isNotEmpty;
      });
    } else {
      setState(() {
        _showSuggestions = false;
        _filteredSuggestions = [];
      });
    }
  }

  void _onFocusChanged(bool hasFocus) {
    setState(() {
      _hasFocus = hasFocus;
    });

    if (hasFocus) {
      _animationController.forward();
    } else {
      _animationController.reverse();
      setState(() {
        _showSuggestions = false;
      });
    }
  }

  void _onSuggestionTapped(String suggestion) {
    widget.controller.text = suggestion;
    setState(() {
      _showSuggestions = false;
    });
    widget.onChanged(suggestion);
  }

  void _onMicPressed() {
    _micController.forward().then((_) {
      _micController.reverse();
    });
    widget.onMicPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedBuilder(
                animation: _colorAnimation,
                builder: (context, child) {
                  return GlassmorphicContainer(
                    borderRadius: 25,
                    border: Border.all(
                      color:
                          _colorAnimation.value ?? Colors.grey.withOpacity(0.3),
                      width: 1.5,
                    ),
                    child: Container(
                      height: 50,
                      child: Focus(
                        onFocusChange: _onFocusChanged,
                        child: TextField(
                          controller: widget.controller,
                          decoration: InputDecoration(
                            hintText: widget.hintText,
                            hintStyle: TextStyle(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 16,
                            ),
                            prefixIcon: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.search,
                                color: _hasFocus
                                    ? theme.primaryColor
                                    : theme.colorScheme.onSurface
                                        .withOpacity(0.6),
                              ),
                            ).animate().scale(duration: 200.ms),
                            suffixIcon: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: widget.showMicButton ? 96 : 48,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.controller.text.isNotEmpty)
                                    IconButton(
                                      icon: Icon(
                                        Icons.clear,
                                        color: theme.colorScheme.onSurface
                                            .withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        widget.controller.clear();
                                        widget.onClear?.call();
                                      },
                                    )
                                        .animate()
                                        .scale(duration: 200.ms)
                                        .fadeIn(),
                                  if (widget.showMicButton)
                                    AnimatedBuilder(
                                      animation: _rotationAnimation,
                                      builder: (context, child) {
                                        return Transform.scale(
                                          scale: 1.0 +
                                              (_rotationAnimation.value * 0.2),
                                          child: IconButton(
                                            icon: Icon(
                                              Icons.mic,
                                              color: theme.primaryColor,
                                            ),
                                            onPressed: _onMicPressed,
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),

        // Suggestions dropdown
        if (_showSuggestions && _filteredSuggestions.isNotEmpty)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(top: 8),
            child: GlassmorphicContainer(
              borderRadius: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _filteredSuggestions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final suggestion = entry.value;

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _onSuggestionTapped(suggestion),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      width: double.infinity,
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            size: 18,
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              suggestion,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.north_west,
                            size: 16,
                            color: theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .slideX(
                        begin: 0.2,
                        delay: (index * 50).ms,
                        duration: 200.ms,
                      )
                      .fadeIn(delay: (index * 50).ms, duration: 200.ms);
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}

class AnimatedSearchButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isExpanded;
  final String hintText;

  const AnimatedSearchButton({
    super.key,
    required this.onPressed,
    this.isExpanded = false,
    this.hintText = 'Search...',
  });

  @override
  State<AnimatedSearchButton> createState() => _AnimatedSearchButtonState();
}

class _AnimatedSearchButtonState extends State<AnimatedSearchButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _widthAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _widthAnimation = Tween<double>(
      begin: 50.0,
      end: 300.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isExpanded) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedSearchButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return GestureDetector(
          onTap: widget.onPressed,
          child: GlassmorphicContainer(
            width: _widthAnimation.value,
            height: 50,
            borderRadius: 25,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(
                    Icons.search,
                    color: theme.primaryColor,
                  ),
                ),
                if (_widthAnimation.value > 100)
                  Expanded(
                    child: Opacity(
                      opacity: _opacityAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.only(left: 12, right: 16),
                        child: Text(
                          widget.hintText,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
