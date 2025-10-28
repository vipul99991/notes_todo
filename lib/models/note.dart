import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum NoteType {
  text,
  todo,
  checklist,
  voice,
  image,
  sketch,
}

enum Priority {
  low,
  medium,
  high,
  urgent,
}

extension NoteTypeExtension on NoteType {
  IconData get icon {
    switch (this) {
      case NoteType.text:
        return Icons.note;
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

  String get displayName {
    switch (this) {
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

extension PriorityExtension on Priority {
  Color get color {
    switch (this) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
      case Priority.urgent:
        return 'Urgent';
    }
  }
}

class Note {
  final String id;
  final String title;
  final String content;
  final NoteType type;
  final Priority priority;
  final Color color;
  final String categoryId;
  final bool isPinned;
  final bool isArchived;
  final bool isFavorite;
  final List<String> tags;
  final List<String> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? reminderAt;
  final Map<String, dynamic> metadata;

  Note({
    String? id,
    required this.title,
    required this.content,
    this.type = NoteType.text,
    this.priority = Priority.low,
    this.color = const Color(0xFFFFD93D),
    this.categoryId = '',
    this.isPinned = false,
    this.isArchived = false,
    this.isFavorite = false,
    this.tags = const [],
    this.attachments = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.reminderAt,
    this.metadata = const {},
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Note copyWith({
    String? title,
    String? content,
    NoteType? type,
    Priority? priority,
    Color? color,
    String? categoryId,
    bool? isPinned,
    bool? isArchived,
    bool? isFavorite,
    List<String>? tags,
    List<String>? attachments,
    DateTime? updatedAt,
    DateTime? reminderAt,
    Map<String, dynamic>? metadata,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      color: color ?? this.color,
      categoryId: categoryId ?? this.categoryId,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      reminderAt: reminderAt ?? this.reminderAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type.index,
      'priority': priority.index,
      'color': color.value,
      'categoryId': categoryId,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'isFavorite': isFavorite,
      'tags': tags,
      'attachments': attachments,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'reminderAt': reminderAt?.millisecondsSinceEpoch,
      'metadata': metadata,
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      type: NoteType.values[json['type'] as int],
      priority: Priority.values[json['priority'] as int],
      color: Color(json['color'] as int),
      categoryId: json['categoryId'] as String? ?? '',
      isPinned: json['isPinned'] as bool,
      isArchived: json['isArchived'] as bool,
      isFavorite: json['isFavorite'] as bool,
      tags: List<String>.from(json['tags'] as List),
      attachments: List<String>.from(json['attachments'] as List),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
      reminderAt: json['reminderAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['reminderAt'] as int)
          : null,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
    );
  }

  String get formattedCreatedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  String get priorityText {
    switch (priority) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
      case Priority.urgent:
        return 'Urgent';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  IconData get typeIcon {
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
}

class Category {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final String description;
  final int noteCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDefault;

  Category({
    String? id,
    required this.name,
    required this.emoji,
    required this.color,
    this.description = '',
    this.noteCount = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDefault = false,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Category copyWith({
    String? name,
    String? emoji,
    Color? color,
    String? description,
    int? noteCount,
    DateTime? updatedAt,
    bool? isDefault,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      description: description ?? this.description,
      noteCount: noteCount ?? this.noteCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'color': color.value,
      'description': description,
      'noteCount': noteCount,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'isDefault': isDefault,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      color: Color(json['color'] as int),
      description: json['description'] as String? ?? '',
      noteCount: json['noteCount'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}

class NoteTemplate {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final Color color;
  final String content;
  final NoteType type;
  final List<String> tags;
  final bool isCustom;
  final DateTime createdAt;

  NoteTemplate({
    String? id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.color,
    required this.content,
    this.type = NoteType.text,
    this.tags = const [],
    this.isCustom = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'emoji': emoji,
      'color': color.value,
      'content': content,
      'type': type.index,
      'tags': tags,
      'isCustom': isCustom,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory NoteTemplate.fromJson(Map<String, dynamic> json) {
    return NoteTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      emoji: json['emoji'] as String,
      color: Color(json['color'] as int),
      content: json['content'] as String,
      type: NoteType.values[json['type'] as int],
      tags: List<String>.from(json['tags'] as List),
      isCustom: json['isCustom'] as bool? ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
    );
  }

  Note toNote({String? categoryId}) {
    return Note(
      title: name,
      content: content,
      type: type,
      color: color,
      categoryId: categoryId ?? '',
      tags: tags,
    );
  }
}
