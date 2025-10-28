import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class TypeSelector extends StatelessWidget {
  final NoteType selectedType;
  final Function(NoteType) onChanged;

  const TypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<NoteType>(
          value: selectedType,
          isExpanded: true,
          onChanged: (type) {
            if (type != null) {
              onChanged(type);
            }
          },
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppTheme.textSecondaryColor,
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
          items: NoteType.values.map((type) {
            return DropdownMenuItem<NoteType>(
              value: type,
              child: Row(
                children: [
                  Icon(
                    _getTypeIcon(type),
                    size: 16,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(_getTypeText(type)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95));
  }

  IconData _getTypeIcon(NoteType type) {
    switch (type) {
      case NoteType.text:
        return Icons.notes;
      case NoteType.todo:
        return Icons.check_box;
      case NoteType.checklist:
        return Icons.checklist;
      case NoteType.voice:
        return Icons.mic;
      case NoteType.image:
        return Icons.image;
      case NoteType.sketch:
        return Icons.brush;
    }
  }

  String _getTypeText(NoteType type) {
    switch (type) {
      case NoteType.text:
        return 'Text Note';
      case NoteType.todo:
        return 'Todo';
      case NoteType.checklist:
        return 'Checklist';
      case NoteType.voice:
        return 'Voice Note';
      case NoteType.image:
        return 'Image Note';
      case NoteType.sketch:
        return 'Sketch';
    }
  }
}
