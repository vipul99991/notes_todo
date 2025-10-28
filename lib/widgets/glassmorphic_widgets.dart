import 'dart:ui';
import 'package:flutter/material.dart';

class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double blur;
  final double opacity;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;
  final bool isResponsive;
  final double maxWidth;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.margin,
    this.padding,
    this.borderRadius = 16.0,
    this.blur = 20.0,
    this.opacity = 0.2,
    this.color,
    this.border,
    this.boxShadow,
    this.gradient,
    this.isResponsive = true,
    this.maxWidth = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;
    final effectiveColor =
        color ?? theme.colorScheme.surface.withOpacity(opacity);

    // Responsive padding based on screen width - reduced for better fit
    EdgeInsetsGeometry responsivePadding = padding ?? const EdgeInsets.all(12);
    if (isResponsive && padding == null) {
      if (screenSize.width < 600) {
        responsivePadding = const EdgeInsets.all(8);
      } else if (screenSize.width < 900) {
        responsivePadding = const EdgeInsets.all(12);
      } else {
        responsivePadding = const EdgeInsets.all(16);
      }
    }

    // Responsive border radius
    double responsiveBorderRadius = borderRadius;
    if (isResponsive && screenSize.width < 600) {
      responsiveBorderRadius = borderRadius * 0.8;
    }

    Widget container = Container(
      width: width,
      height: height,
      margin: margin,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(responsiveBorderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: responsivePadding,
            decoration: BoxDecoration(
              color: effectiveColor,
              borderRadius: BorderRadius.circular(responsiveBorderRadius),
              border: border ??
                  Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                    width: 1.0,
                  ),
              boxShadow: boxShadow ??
                  [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
              gradient: gradient,
            ),
            child: child,
          ),
        ),
      ),
    );

    // Wrap in flexible layout if responsive
    if (isResponsive) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 0,
                maxWidth: constraints.maxWidth,
              ),
              child: container,
            ),
          );
        },
      );
    }

    return container;
  }
}

class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool isSelected;
  final Color? selectedColor;

  const GlassmorphicCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16.0,
    this.isSelected = false,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveSelectedColor = selectedColor ?? theme.primaryColor;

    return Container(
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: GlassmorphicContainer(
            padding: padding,
            borderRadius: borderRadius,
            color: isSelected ? effectiveSelectedColor.withOpacity(0.15) : null,
            border: isSelected
                ? Border.all(
                    color: effectiveSelectedColor.withOpacity(0.3),
                    width: 2.0,
                  )
                : null,
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassmorphicAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final double elevation;
  final Color? backgroundColor;
  final double blur;
  final double opacity;

  const GlassmorphicAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.elevation = 0,
    this.backgroundColor,
    this.blur = 20.0,
    this.opacity = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.surface.withOpacity(opacity);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: AppBar(
          title: titleWidget ?? (title != null ? Text(title!) : null),
          actions: actions,
          leading: leading,
          automaticallyImplyLeading: automaticallyImplyLeading,
          elevation: elevation,
          backgroundColor: effectiveBackgroundColor,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class GlassmorphicBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassmorphicBottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final double blur;
  final double opacity;

  const GlassmorphicBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.blur = 20.0,
    this.opacity = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.surface.withOpacity(opacity);
    final effectiveSelectedColor = selectedItemColor ?? theme.primaryColor;
    final effectiveUnselectedColor =
        unselectedItemColor ?? theme.colorScheme.onSurface.withOpacity(0.6);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outline.withOpacity(0.2),
                width: 0.5,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            items: items
                .map((item) => BottomNavigationBarItem(
                      icon: item.icon,
                      activeIcon: item.activeIcon ?? item.icon,
                      label: item.label,
                      tooltip: item.tooltip,
                    ))
                .toList(),
            backgroundColor: Colors.transparent,
            selectedItemColor: effectiveSelectedColor,
            unselectedItemColor: effectiveUnselectedColor,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
          ),
        ),
      ),
    );
  }
}

class GlassmorphicBottomNavItem {
  final Widget icon;
  final Widget? activeIcon;
  final String label;
  final String? tooltip;

  const GlassmorphicBottomNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.tooltip,
  });
}

class GlassmorphicFloatingActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final String? tooltip;
  final bool mini;
  final double blur;
  final double opacity;
  final Object? heroTag;

  const GlassmorphicFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.tooltip,
    this.mini = false,
    this.blur = 20.0,
    this.opacity = 0.8,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.primaryColor.withOpacity(opacity);

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: effectiveBackgroundColor,
          foregroundColor: foregroundColor,
          elevation: elevation ?? 4,
          tooltip: tooltip,
          mini: mini,
          heroTag: heroTag,
          child: child,
        ),
      ),
    );
  }
}

// Responsive Text Widget to handle overflow
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool isResponsive;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.isResponsive = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (!isResponsive) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.ellipsis,
        textAlign: textAlign,
      );
    }

    // Responsive font size
    TextStyle? responsiveStyle = style;
    if (style != null && screenWidth < 600) {
      responsiveStyle = style!.copyWith(
        fontSize: (style!.fontSize ?? 14) * 0.9,
      );
    }

    return Flexible(
      child: Text(
        text,
        style: responsiveStyle,
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}

// Responsive Row that prevents overflow
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 600) {
      // Use Column for small screens to prevent overflow
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children
            .map((child) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: child,
                ))
            .toList(),
      );
    }

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children,
    );
  }
}

// Responsive Column that handles spacing
class ResponsiveColumn extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  const ResponsiveColumn({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive spacing
    double spacing = screenWidth < 600 ? 8.0 : 16.0;

    List<Widget> spacedChildren = [];
    for (int i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);
      if (i < children.length - 1) {
        spacedChildren.add(SizedBox(height: spacing));
      }
    }

    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: spacedChildren,
    );
  }
}
