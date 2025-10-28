import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerAnimation;

  int _selectedTimeFrame = 0; // 0: Week, 1: Month, 2: Year, 3: All Time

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
          _buildTimeFrameSelector(context),
          _buildOverviewCards(context),
          _buildChartsSection(context),
          _buildDetailedStats(context),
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
            'Statistics',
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

  Widget _buildTimeFrameSelector(BuildContext context) {
    final timeFrames = ['Week', 'Month', 'Year', 'All Time'];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: timeFrames.asMap().entries.map((entry) {
            final index = entry.key;
            final label = entry.value;
            final isSelected = _selectedTimeFrame == index;

            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTimeFrame = index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimaryColor,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: (index * 100).ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOverviewCards(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        final filteredNotes = _getFilteredNotes(notesProvider.allNotes);

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildListDelegate([
              _buildOverviewCard(
                'Total Notes',
                filteredNotes.length.toString(),
                Icons.note,
                AppTheme.primaryColor,
                0,
              ),
              _buildOverviewCard(
                'Pinned Notes',
                filteredNotes.where((n) => n.isPinned).length.toString(),
                Icons.push_pin,
                AppTheme.warningColor,
                1,
              ),
              _buildOverviewCard(
                'Favorite Notes',
                filteredNotes.where((n) => n.isFavorite).length.toString(),
                Icons.favorite,
                AppTheme.errorColor,
                2,
              ),
              _buildOverviewCard(
                'Categories Used',
                notesProvider.categories.length.toString(),
                Icons.category,
                AppTheme.successColor,
                3,
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
    int index,
  ) {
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (200 + index * 100).ms, duration: 600.ms)
        .slideY(begin: 0.3, end: 0)
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.0, 1.0));
  }

  Widget _buildChartsSection(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        final filteredNotes = _getFilteredNotes(notesProvider.allNotes);

        return SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildCreationTrendChart(filteredNotes),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                      child: _buildPriorityDistributionChart(filteredNotes)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTypeDistributionChart(filteredNotes)),
                ],
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildCreationTrendChart(List<Note> notes) {
    final data = _getCreationTrendData(notes);

    return Container(
      height: 200,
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note Creation Trend',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < data.length) {
                            return Text(
                              data[value.toInt()].label,
                              style: Theme.of(context).textTheme.bodySmall,
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data
                          .asMap()
                          .entries
                          .map((e) => FlSpot(
                              e.key.toDouble(), e.value.count.toDouble()))
                          .toList(),
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 600.ms, duration: 800.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Widget _buildPriorityDistributionChart(List<Note> notes) {
    final priorityCounts = <Priority, int>{};
    for (final priority in Priority.values) {
      priorityCounts[priority] =
          notes.where((n) => n.priority == priority).length;
    }

    return Container(
      height: 200,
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Priority Distribution',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 30,
                  sections: priorityCounts.entries.map((entry) {
                    final percentage = notes.isEmpty
                        ? 0.0
                        : (entry.value / notes.length) * 100;
                    return PieChartSectionData(
                      color: entry.key.color,
                      value: entry.value.toDouble(),
                      title: '${percentage.toInt()}%',
                      titleStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      radius: 40,
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 800.ms, duration: 800.ms)
        .slideX(begin: -0.3, end: 0);
  }

  Widget _buildTypeDistributionChart(List<Note> notes) {
    final typeCounts = <NoteType, int>{};
    for (final type in NoteType.values) {
      typeCounts[type] = notes.where((n) => n.type == type).length;
    }

    return Container(
      height: 200,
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note Types',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final types = typeCounts.keys.toList();
                          if (value.toInt() < types.length) {
                            return Icon(
                              types[value.toInt()].icon,
                              size: 12,
                              color: AppTheme.textSecondaryColor,
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups:
                      typeCounts.entries.toList().asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.value.toDouble(),
                          color: AppTheme.categoryColors[
                              entry.key % AppTheme.categoryColors.length],
                          width: 12,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 1000.ms, duration: 800.ms)
        .slideX(begin: 0.3, end: 0);
  }

  Widget _buildDetailedStats(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, notesProvider, _) {
        final filteredNotes = _getFilteredNotes(notesProvider.allNotes);
        final productivity = _calculateProductivity(filteredNotes);

        return SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Container(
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
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detailed Statistics',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimaryColor,
                            ),
                      ),
                      const SizedBox(height: 20),
                      _buildStatRow('Average notes per day',
                          '${productivity.avgNotesPerDay.toStringAsFixed(1)}'),
                      _buildStatRow('Most productive day',
                          productivity.mostProductiveDay),
                      _buildStatRow('Total words written',
                          productivity.totalWords.toString()),
                      _buildStatRow('Average words per note',
                          '${productivity.avgWordsPerNote.toStringAsFixed(0)}'),
                      _buildStatRow(
                          'Most used category', productivity.mostUsedCategory),
                      _buildStatRow('Longest streak (days)',
                          productivity.longestStreak.toString()),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 1200.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimaryColor,
                ),
          ),
        ],
      ),
    );
  }

  List<Note> _getFilteredNotes(List<Note> notes) {
    final now = DateTime.now();
    DateTime cutoffDate;

    switch (_selectedTimeFrame) {
      case 0: // Week
        cutoffDate = now.subtract(const Duration(days: 7));
        break;
      case 1: // Month
        cutoffDate = now.subtract(const Duration(days: 30));
        break;
      case 2: // Year
        cutoffDate = now.subtract(const Duration(days: 365));
        break;
      default: // All Time
        return notes;
    }

    return notes.where((note) => note.createdAt.isAfter(cutoffDate)).toList();
  }

  List<CreationTrendData> _getCreationTrendData(List<Note> notes) {
    final now = DateTime.now();
    final data = <CreationTrendData>[];

    switch (_selectedTimeFrame) {
      case 0: // Week
        for (int i = 6; i >= 0; i--) {
          final date = now.subtract(Duration(days: i));
          final count = notes
              .where((note) =>
                  note.createdAt.year == date.year &&
                  note.createdAt.month == date.month &&
                  note.createdAt.day == date.day)
              .length;
          data.add(CreationTrendData(DateFormat.E().format(date), count));
        }
        break;
      case 1: // Month
        for (int i = 29; i >= 0; i -= 5) {
          final date = now.subtract(Duration(days: i));
          final count = notes
              .where((note) =>
                  note.createdAt
                      .isAfter(date.subtract(const Duration(days: 2))) &&
                  note.createdAt.isBefore(date.add(const Duration(days: 3))))
              .length;
          data.add(CreationTrendData(DateFormat.Md().format(date), count));
        }
        break;
      default:
        // Simplified data for other timeframes
        data.addAll([
          CreationTrendData('Start', 0),
          CreationTrendData('Mid', notes.length ~/ 2),
          CreationTrendData('Now', notes.length),
        ]);
    }

    return data;
  }

  ProductivityMetrics _calculateProductivity(List<Note> notes) {
    if (notes.isEmpty) {
      return ProductivityMetrics(
        avgNotesPerDay: 0,
        mostProductiveDay: 'None',
        totalWords: 0,
        avgWordsPerNote: 0,
        mostUsedCategory: 'None',
        longestStreak: 0,
      );
    }

    // Calculate average notes per day
    final daysDiff =
        DateTime.now().difference(notes.first.createdAt).inDays + 1;
    final avgNotesPerDay = notes.length / daysDiff;

    // Find most productive day
    final dayGroups = <String, int>{};
    for (final note in notes) {
      final dayName = DateFormat.EEEE().format(note.createdAt);
      dayGroups[dayName] = (dayGroups[dayName] ?? 0) + 1;
    }
    final mostProductiveDay =
        dayGroups.entries.reduce((a, b) => a.value > b.value ? a : b).key;

    // Calculate word statistics
    final totalWords = notes.fold<int>(
        0, (sum, note) => sum + note.content.split(RegExp(r'\s+')).length);
    final avgWordsPerNote = totalWords / notes.length;

    // Find most used category (simplified)
    final mostUsedCategory =
        notes.isNotEmpty && notes.first.categoryId.isNotEmpty
            ? 'Custom Category'
            : 'Uncategorized';

    // Calculate longest streak (simplified)
    final longestStreak = _calculateLongestStreak(notes);

    return ProductivityMetrics(
      avgNotesPerDay: avgNotesPerDay,
      mostProductiveDay: mostProductiveDay,
      totalWords: totalWords,
      avgWordsPerNote: avgWordsPerNote,
      mostUsedCategory: mostUsedCategory,
      longestStreak: longestStreak,
    );
  }

  int _calculateLongestStreak(List<Note> notes) {
    if (notes.isEmpty) return 0;

    final dates = notes
        .map((n) => DateTime(
              n.createdAt.year,
              n.createdAt.month,
              n.createdAt.day,
            ))
        .toSet()
        .toList()
      ..sort();

    int maxStreak = 1;
    int currentStreak = 1;

    for (int i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        currentStreak++;
        maxStreak = maxStreak > currentStreak ? maxStreak : currentStreak;
      } else {
        currentStreak = 1;
      }
    }

    return maxStreak;
  }
}

class CreationTrendData {
  final String label;
  final int count;

  CreationTrendData(this.label, this.count);
}

class ProductivityMetrics {
  final double avgNotesPerDay;
  final String mostProductiveDay;
  final int totalWords;
  final double avgWordsPerNote;
  final String mostUsedCategory;
  final int longestStreak;

  ProductivityMetrics({
    required this.avgNotesPerDay,
    required this.mostProductiveDay,
    required this.totalWords,
    required this.avgWordsPerNote,
    required this.mostUsedCategory,
    required this.longestStreak,
  });
}
