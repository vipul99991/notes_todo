import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/note.dart';
import '../data/template_data.dart';

class NotesProvider extends ChangeNotifier {
  List<Note> _notes = [];
  List<Category> _categories = [];
  List<NoteTemplate> _templates = [];
  String _searchQuery = '';
  String _selectedCategoryId = '';
  Set<String> _selectedTags = {};
  NoteType? _selectedType;
  Priority? _selectedPriority;
  bool _showArchived = false;
  bool _showPinnedOnly = false;
  bool _showFavoritesOnly = false;

  // Getters
  List<Note> get allNotes => _notes;
  List<Category> get categories => _categories;
  List<NoteTemplate> get templates => _templates;
  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;
  Set<String> get selectedTags => _selectedTags;
  NoteType? get selectedType => _selectedType;
  Priority? get selectedPriority => _selectedPriority;
  bool get showArchived => _showArchived;
  bool get showPinnedOnly => _showPinnedOnly;
  bool get showFavoritesOnly => _showFavoritesOnly;

  List<Note> get filteredNotes {
    var filtered = _notes.where((note) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!note.title.toLowerCase().contains(query) &&
            !note.content.toLowerCase().contains(query) &&
            !note.tags.any((tag) => tag.toLowerCase().contains(query))) {
          return false;
        }
      }

      // Category filter
      if (_selectedCategoryId.isNotEmpty &&
          note.categoryId != _selectedCategoryId) {
        return false;
      }

      // Tags filter
      if (_selectedTags.isNotEmpty &&
          !_selectedTags.any((tag) => note.tags.contains(tag))) {
        return false;
      }

      // Type filter
      if (_selectedType != null && note.type != _selectedType) {
        return false;
      }

      // Priority filter
      if (_selectedPriority != null && note.priority != _selectedPriority) {
        return false;
      }

      // Archive filter
      if (!_showArchived && note.isArchived) {
        return false;
      }

      // Pinned filter
      if (_showPinnedOnly && !note.isPinned) {
        return false;
      }

      // Favorites filter
      if (_showFavoritesOnly && !note.isFavorite) {
        return false;
      }

