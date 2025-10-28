import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/note.dart';

class WorkingNotesProvider extends ChangeNotifier {
  List<Note> _notes = [];
  List<Category> _categories = [];
  String _selectedCategoryId = '';
  String _searchQuery = '';
  bool _isLoading = false;

  // Getters
  List<Note> get notes => _notes;
  List<Category> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  // Filtered notes based on search and category
  List<Note> get filteredNotes {
    List<Note> filtered = _notes;

    // Filter by category
    if (_selectedCategoryId.isNotEmpty) {
      filtered = filtered
          .where((note) => note.categoryId == _selectedCategoryId)
          .toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((note) =>
              note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              note.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              note.tags.any((tag) =>
                  tag.toLowerCase().contains(_searchQuery.toLowerCase())))
          .toList();
    }

    // Sort notes (pinned first, then by updated date)
    filtered.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  // Pinned notes
  List<Note> get pinnedNotes => _notes.where((note) => note.isPinned).toList();

  // Recent notes (last 7 days)
  List<Note> get recentNotes {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _notes.where((note) => note.updatedAt.isAfter(weekAgo)).toList();
  }

  // Stats
  int get totalNotes => _notes.length;
  int get totalCategories => _categories.length;
  int get pinnedNotesCount => pinnedNotes.length;
  int get todayNotesCount {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _notes
        .where((note) =>
            note.createdAt.isAfter(startOfDay) &&
            note.createdAt.isBefore(endOfDay))
        .length;
  }

  // Initialize provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadNotes();
      await _loadCategories();
      _createDefaultCategories();
    } catch (e) {
      debugPrint('Error initializing notes provider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Notes CRUD Operations
  Future<void> addNote(Note note) async {
    try {
      _notes.add(note);
      await _saveNotes();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding note: $e');
      rethrow;
    }
  }

  Future<void> updateNote(Note updatedNote) async {
    try {
      final index = _notes.indexWhere((note) => note.id == updatedNote.id);
      if (index != -1) {
        _notes[index] = updatedNote;
        await _saveNotes();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating note: $e');
      rethrow;
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      _notes.removeWhere((note) => note.id == noteId);
      await _saveNotes();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting note: $e');
      rethrow;
    }
  }

  Future<void> deleteMultipleNotes(List<String> noteIds) async {
    try {
      for (final id in noteIds) {
        _notes.removeWhere((note) => note.id == id);
      }
      await _saveNotes();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting multiple notes: $e');
      rethrow;
    }
  }

  Future<void> toggleNotePinned(String noteId) async {
    try {
      final index = _notes.indexWhere((note) => note.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(
          isPinned: !_notes[index].isPinned,
          updatedAt: DateTime.now(),
        );
        await _saveNotes();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error toggling note pin: $e');
      rethrow;
    }
  }

  Future<void> toggleNoteFavorite(String noteId) async {
    try {
      final index = _notes.indexWhere((note) => note.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(
          isFavorite: !_notes[index].isFavorite,
          updatedAt: DateTime.now(),
        );
        await _saveNotes();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error toggling note favorite: $e');
      rethrow;
    }
  }

  Future<void> archiveNote(String noteId) async {
    try {
      final index = _notes.indexWhere((note) => note.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(
          isArchived: !_notes[index].isArchived,
          updatedAt: DateTime.now(),
        );
        await _saveNotes();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error archiving note: $e');
      rethrow;
    }
  }

  // Category CRUD Operations
  Future<void> addCategory(Category category) async {
    try {
      _categories.add(category);
      await _saveCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding category: $e');
      rethrow;
    }
  }

  Future<void> updateCategory(Category updatedCategory) async {
    try {
      final index =
          _categories.indexWhere((cat) => cat.id == updatedCategory.id);
      if (index != -1) {
        _categories[index] = updatedCategory;
        await _saveCategories();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      // Move notes from this category to default
      for (int i = 0; i < _notes.length; i++) {
        if (_notes[i].categoryId == categoryId) {
          _notes[i] = _notes[i].copyWith(categoryId: '');
        }
      }

      _categories.removeWhere((cat) => cat.id == categoryId);
      await _saveCategories();
      await _saveNotes();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting category: $e');
      rethrow;
    }
  }

  // Update category note counts
  void _updateCategoryNoteCounts() {
    for (int i = 0; i < _categories.length; i++) {
      final noteCount =
          _notes.where((note) => note.categoryId == _categories[i].id).length;
      _categories[i] = _categories[i].copyWith(noteCount: noteCount);
    }
  }

  // Search and filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId ?? '';
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // Data persistence
  Future<void> _loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getString('notes');

      if (notesJson != null) {
        final List<dynamic> notesList = json.decode(notesJson);
        _notes = notesList.map((json) => Note.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading notes: $e');
      _notes = [];
    }
  }

  Future<void> _saveNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson =
          json.encode(_notes.map((note) => note.toJson()).toList());
      await prefs.setString('notes', notesJson);
      _updateCategoryNoteCounts();
    } catch (e) {
      debugPrint('Error saving notes: $e');
      rethrow;
    }
  }

  Future<void> _loadCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson = prefs.getString('categories');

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

  Future<void> _saveCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesJson =
          json.encode(_categories.map((cat) => cat.toJson()).toList());
      await prefs.setString('categories', categoriesJson);
    } catch (e) {
      debugPrint('Error saving categories: $e');
      rethrow;
    }
  }

  void _createDefaultCategories() {
    if (_categories.isEmpty) {
      final defaultCategories = [
        Category(
          name: 'Personal',
          emoji: '👤',
          color: const Color(0xFF6B73FF),
          description: 'Personal notes and thoughts',
          isDefault: true,
        ),
        Category(
          name: 'Work',
          emoji: '💼',
          color: const Color(0xFF9B59B6),
          description: 'Work-related notes and tasks',
          isDefault: true,
        ),
        Category(
          name: 'Ideas',
          emoji: '💡',
          color: const Color(0xFFF39C12),
          description: 'Creative ideas and inspiration',
          isDefault: true,
        ),
        Category(
          name: 'Shopping',
          emoji: '🛒',
          color: const Color(0xFF27AE60),
          description: 'Shopping lists and reminders',
          isDefault: true,
        ),
      ];

      _categories.addAll(defaultCategories);
      _saveCategories();
    }
  }

  // Sample data for testing
  Future<void> addSampleData() async {
    if (_notes.isEmpty) {
      final sampleNotes = [
        Note(
          title: 'Welcome to Notes App!',
          content:
              'This is your first note. You can edit, delete, or create new notes using the floating action button.',
          type: NoteType.text,
          color: const Color(0xFF6B73FF),
          categoryId: _categories.isNotEmpty ? _categories[0].id : '',
          isPinned: true,
        ),
        Note(
          title: 'Shopping List',
          content: '• Milk\n• Bread\n• Eggs\n• Apples\n• Cheese',
          type: NoteType.checklist,
          color: const Color(0xFF27AE60),
          categoryId: _categories.length > 3 ? _categories[3].id : '',
        ),
        Note(
          title: 'Project Ideas',
          content:
              'Mobile app for note-taking\nWeb dashboard for analytics\nAI-powered writing assistant',
          type: NoteType.text,
          color: const Color(0xFFF39C12),
          categoryId: _categories.length > 2 ? _categories[2].id : '',
        ),
      ];

      for (final note in sampleNotes) {
        await addNote(note);
      }
    }
  }

  // Export/Import
  String exportNotesToJson() {
    final data = {
      'notes': _notes.map((note) => note.toJson()).toList(),
      'categories': _categories.map((cat) => cat.toJson()).toList(),
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0',
    };
    return json.encode(data);
  }

  Future<void> importNotesFromJson(String jsonString) async {
    try {
      final data = json.decode(jsonString);

      if (data['notes'] != null) {
        final List<dynamic> notesList = data['notes'];
        final importedNotes =
            notesList.map((json) => Note.fromJson(json)).toList();
        _notes.addAll(importedNotes);
      }

      if (data['categories'] != null) {
        final List<dynamic> categoriesList = data['categories'];
        final importedCategories =
            categoriesList.map((json) => Category.fromJson(json)).toList();

        // Avoid duplicate categories
        for (final importedCat in importedCategories) {
          if (!_categories
              .any((existingCat) => existingCat.name == importedCat.name)) {
            _categories.add(importedCat);
          }
        }
      }

      await _saveNotes();
      await _saveCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Error importing notes: $e');
      rethrow;
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      _notes.clear();
      _categories.clear();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('notes');
      await prefs.remove('categories');

      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing data: $e');
      rethrow;
    }
  }
}
