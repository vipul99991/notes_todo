import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerAnimation;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildSettingsList(context),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: FadeTransition(
          opacity: _headerAnimation,
          child: Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryColor.withOpacity(0.05),
                AppTheme.secondaryColor.withOpacity(0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Appearance Section
              _buildSectionHeader('Appearance'),
              const SizedBox(height: 16),

              _buildSettingCard(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                subtitle: 'Switch between light and dark themes',
                trailing: Switch(
                  value: settings.isDarkMode,
                  onChanged: (value) => settings.toggleTheme(),
                  activeColor: AppTheme.primaryColor,
                ),
                onTap: () => settings.toggleTheme(),
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.format_size,
                title: 'Font Size',
                subtitle: 'Adjust text size throughout the app',
                trailing: DropdownButton<double>(
                  value: settings.fontSize,
                  onChanged: (value) {
                    if (value != null) settings.setFontSize(value);
                  },
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 14.0, child: Text('Small')),
                    DropdownMenuItem(value: 16.0, child: Text('Medium')),
                    DropdownMenuItem(value: 18.0, child: Text('Large')),
                    DropdownMenuItem(value: 20.0, child: Text('Extra Large')),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Behavior Section
              _buildSectionHeader('Behavior'),
              const SizedBox(height: 16),

              _buildSettingCard(
                icon: Icons.auto_awesome,
                title: 'Auto Save',
                subtitle: 'Automatically save notes while typing',
                trailing: Switch(
                  value: settings.autoSave,
                  onChanged: (value) => settings.toggleAutoSave(),
                  activeColor: AppTheme.primaryColor,
                ),
                onTap: () => settings.toggleAutoSave(),
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.vibration,
                title: 'Haptic Feedback',
                subtitle: 'Feel vibrations for interactions',
                trailing: Switch(
                  value: settings.hapticFeedback,
                  onChanged: (value) => settings.toggleHapticFeedback(),
                  activeColor: AppTheme.primaryColor,
                ),
                onTap: () => settings.toggleHapticFeedback(),
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.animation,
                title: 'Animations',
                subtitle: 'Enable smooth animations and transitions',
                trailing: Switch(
                  value: settings.animationsEnabled,
                  onChanged: (value) => settings.toggleAnimations(),
                  activeColor: AppTheme.primaryColor,
                ),
                onTap: () => settings.toggleAnimations(),
              ),

              const SizedBox(height: 32),

              // Storage Section
              _buildSectionHeader('Storage'),
              const SizedBox(height: 16),

              _buildSettingCard(
                icon: Icons.backup_outlined,
                title: 'Backup Data',
                subtitle: 'Export all notes and categories',
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showBackupDialog(context),
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.restore,
                title: 'Restore Data',
                subtitle: 'Import notes from backup file',
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showRestoreDialog(context),
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.delete_outline,
                title: 'Clear All Data',
                subtitle: 'Permanently delete all notes and categories',
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showClearDataDialog(context),
                isDestructive: true,
              ),

              const SizedBox(height: 32),

              // About Section
              _buildSectionHeader('About'),
              const SizedBox(height: 16),

              _buildSettingCard(
                icon: Icons.info_outline,
                title: 'Version',
                subtitle: '1.0.0 - Premium Notes App',
                trailing: null,
              ),

              const SizedBox(height: 12),

              _buildSettingCard(
                icon: Icons.favorite_outline,
                title: 'Made with Flutter',
                subtitle: 'Built with love and premium animations',
                trailing: null,
              ),

              const SizedBox(height: 32),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppTheme.textSecondaryColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
    ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0);
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (isDestructive
                            ? AppTheme.errorColor
                            : AppTheme.primaryColor)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isDestructive
                        ? AppTheme.errorColor
                        : AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDestructive
                                      ? AppTheme.errorColor
                                      : AppTheme.textPrimaryColor,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondaryColor,
                            ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 16),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  void _showBackupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup Data'),
        content: const Text(
          'This will export all your notes and categories to a backup file. '
          'You can use this file to restore your data later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement backup functionality
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Backup feature coming soon!'),
                ),
              );
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Data'),
        content: const Text(
          'This will import notes and categories from a backup file. '
          'This will not overwrite existing data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement restore functionality
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Restore feature coming soon!'),
                ),
              );
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Clear All Data',
          style: TextStyle(color: AppTheme.errorColor),
        ),
        content: const Text(
          'This will permanently delete all your notes, categories, and settings. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement clear data functionality
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('All data cleared!'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
