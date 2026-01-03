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
    final index = todos.indexWhere((t) => t.id == todo.id);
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

class FocusTimerView extends StatelessWidget {
  const FocusTimerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FocusTimerController());

    return Obx(
      () => controller.isFullScreen.value
          ? const FullScreenTimer()
          : const FocusTimerHome(),
    );
  }
}

class FocusTimerHome extends StatelessWidget {
  const FocusTimerHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FocusTimerController>();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("Focus Timer"),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.add_circled),
          onPressed: () => _showAddPresetDialog(context),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Preset Selector
            SizedBox(
              height: 100,
              child: Obx(
                () => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.presets.length,
                  itemBuilder: (context, index) {
                    final preset = controller.presets[index];
                    final isSelected = controller.currentPreset.value == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => controller.selectPreset(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 120,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? preset.color.withOpacity(0.2)
                                : CupertinoDynamicColor.resolve(
                                    CupertinoColors.secondarySystemBackground,
                                    context,
                                  ),
                            borderRadius: BorderRadius.circular(16),
                            border: isSelected
                                ? Border.all(color: preset.color, width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                preset.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? preset.color : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${preset.duration ~/ 60} min',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CupertinoDynamicColor.resolve(
                                    CupertinoColors.secondaryLabel,
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Timer Display
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: controller.toggleFullScreen,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(
                        () => Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 280,
                              height: 280,
                              child: CircularProgressIndicator(
                                value: controller.progress,
                                strokeWidth: 12,
                                backgroundColor: CupertinoDynamicColor.resolve(
                                  CupertinoColors.systemGrey5,
                                  context,
                                ),
                                valueColor: AlwaysStoppedAnimation(
                                  controller
                                      .presets[controller.currentPreset.value]
                                      .color,
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  controller.timerString,
                                  style: const TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap for fullscreen',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: CupertinoDynamicColor.resolve(
                                      CupertinoColors.secondaryLabel,
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Controls
            Padding(
              padding: const EdgeInsets.all(32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CupertinoButton(
                    onPressed: controller.resetTimer,
                    child: const Icon(CupertinoIcons.restart, size: 32),
                  ),
                  const SizedBox(width: 40),
                  Obx(
                    () => CupertinoButton.filled(
                      onPressed: controller.isRunning.value
                          ? controller.pauseTimer
                          : controller.startTimer,
                      child: Icon(
                        controller.isRunning.value
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        size: 36,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPresetDialog(BuildContext context) {
    final nameController = TextEditingController();
    final minutesController = TextEditingController();

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Add Custom Preset'),
        content: Column(
          children: [
            const SizedBox(height: 16),
            CupertinoTextField(
              controller: nameController,
              placeholder: 'Preset Name',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: minutesController,
              placeholder: 'Minutes',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              final name = nameController.text.trim();
              final minutes = int.tryParse(minutesController.text);

              if (name.isNotEmpty && minutes != null && minutes > 0) {
                Get.find<FocusTimerController>().addCustomPreset(name, minutes);
                Get.back();
                HapticFeedback.mediumImpact();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class FullScreenTimer extends StatelessWidget {
  const FullScreenTimer({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FocusTimerController>();

    return CupertinoPageScaffold(
      child: GestureDetector(
        onTap: controller.toggleFullScreen,
        child: Obx(() {
          final preset = controller.presets[controller.currentPreset.value];

          return AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  preset.color.withOpacity(0.3),
                  preset.color.withOpacity(0.6),
                  preset.color.withOpacity(0.3),
                ],
                stops: [
                  controller.gradientOffset.value,
                  (controller.gradientOffset.value + 0.5) % 1.0,
                  (controller.gradientOffset.value + 1.0) % 1.0,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: CupertinoButton(
                      child: const Icon(
                        CupertinoIcons.xmark_circle_fill,
                        size: 32,
                        color: CupertinoColors.white,
                      ),
                      onPressed: controller.toggleFullScreen,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            preset.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.white,
                            ),
                          ),
                          const SizedBox(height: 60),
                          Text(
                            controller.timerString,
                            style: const TextStyle(
                              fontSize: 96,
                              fontWeight: FontWeight.bold,
                              color: CupertinoColors.white,
                              letterSpacing: -4,
                            ),
                          ),
                          const SizedBox(height: 60),
                          SizedBox(
                            width: 200,
                            child: LinearProgressIndicator(
                              value: controller.progress,
                              backgroundColor: CupertinoColors.white
                                  .withOpacity(0.3),
                              valueColor: const AlwaysStoppedAnimation(
                                CupertinoColors.white,
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 60),
                    child: CupertinoButton(
                      onPressed: controller.isRunning.value
                          ? controller.pauseTimer
                          : controller.startTimer,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: CupertinoColors.white.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          controller.isRunning.value
                              ? CupertinoIcons.pause_fill
                              : CupertinoIcons.play_fill,
                          size: 40,
                          color: CupertinoColors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ==================== TODO VIEW ====================

class TodoView extends StatelessWidget {
  const TodoView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TodoController());

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Todos'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.ellipsis_circle),
              onPressed: () => _showOptionsMenu(context),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.add_circled),
              onPressed: () => _showAddTodoSheet(context),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Stats Bar
            Obx(
              () => Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(
                      'Active',
                      controller.activeCount.toString(),
                      CupertinoColors.systemBlue,
                    ),
                    _buildStatItem(
                      'Completed',
                      controller.completedCount.toString(),
                      CupertinoColors.systemGreen,
                    ),
                    _buildStatItem(
                      'Total',
                      controller.todos.length.toString(),
                      CupertinoColors.systemGrey,
                    ),
                  ],
                ),
              ),
            ),
            // Category Filter
            SizedBox(
              height: 50,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: ['All', ...controller.categories].map((category) {
                    final isSelected =
                        controller.selectedCategory.value == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        color: isSelected
                            ? CupertinoColors.activeBlue
                            : CupertinoColors.systemGrey5,
                        borderRadius: BorderRadius.circular(20),
                        onPressed: () {
                          controller.selectedCategory.value = category;
                          HapticFeedback.selectionClick();
                        },
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected
                                ? CupertinoColors.white
                                : CupertinoColors.black,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Todo List
            Expanded(
              child: Obx(() {
                final todos = controller.filteredTodos;

                if (todos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.checkmark_circle,
                          size: 64,
                          color: CupertinoColors.systemGrey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No todos yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: CupertinoDynamicColor.resolve(
                              CupertinoColors.secondaryLabel,
                              context,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return TodoItemWidget(todo: todo);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: CupertinoColors.systemGrey,
          ),
        ),
      ],
    );
  }

  void _showOptionsMenu(BuildContext context) {
    final controller = Get.find<TodoController>();

    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Options'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Export Data'),
            onPressed: () {
              Get.back();
              controller.exportTodos();
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Delete Completed'),
            onPressed: () {
              Get.back();
              _showDeleteCompletedDialog(context);
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Clear All Data'),
            onPressed: () {
              Get.back();
              _showClearAllDialog(context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  void _showDeleteCompletedDialog(BuildContext context) {
    final controller = Get.find<TodoController>();

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Completed'),
        content: const Text('Remove all completed todos?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              controller.deleteCompleted();
              Get.back();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    final controller = Get.find<TodoController>();

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all todos. This action cannot be undone.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              controller.clearAllTodos();
              Get.back();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showAddTodoSheet(BuildContext context) {
    Get.bottomSheet(const AddTodoSheet(), isScrollControlled: true);
  }
}

// ==================== TODO ITEM WIDGET ====================

class TodoItemWidget extends StatelessWidget {
  final TodoItem todo;

  const TodoItemWidget({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TodoController>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => Get.bottomSheet(
          EditTodoSheet(todo: todo),
          isScrollControlled: true,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.secondarySystemBackground,
              context,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => controller.toggleTodo(todo.id),
                child: Icon(
                  todo.isCompleted
                      ? CupertinoIcons.checkmark_circle_fill
                      : CupertinoIcons.circle,
                  size: 28,
                  color: todo.isCompleted
                      ? CupertinoColors.activeGreen
                      : CupertinoColors.systemGrey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (todo.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        todo.notes,
                        style: TextStyle(
                          fontSize: 13,
                          color: CupertinoDynamicColor.resolve(
                            CupertinoColors.secondaryLabel,
                            context,
                          ),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (todo.priority > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(todo.priority),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getPriorityText(todo.priority),
                              style: const TextStyle(
                                fontSize: 10,
                                color: CupertinoColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (todo.priority > 0) const SizedBox(width: 8),
                        Text(
                          todo.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: CupertinoDynamicColor.resolve(
                              CupertinoColors.secondaryLabel,
                              context,
                            ),
                          ),
                        ),
                        if (todo.dueDate != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            CupertinoIcons.calendar,
                            size: 12,
                            color: CupertinoDynamicColor.resolve(
                              CupertinoColors.secondaryLabel,
                              context,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM d').format(todo.dueDate!),
                            style: TextStyle(
                              fontSize: 12,
                              color: CupertinoDynamicColor.resolve(
                                CupertinoColors.secondaryLabel,
                                context,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: CupertinoColors.systemGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return CupertinoColors.systemBlue;
      case 2:
        return CupertinoColors.systemOrange;
      case 3:
        return CupertinoColors.systemRed;
      default:
        return CupertinoColors.systemGrey;
    }
  }

  String _getPriorityText(int priority) {
    switch (priority) {
      case 1:
        return 'LOW';
      case 2:
        return 'MED';
      case 3:
        return 'HIGH';
      default:
        return '';
    }
  }
}

// ==================== ADD TODO SHEET ====================

class AddTodoSheet extends StatefulWidget {
  const AddTodoSheet({super.key});

  @override
  State<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<AddTodoSheet> {
  final titleController = TextEditingController();
  final notesController = TextEditingController();
  String selectedCategory = 'General';
  int selectedPriority = 0;
  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TodoController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(
          CupertinoColors.systemBackground,
          context,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: CupertinoDynamicColor.resolve(
                      CupertinoColors.separator,
                      context,
                    ),
                  ),
                ),
              ),
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Cancel'),
                    onPressed: () => Get.back(),
                  ),
                  const Spacer(),
                  const Text(
                    'New Todo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Add'),
                    onPressed: () {
                      if (titleController.text.trim().isNotEmpty) {
                        final todo = TodoItem(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          title: titleController.text.trim(),
                          notes: notesController.text.trim(),
                          createdAt: DateTime.now(),
                          dueDate: selectedDate,
                          priority: selectedPriority,
                          category: selectedCategory,
                        );
                        controller.addTodo(todo);
                        Get.back();
                      }
                    },
                  ),
                ],
              ),
            ),
            // Form
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CupertinoTextField(
                    controller: titleController,
                    placeholder: 'Title',
                    style: const TextStyle(fontSize: 18),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: notesController,
                    placeholder: 'Notes',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  // Category
                  const Text(
                    'Category',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: controller.categories.map((category) {
                      final isSelected = selectedCategory == category;
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedCategory = category);
                          HapticFeedback.selectionClick();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? CupertinoColors.activeBlue
                                : CupertinoColors.systemGrey5,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? CupertinoColors.white
                                  : CupertinoColors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  // Priority
                  const Text(
                    'Priority',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildPriorityButton(
                        0,
                        'None',
                        CupertinoColors.systemGrey,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        1,
                        'Low',
                        CupertinoColors.systemBlue,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        2,
                        'Med',
                        CupertinoColors.systemOrange,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        3,
                        'High',
                        CupertinoColors.systemRed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Due Date
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.calendar),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate == null
                                ? 'Add Due Date'
                                : DateFormat(
                                    'MMM d, yyyy',
                                  ).format(selectedDate!),
                          ),
                        ],
                      ),
                    ),
                    onPressed: () => _showDatePicker(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityButton(int priority, String label, Color color) {
    final isSelected = selectedPriority == priority;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedPriority = priority);
          HapticFeedback.selectionClick();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? CupertinoColors.white : CupertinoColors.black,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.systemBackground,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Clear'),
                  onPressed: () {
                    setState(() => selectedDate = null);
                    Get.back();
                  },
                ),
                CupertinoButton(
                  child: const Text('Done'),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: selectedDate ?? DateTime.now(),
                onDateTimeChanged: (date) {
                  setState(() => selectedDate = date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== EDIT TODO SHEET ====================

class EditTodoSheet extends StatefulWidget {
  final TodoItem todo;

  const EditTodoSheet({super.key, required this.todo});

  @override
  State<EditTodoSheet> createState() => _EditTodoSheetState();
}

class _EditTodoSheetState extends State<EditTodoSheet> {
  late TextEditingController titleController;
  late TextEditingController notesController;
  late String selectedCategory;
  late int selectedPriority;
  late DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.todo.title);
    notesController = TextEditingController(text: widget.todo.notes);
    selectedCategory = widget.todo.category;
    selectedPriority = widget.todo.priority;
    selectedDate = widget.todo.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TodoController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(
          CupertinoColors.systemBackground,
          context,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: CupertinoDynamicColor.resolve(
                      CupertinoColors.separator,
                      context,
                    ),
                  ),
                ),
              ),
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Cancel'),
                    onPressed: () => Get.back(),
                  ),
                  const Spacer(),
                  const Text(
                    'Edit Todo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Save'),
                    onPressed: () {
                      if (titleController.text.trim().isNotEmpty) {
                        widget.todo.title = titleController.text.trim();
                        widget.todo.notes = notesController.text.trim();
                        widget.todo.category = selectedCategory;
                        widget.todo.priority = selectedPriority;
                        widget.todo.dueDate = selectedDate;
                        controller.updateTodo(widget.todo);
                        Get.back();
                      }
                    },
                  ),
                ],
              ),
            ),
            // Form
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CupertinoTextField(
                    controller: titleController,
                    placeholder: 'Title',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: notesController,
                    placeholder: 'Notes',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  // Category
                  const Text(
                    'Category',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: controller.categories.map((category) {
                      final isSelected = selectedCategory == category;
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedCategory = category);
                          HapticFeedback.selectionClick();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? CupertinoColors.activeBlue
                                : CupertinoColors.systemGrey5,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? CupertinoColors.white
                                  : CupertinoColors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  // Priority
                  const Text(
                    'Priority',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildPriorityButton(
                        0,
                        'None',
                        CupertinoColors.systemGrey,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        1,
                        'Low',
                        CupertinoColors.systemBlue,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        2,
                        'Med',
                        CupertinoColors.systemOrange,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityButton(
                        3,
                        'High',
                        CupertinoColors.systemRed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Due Date
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.calendar),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate == null
                                ? 'Add Due Date'
                                : DateFormat(
                                    'MMM d, yyyy',
                                  ).format(selectedDate!),
                          ),
                        ],
                      ),
                    ),
                    onPressed: () => _showDatePicker(context),
                  ),
                  const SizedBox(height: 24),
                  // Delete Button
                  CupertinoButton(
                    color: CupertinoColors.destructiveRed,
                    child: const Text('Delete Todo'),
                    onPressed: () {
                      controller.deleteTodo(widget.todo.id);
                      Get.back();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityButton(int priority, String label, Color color) {
    final isSelected = selectedPriority == priority;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedPriority = priority);
          HapticFeedback.selectionClick();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? CupertinoColors.white : CupertinoColors.black,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.systemBackground,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Clear'),
                  onPressed: () {
                    setState(() => selectedDate = null);
                    Get.back();
                  },
                ),
                CupertinoButton(
                  child: const Text('Done'),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: selectedDate ?? DateTime.now(),
                onDateTimeChanged: (date) {
                  setState(() => selectedDate = date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
