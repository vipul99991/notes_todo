import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'glassmorphic_widgets.dart';

class CalendarDateTimePicker extends StatefulWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final Function(DateTime?) onDateChanged;
  final Function(TimeOfDay?) onTimeChanged;
  final bool showTime;
  final String title;

  const CalendarDateTimePicker({
    super.key,
    this.selectedDate,
    this.selectedTime,
    required this.onDateChanged,
    required this.onTimeChanged,
    this.showTime = true,
    this.title = 'Select Date & Time',
  });

  @override
  State<CalendarDateTimePicker> createState() => _CalendarDateTimePickerState();
}

class _CalendarDateTimePickerState extends State<CalendarDateTimePicker> {
  DateTime? _selectedDay;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.selectedDate;
    _selectedTime = widget.selectedTime;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassmorphicContainer(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            widget.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ).animate().slideY(begin: -0.2, duration: 400.ms).fadeIn(),

          const SizedBox(height: 16),

          // Date Selection
          GlassmorphicContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Date',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                          Icons.calendar_today,
                          color: theme.primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedDay != null
                                ? _formatDate(_selectedDay!)
                                : 'Select Date',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _selectedDay != null
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurface
                                      .withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_selectedDay != null)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedDay = null;
                              });
                              widget.onDateChanged(null);
                            },
                            icon: Icon(
                              Icons.clear,
                              color: theme.colorScheme.error,
                              size: 18,
                            ),
                            tooltip: 'Clear Date',
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .scale(delay: 200.ms, duration: 500.ms, curve: Curves.elasticOut),

          if (widget.showTime) ...[
            const SizedBox(height: 16),

            // Time picker
            GlassmorphicContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Time',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTime(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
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
                                  Icons.access_time,
                                  color: theme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedTime?.format(context) ??
                                      'Select Time',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: _selectedTime != null
                                        ? theme.colorScheme.onSurface
                                        : theme.colorScheme.onSurface
                                            .withOpacity(0.6),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_selectedTime != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _selectedTime = null;
                            });
                            widget.onTimeChanged(null);
                          },
                          icon: Icon(
                            Icons.clear,
                            color: theme.colorScheme.error,
                          ),
                          tooltip: 'Clear Time',
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            )
                .animate()
                .slideX(begin: 0.3, delay: 400.ms, duration: 600.ms)
                .fadeIn(),
          ],

          const SizedBox(height: 16),

          // Quick actions
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickActionChip(
              context,
              'Today',
              Icons.today,
              () => _setQuickDate(DateTime.now()),
            ),
            _buildQuickActionChip(
              context,
              'Tomorrow',
              Icons.calendar_view_day,
              () => _setQuickDate(DateTime.now().add(const Duration(days: 1))),
            ),
            _buildQuickActionChip(
              context,
              'Next Week',
              Icons.date_range,
              () => _setQuickDate(DateTime.now().add(const Duration(days: 7))),
            ),
            _buildQuickActionChip(
              context,
              'Clear',
              Icons.clear,
              () => _clearDateTime(),
            ),
          ],
        ),
      ],
    ).animate().slideY(begin: 0.3, delay: 600.ms, duration: 600.ms).fadeIn();
  }

  Widget _buildQuickActionChip(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.primaryColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: theme.primaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).colorScheme.surface,
              dialBackgroundColor:
                  Theme.of(context).primaryColor.withOpacity(0.1),
              dialHandColor: Theme.of(context).primaryColor,
              dialTextColor: Theme.of(context).colorScheme.onSurface,
              entryModeIconColor: Theme.of(context).primaryColor,
              hourMinuteColor: Theme.of(context).primaryColor.withOpacity(0.1),
              hourMinuteTextColor: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
      widget.onTimeChanged(time);
    }
  }

  void _setQuickDate(DateTime date) {
    setState(() {
      _selectedDay = date;
    });
    widget.onDateChanged(date);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDay ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Theme.of(context).colorScheme.surface,
              headerBackgroundColor: Theme.of(context).primaryColor,
              headerForegroundColor: Colors.white,
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Theme.of(context).primaryColor;
                }
                return null;
              }),
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return Theme.of(context).colorScheme.onSurface;
              }),
              todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                return Theme.of(context).primaryColor.withOpacity(0.3);
              }),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        _selectedDay = date;
      });
      widget.onDateChanged(date);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _clearDateTime() {
    setState(() {
      _selectedDay = null;
      _selectedTime = null;
    });
    widget.onDateChanged(null);
    widget.onTimeChanged(null);
  }
}

// Helper function to show calendar picker in a dialog
Future<Map<String, dynamic>?> showCalendarDialog(
  BuildContext context, {
  DateTime? selectedDate,
  TimeOfDay? selectedTime,
  bool showTime = true,
  String title = 'Select Date & Time',
}) {
  DateTime? newDate = selectedDate;
  TimeOfDay? newTime = selectedTime;

  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: CalendarDateTimePicker(
          selectedDate: selectedDate,
          selectedTime: selectedTime,
          showTime: showTime,
          title: title,
          onDateChanged: (date) => newDate = date,
          onTimeChanged: (time) => newTime = time,
        ),
      ),
    ),
  ).then((value) => {
        'date': newDate,
        'time': newTime,
      });
}
