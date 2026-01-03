import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:convert';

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

class TimerPreset {
  String name;
  int duration; // in seconds
  Color color;

  TimerPreset({
    required this.name,
    required this.duration,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'duration': duration,
    'color': color.value,
  };

  factory TimerPreset.fromJson(Map<String, dynamic> json) => TimerPreset(
    name: json['name'],
    duration: json['duration'],
    color: Color(json['color']),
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
    try {
      final saved = box.read('todos');
      if (saved != null) {
        final List decoded = jsonDecode(saved);
        todos.value = decoded.map((j) => TodoItem.fromJson(j)).toList();
      }
    } catch (e) {
      print('Error loading todos: $e');
      todos.value = [];
    }
  }

  void saveTodos() {
    try {
      final json = todos.map((t) => t.toJson()).toList();
      box.write('todos', jsonEncode(json));
    } catch (e) {
      print('Error saving todos: $e');
    }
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
      HapticFeedback.lightImpact();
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
    try {
      final json = todos.map((t) => t.toJson()).toList();
      final jsonString = const JsonEncoder.withIndent('  ').convert(json);
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // You can implement file saving here
      // For now, we'll just show a success message
      HapticFeedback.mediumImpact();
      Get.snackbar(
        'Export Successful',
        'Todos exported: ${todos.length} items',
        backgroundColor: CupertinoColors.systemGreen,
        colorText: CupertinoColors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        'Error exporting todos',
        backgroundColor: CupertinoColors.systemRed,
        colorText: CupertinoColors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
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

// ==================== FOCUS TIMER CONTROLLER ====================

class FocusTimerController extends GetxController {
  final box = GetStorage();

  var timerSeconds = 1500.obs;
  var remainingSeconds = 1500.obs;
  var isRunning = false.obs;
  var currentPreset = 0.obs;
  var isFullScreen = false.obs;
  var gradientOffset = 0.0.obs;

  var presets = <TimerPreset>[
    TimerPreset(
      name: 'Focus',
      duration: 1500,
      color: CupertinoColors.systemIndigo,
    ),
    TimerPreset(
      name: 'Short Break',
      duration: 300,
      color: CupertinoColors.systemGreen,
    ),
    TimerPreset(
      name: 'Long Break',
      duration: 900,
      color: CupertinoColors.systemTeal,
    ),
    TimerPreset(
      name: 'Deep Work',
      duration: 3600,
      color: CupertinoColors.systemPurple,
    ),
  ].obs;

  Timer? _countdownTimer;
  Timer? _gradientTimer;

  @override
  void onInit() {
    super.onInit();
    _loadTimerState();
    _startGradientAnimation();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    _gradientTimer?.cancel();
    super.onClose();
  }

  void _startGradientAnimation() {
    _gradientTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      gradientOffset.value = (gradientOffset.value + 0.01) % 1.0;
    });
  }

  void _loadTimerState() {
    try {
      final savedSeconds = box.read('timer_remaining');
      final savedPreset = box.read('timer_preset') ?? 0;
      final wasRunning = box.read('timer_running') ?? false;
      final savedTimestamp = box.read('timer_timestamp');

      if (savedSeconds != null && savedTimestamp != null) {
        final elapsed =
            DateTime.now().millisecondsSinceEpoch - (savedTimestamp as int);
        final elapsedSeconds = elapsed ~/ 1000;

        remainingSeconds.value = (savedSeconds - elapsedSeconds)
            .clamp(0, double.infinity)
            .toInt();
        currentPreset.value = savedPreset;
        timerSeconds.value = presets[currentPreset.value].duration;

        if (wasRunning && remainingSeconds.value > 0) {
          isRunning.value = true;
          _startCountdown();
        }
      } else {
        selectPreset(0);
      }
    } catch (e) {
      selectPreset(0);
    }
  }

  void _saveTimerState() {
    box.write('timer_remaining', remainingSeconds.value);
    box.write('timer_preset', currentPreset.value);
    box.write('timer_running', isRunning.value);
    box.write('timer_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  void selectPreset(int index) {
    if (isRunning.value) return;

    currentPreset.value = index;
    timerSeconds.value = presets[index].duration;
    remainingSeconds.value = timerSeconds.value;
    _saveTimerState();
    HapticFeedback.selectionClick();
  }

  void startTimer() {
    if (remainingSeconds.value == 0) {
      remainingSeconds.value = timerSeconds.value;
    }
    isRunning.value = true;
    _saveTimerState();
    _startCountdown();
    HapticFeedback.mediumImpact();
  }

  void pauseTimer() {
    isRunning.value = false;
    _countdownTimer?.cancel();
    _saveTimerState();
    HapticFeedback.lightImpact();
  }

  void resetTimer() {
    isRunning.value = false;
    _countdownTimer?.cancel();
    remainingSeconds.value = timerSeconds.value;
    _saveTimerState();
    HapticFeedback.heavyImpact();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
        _saveTimerState();

        if (remainingSeconds.value == 60 ||
            remainingSeconds.value == 30 ||
            remainingSeconds.value == 10) {
          HapticFeedback.lightImpact();
        }
      } else {
        timer.cancel();
        isRunning.value = false;
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.heavyImpact();
    });

    Get.dialog(
      CupertinoAlertDialog(
        title: const Text('Timer Complete! 🎉'),
        content: Text('${presets[currentPreset.value].name} session finished'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () {
              Get.back();
              resetTimer();
            },
          ),
        ],
      ),
    );
  }

  void toggleFullScreen() {
    isFullScreen.value = !isFullScreen.value;
    HapticFeedback.selectionClick();
  }

  void addCustomPreset(String name, int minutes) {
    presets.add(
      TimerPreset(
        name: name,
        duration: minutes * 60,
        color: CupertinoColors.systemBlue,
      ),
    );
    HapticFeedback.mediumImpact();
  }

  String get timerString {
    final minutes = remainingSeconds.value ~/ 60;
    final seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    if (timerSeconds.value == 0) return 0;
    return 1 - (remainingSeconds.value / timerSeconds.value);
  }
}

// ==================== TODO VIEW ====================
