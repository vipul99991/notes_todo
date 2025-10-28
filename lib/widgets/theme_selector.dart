import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/enhanced_app_theme.dart';
import 'glassmorphic_widgets.dart';

class ThemeSelector extends StatefulWidget {
  final ThemeVariant selectedVariant;
  final Function(ThemeVariant) onThemeChanged;

  const ThemeSelector({
    super.key,
    required this.selectedVariant,
    required this.onThemeChanged,
  });

  @override
  State<ThemeSelector> createState() => _ThemeSelectorState();
}

class _ThemeSelectorState extends State<ThemeSelector> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassmorphicContainer(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.palette,
                color: theme.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Choose Theme',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

          const SizedBox(height: 16),

          Text(
            'Select your preferred color theme to personalize your experience',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          )
              .animate()
              .slideX(begin: -0.3, delay: 100.ms, duration: 400.ms)
              .fadeIn(),

          const SizedBox(height: 24),

          // Theme Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.5,
            ),
            itemCount: ThemeVariant.values.length,
            itemBuilder: (context, index) {
              final variant = ThemeVariant.values[index];
              final isSelected = widget.selectedVariant == variant;
              final colors = variant.colors;

              return GestureDetector(
                onTap: () => widget.onThemeChanged(variant),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: variant.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected
                        ? Border.all(
                            color: Colors.white,
                            width: 3,
                          )
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors['primary']!.withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            variant.emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 8),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        variant.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .scale(
                    delay: (index * 50).ms,
                    duration: 300.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn();
            },
          ),

          const SizedBox(height: 24),

          // Theme Preview
          _buildThemePreview(context, widget.selectedVariant),
        ],
      ),
    );
  }

  Widget _buildThemePreview(BuildContext context, ThemeVariant variant) {
    final theme = Theme.of(context);
    final colors = variant.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: variant.primaryGradient.scale(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors['primary']!.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                variant.emoji,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${variant.name} Preview',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors['primary'],
                      ),
                    ),
                    Text(
                      'Experience the elegance of ${variant.name.toLowerCase()} theme',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Color palette preview
          Row(
            children: [
              _buildColorDot(colors['primary']!, 'Primary'),
              const SizedBox(width: 8),
              _buildColorDot(colors['secondary']!, 'Secondary'),
              const SizedBox(width: 8),
              _buildColorDot(colors['accent']!, 'Accent'),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, delay: 600.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildColorDot(Color color, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Extension to scale gradients
extension LinearGradientExtension on LinearGradient {
  LinearGradient scale(double opacity) {
    return LinearGradient(
      begin: begin,
      end: end,
      colors: colors.map((color) => color.withOpacity(opacity)).toList(),
    );
  }
}
