import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';

// ==================== MODELS ====================
class TodoItem {
  String id;
  String title;
  String notes;
  DateTime createdAt;
  DateTime? dueDate;
  bool isCompleted;
  int priority; // 0=none, 1=low, 2=medium, 3=high
  String category;

  TodoItem({
    required this.id,
    required this.title,
    this.notes = '',
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
    this.priority = 0,
    this.category = 'General',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'isCompleted': isCompleted,
    'priority': priority,
    'category': category,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'],
    title: json['title'],
    notes: json['notes'] ?? '',
    createdAt: DateTime.parse(json['createdAt']),
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    isCompleted: json['isCompleted'] ?? false,
    priority: json['priority'] ?? 0,
    category: json['category'] ?? 'General',
  );
}

// ==================== TODO CONTROLLER ====================

class TodoController extends GetxController {
  final box = GetStorage();

  var todos = <TodoItem>[].obs;
  var categories = <String>[
    'General',
    'Work',
    'Personal',
    'Study',
    'Health',
  ].obs;
  var selectedCategory = 'All'.obs;
  var showCompleted = true.obs;
  var sortBy = 'date'.obs; // date, priority, category

  @override
  void onInit() {
    super.onInit();
    loadTodos();
  }

  void loadTodos() {
    final saved = box.read('todos');
    if (saved != null) {
      final List decoded = jsonDecode(saved);
      todos.value = decoded.map((j) => TodoItem.fromJson(j)).toList();
    }
  }

  void saveTodos() {
    final json = todos.map((t) => t.toJson()).toList();
    box.write('todos', jsonEncode(json));
  }

  void addTodo(TodoItem todo) {
    todos.insert(0, todo);
    saveTodos();
    HapticFeedback.mediumImpact();
  }

  void updateTodo(TodoItem todo) {
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      todos[index] = todo;
      saveTodos();
    }
  }

  void toggleTodo(String id) {
    final index = todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      todos[index].isCompleted = !todos[index].isCompleted;
      saveTodos();
      HapticFeedback.lightImpact();
    }
  }

  void deleteTodo(String id) {
    todos.removeWhere((t) => t.id == id);
    saveTodos();
    HapticFeedback.heavyImpact();
  }

  void deleteCompleted() {
    todos.removeWhere((t) => t.isCompleted);
    saveTodos();
    HapticFeedback.mediumImpact();
  }

  void clearAllTodos() {
    todos.clear();
    box.remove('todos');
    HapticFeedback.heavyImpact();
  }

  void addCategory(String category) {
    if (!categories.contains(category)) {
      categories.add(category);
      box.write('categories', jsonEncode(categories));
    }
  }

  Future<void> exportTodos() async {
    final json = todos.map((t) => t.toJson()).toList();
    final jsonString = const JsonEncoder.withIndent('  ').convert(json);

    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final filename = 'peakx_todos_$dateStr.json';

    await Share.share(jsonString, subject: 'PeakX Todo Export');

    HapticFeedback.mediumImpact();
  }

  List<TodoItem> get filteredTodos {
    var filtered = todos.where((todo) {
      if (!showCompleted.value && todo.isCompleted) return false;
      if (selectedCategory.value != 'All' &&
          todo.category != selectedCategory.value)
        return false;
      return true;
    }).toList();

    // Sort
    if (sortBy.value == 'priority') {
      filtered.sort((a, b) => b.priority.compareTo(a.priority));
    } else if (sortBy.value == 'category') {
      filtered.sort((a, b) => a.category.compareTo(b.category));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  int get completedCount => todos.where((t) => t.isCompleted).length;
  int get activeCount => todos.where((t) => !t.isCompleted).length;
}

// ==================== FOCUS TIMER VIEW ====================
// ==================== TODO VIEW ====================
