import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:peakx/features/todo/todo_controller.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';

class TodoView extends StatelessWidget {
  const TodoView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TodoController());

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Todos'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.ellipsis_circle),
          onPressed: () => _showOptionsMenu(context),
        ),
      ),
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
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
                      children: ['All', ...controller.categories].map((
                        category,
                      ) {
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
                              controller.selectedCategory.value == 'All'
                                  ? 'No todos yet'
                                  : 'No todos in this category',
                              style: const TextStyle(
                                fontSize: 18,
                                color: CupertinoColors.systemGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tap + to create one',
                              style: TextStyle(
                                fontSize: 14,
                                color: CupertinoColors.systemGrey2,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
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
          // Floating Action Button
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  _showAddTodoSheet(context);
                },
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        CupertinoColors.activeBlue,
                        CupertinoColors.systemIndigo,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: CupertinoColors.activeBlue.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    CupertinoIcons.add,
                    color: CupertinoColors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ],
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
    Get.bottomSheet(
      const AddTodoSheet(),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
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
        onTap: () {
          HapticFeedback.selectionClick();
          Get.bottomSheet(
            EditTodoSheet(todo: todo),
            isScrollControlled: true,
            isDismissible: true,
            enableDrag: true,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.secondarySystemBackground,
              context,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: CupertinoDynamicColor.resolve(
                CupertinoColors.separator,
                context,
              ).withOpacity(0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => controller.toggleTodo(todo.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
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
                        fontWeight: FontWeight.w600,
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: todo.isCompleted
                            ? CupertinoColors.systemGrey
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
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (todo.priority > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(todo.priority),
                              borderRadius: BorderRadius.circular(6),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGrey5,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            todo.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (todo.dueDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _isOverdue(todo.dueDate!)
                                  ? CupertinoColors.systemRed.withOpacity(0.1)
                                  : CupertinoColors.systemGrey6,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CupertinoIcons.calendar,
                                  size: 11,
                                  color: _isOverdue(todo.dueDate!)
                                      ? CupertinoColors.systemRed
                                      : CupertinoColors.systemGrey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('MMM d').format(todo.dueDate!),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: _isOverdue(todo.dueDate!)
                                        ? CupertinoColors.systemRed
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: CupertinoColors.systemGrey3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isOverdue(DateTime dueDate) {
    return dueDate.isBefore(DateTime.now()) &&
        !DateUtils.isSameDay(dueDate, DateTime.now());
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