      return true;
    }).toList();

    // Sort notes
    filtered.sort((a, b) {
      // Pinned notes always on top
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;

      // Then by update date
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  List<Note> get pinnedNotes =>
      _notes.where((note) => note.isPinned && !note.isArchived).toList();
  List<Note> get recentNotes =>
      _notes.where((note) => !note.isArchived).take(5).toList();
  List<Note> get archivedNotes =>
      _notes.where((note) => note.isArchived).toList();
  List<Note> get favoriteNotes =>
      _notes.where((note) => note.isFavorite && !note.isArchived).toList();

  int get totalNotesCount => _notes.where((note) => !note.isArchived).length;
  int get pinnedNotesCount => pinnedNotes.length;
  int get archivedNotesCount => archivedNotes.length;
  int get favoriteNotesCount => favoriteNotes.length;

  List<String> get allTags {
    final tags = <String>{};
    for (final note in _notes) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  static const String _keyNotes = 'notes';
  static const String _keyCategories = 'categories';
  static const String _keyTemplates = 'templates';

  Future<void> initialize() async {
    await loadNotes();
    await loadCategories();
    await loadTemplates();

    // Initialize with default data if empty
    if (_categories.isEmpty) {
      _categories = TemplateData.defaultCategories;
      await saveCategories();
    }

    if (_templates.isEmpty) {
      _templates = TemplateData.defaultTemplates;
      await saveTemplates();
    }

    notifyListeners();
  }

  // Note Management
  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    await _triggerHapticFeedback();
    await saveNotes();
    await _updateCategoryCount(note.categoryId);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      final oldNote = _notes[index];
      _notes[index] = note;
      await saveNotes();

      // Update category counts if category changed
      if (oldNote.categoryId != note.categoryId) {
        await _updateCategoryCount(oldNote.categoryId);
        await _updateCategoryCount(note.categoryId);
      }

      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    _notes.removeWhere((n) => n.id == id);
    await _triggerHapticFeedback();
    await saveNotes();
    await _updateCategoryCount(note.categoryId);
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(isPinned: !_notes[index].isPinned);
      await _triggerHapticFeedback();
      await saveNotes();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] =
          _notes[index].copyWith(isFavorite: !_notes[index].isFavorite);
      await _triggerHapticFeedback();
      await saveNotes();
      notifyListeners();
    }
  }

  Future<void> toggleArchive(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      final note = _notes[index];
      _notes[index] = note.copyWith(isArchived: !note.isArchived);
      await _triggerHapticFeedback();
      await saveNotes();
      await _updateCategoryCount(note.categoryId);
      notifyListeners();
    }
  }

  Future<void> duplicateNote(String id) async {
    final originalNote = _notes.firstWhere((n) => n.id == id);
    final duplicateNote = Note(
      title: '${originalNote.title} (Copy)',
      content: originalNote.content,
      type: originalNote.type,
      priority: originalNote.priority,
      color: originalNote.color,
      categoryId: originalNote.categoryId,
      tags: originalNote.tags,
    );
    await addNote(duplicateNote);
  }

  // Category Management
  Future<void> addCategory(Category category) async {
    _categories.add(category);
    await saveCategories();
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      await saveCategories();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    // Move notes from deleted category to default
    for (int i = 0; i < _notes.length; i++) {
      if (_notes[i].categoryId == id) {
        _notes[i] = _notes[i].copyWith(categoryId: '');
      }
    }

    _categories.removeWhere((c) => c.id == id);
    await saveCategories();
    await saveNotes();
    notifyListeners();
  }

  Future<void> _updateCategoryCount(String categoryId) async {
    if (categoryId.isEmpty) return;

    final index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      final count = _notes
          .where((n) => n.categoryId == categoryId && !n.isArchived)
          .length;
      _categories[index] = _categories[index].copyWith(noteCount: count);
      await saveCategories();
    }
  }

  // Template Management
  Future<void> addTemplate(NoteTemplate template) async {
    _templates.add(template);
    await saveTemplates();
    notifyListeners();
  }

  Future<void> deleteTemplate(String id) async {
    _templates.removeWhere((t) => t.id == id);
    await saveTemplates();
    notifyListeners();
  }

  Future<Note> createNoteFromTemplate(String templateId,
      {String? categoryId}) async {
    final template = _templates.firstWhere((t) => t.id == templateId);
    final note = template.toNote(categoryId: categoryId);
    await addNote(note);
    return note;
  }

  // Search and Filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void toggleTagFilter(String tag) {
    if (_selectedTags.contains(tag)) {
      _selectedTags.remove(tag);
    } else {
      _selectedTags.add(tag);
    }
    notifyListeners();
  }

  void setTypeFilter(NoteType? type) {
    _selectedType = type;
    notifyListeners();
  }

  void setPriorityFilter(Priority? priority) {
    _selectedPriority = priority;
    notifyListeners();
  }

  void setShowArchived(bool show) {
    _showArchived = show;
    notifyListeners();
  }

  void setShowPinnedOnly(bool show) {
    _showPinnedOnly = show;
    notifyListeners();
  }

  void setShowFavoritesOnly(bool show) {
    _showFavoritesOnly = show;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = '';
    _selectedTags.clear();
    _selectedType = null;
    _selectedPriority = null;
    _showArchived = false;
    _showPinnedOnly = false;
    _showFavoritesOnly = false;
    notifyListeners();
  }

  // Data Persistence
  Future<void> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getString(_keyNotes);
      if (notesJson != null) {
        final List<dynamic> notesList = json.decode(notesJson);
        _notes = notesList.map((json) => Note.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading notes: $e');
      _notes = [];
    }
  }

  Future<void> saveNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson =
          json.encode(_notes.map((note) => note.toJson()).toList());
      await prefs.setString(_keyNotes, notesJson);
    } catch (e) {
      debugPrint('Error saving notes: $e');
    }
  }

  Future<void> loadCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson = prefs.getString(_keyCategories);
      if (categoriesJson != null) {
        final List<dynamic> categoriesList = json.decode(categoriesJson);
        _categories =
            categoriesList.map((json) => Category.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading categories: $e');
      _categories = [];
    }
  }

  Future<void> saveCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson = json
          .encode(_categories.map((category) => category.toJson()).toList());
      await prefs.setString(_keyCategories, categoriesJson);
    } catch (e) {
      debugPrint('Error saving categories: $e');
    }
  }

  Future<void> loadTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templatesJson = prefs.getString(_keyTemplates);
      if (templatesJson != null) {
        final List<dynamic> templatesList = json.decode(templatesJson);
        _templates =
            templatesList.map((json) => NoteTemplate.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading templates: $e');
      _templates = [];
    }
  }

  Future<void> saveTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templatesJson =
          json.encode(_templates.map((template) => template.toJson()).toList());
      await prefs.setString(_keyTemplates, templatesJson);
    } catch (e) {
      debugPrint('Error saving templates: $e');
    }
  }

  // Utility
  Future<void> _triggerHapticFeedback() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (e) {
      // Haptic feedback not available on all platforms
    }
  }

  // Statistics
  Map<String, int> get notesByCategory {
    final Map<String, int> counts = {};
    for (final note in _notes.where((n) => !n.isArchived)) {
      final categoryName = _categories
              .where((c) => c.id == note.categoryId)
              .map((c) => c.name)
              .firstOrNull ??
          'Uncategorized';
      counts[categoryName] = (counts[categoryName] ?? 0) + 1;
    }
    return counts;
  }

  Map<NoteType, int> get notesByType {
    final Map<NoteType, int> counts = {};
    for (final note in _notes.where((n) => !n.isArchived)) {
      counts[note.type] = (counts[note.type] ?? 0) + 1;
    }
    return counts;
  }

  Map<Priority, int> get notesByPriority {
    final Map<Priority, int> counts = {};
    for (final note in _notes.where((n) => !n.isArchived)) {
      counts[note.priority] = (counts[note.priority] ?? 0) + 1;
    }
    return counts;
  }
}
