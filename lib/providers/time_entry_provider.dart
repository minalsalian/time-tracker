// lib/providers/time_entry_provider.dart
import 'package:flutter/material.dart';
import '../models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  final List<TimeEntry> _entries = [];
  String _searchQuery = '';
  String _sortType = 'newest';

  List<TimeEntry> get entries {
    var filtered = _entries.where((e) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      final inProject = e.projectId.toLowerCase().contains(q);
      final inTask = e.taskId.toLowerCase().contains(q);
      final inNotes = e.notes.toLowerCase().contains(q);
      return inProject || inTask || inNotes;
    }).toList();

    if (_sortType == 'newest') {
      filtered.sort((a, b) => b.date.compareTo(a.date));
    } else if (_sortType == 'oldest') {
      filtered.sort((a, b) => a.date.compareTo(b.date));
    } else if (_sortType == 'time') {
      filtered.sort((a, b) => b.totalTime.compareTo(a.totalTime));
    }
    return filtered;
  }

  void addEntry(TimeEntry entry) {
    _entries.insert(0, entry); // newest first
    notifyListeners();
  }

  void updateEntry(TimeEntry oldEntry, TimeEntry newEntry) {
    final idx = _entries.indexWhere((e) => e.id == oldEntry.id);
    if (idx != -1) {
      _entries[idx] = newEntry;
      notifyListeners();
    }
  }

  void deleteEntry(TimeEntry entry) {
    _entries.removeWhere((e) => e.id == entry.id);
    notifyListeners();
  }

  void updateSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void sortEntries(String type) {
    _sortType = type;
    notifyListeners();
  }

  // summary helper example
  double getDailyTotal(DateTime date) {
    return _entries
        .where(
          (e) =>
              e.date.year == date.year &&
              e.date.month == date.month &&
              e.date.day == date.day,
        )
        .fold(0.0, (s, e) => s + e.totalTime);
  }
}
