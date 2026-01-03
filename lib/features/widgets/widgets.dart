import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:peakx/controllers/controller.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/data/types_and_data.dart';

// -
// -------------------- UI --------------------

class CurrentTaskCard extends StatelessWidget {
  const CurrentTaskCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PeakXController>();

    return Obx(() {
      final index = controller.currentTaskIndex.value;
      if (index == -1 || controller.todayTasks.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CupertinoDynamicColor.resolve(
                CupertinoColors.secondarySystemBackground,
                context,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.moon_stars,
                  size: 32,
                  color: controller.primaryColor.value,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "All caught up!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "No active tasks right now",
                        style: TextStyle(
                          fontSize: 14,
                          color: CupertinoDynamicColor.resolve(
                            CupertinoColors.secondaryLabel,
                            context,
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

      final task = controller.todayTasks[index];
      final motivation = MotivationService.getMotivation(task.category);
      final progress = controller.dayProgress.value;

      return GestureDetector(
        onTap: controller.toggleCardExpansion,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(
            horizontal: controller.isCardExpanded.value ? 0 : 16,
          ),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                controller.primaryColor.value.withOpacity(0.8),
                controller.primaryColor.value,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(
              controller.isCardExpanded.value ? 0 : 20,
            ),
            boxShadow: [
              BoxShadow(
                color: controller.primaryColor.value.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      _getCategoryIcon(task.category),
                      color: CupertinoColors.white,
                      size: controller.isCardExpanded.value ? 40 : 28,
                    ),
                    const Spacer(),
                    Icon(
                      controller.isCardExpanded.value
                          ? CupertinoIcons.chevron_compact_down
                          : CupertinoIcons.chevron_compact_up,
                      color: CupertinoColors.white.withOpacity(0.7),
                      size: 20,
                    ),
                  ],
                ),
                SizedBox(height: controller.isCardExpanded.value ? 24 : 16),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 400),
                  style: TextStyle(
                    fontSize: controller.isCardExpanded.value ? 32 : 22,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.white,
                    letterSpacing: -0.5,
                  ),
                  child: Text(task.title),
                ),
                const SizedBox(height: 8),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 400),
                  style: TextStyle(
                    fontSize: controller.isCardExpanded.value ? 18 : 15,
                    color: CupertinoColors.white.withOpacity(0.9),
                  ),
                  child: Text("${task.start} - ${task.end}"),
                ),
                SizedBox(height: controller.isCardExpanded.value ? 24 : 16),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 400),
                  style: TextStyle(
                    fontSize: controller.isCardExpanded.value ? 18 : 15,
                    color: CupertinoColors.white.withOpacity(0.95),
                    fontStyle: FontStyle.italic,
                  ),
                  child: Text(motivation),
                ),
                if (controller.isCardExpanded.value) ...[
                  const SizedBox(height: 32),
                  Text(
                    "Day Progress",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: CupertinoColors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        CupertinoColors.white,
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${(progress * 100).toStringAsFixed(0)}% Complete",
                    style: TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard(
                        context,
                        "Tasks",
                        "${controller.todayTasks.where((t) => t.isCompleted).length}/${controller.todayTasks.length}",
                        CupertinoIcons.checkmark_circle,
                      ),
                      _buildStatCard(
                        context,
                        "Category",
                        _getCategoryName(task.category),
                        _getCategoryIcon(task.category),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: CupertinoColors.white, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CupertinoColors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: CupertinoColors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.spiritual:
        return CupertinoIcons.heart_fill;
      case TaskCategory.academic:
        return CupertinoIcons.book_fill;
      case TaskCategory.development:
        return CupertinoIcons.hammer_fill;
      case TaskCategory.health:
        return CupertinoIcons.leaf_arrow_circlepath;
      case TaskCategory.other:
        return CupertinoIcons.star_fill;
    }
  }

  String _getCategoryName(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.spiritual:
        return "Spiritual";
      case TaskCategory.academic:
        return "Academic";
      case TaskCategory.development:
        return "Dev";
      case TaskCategory.health:
        return "Health";
      case TaskCategory.other:
        return "Other";
    }
  }
}

class TimelineItem extends StatelessWidget {
  final Task task;
  final bool isCurrent;
  final VoidCallback onToggle;

  const TimelineItem({
    super.key,
    required this.task,
    required this.isCurrent,
    required this.onToggle,
  });

  Color _getCategoryColor(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.spiritual:
        return CupertinoColors.systemPurple;
      case TaskCategory.academic:
        return CupertinoColors.systemBlue;
      case TaskCategory.development:
        return CupertinoColors.systemIndigo;
      case TaskCategory.health:
        return CupertinoColors.systemGreen;
      case TaskCategory.other:
        return CupertinoColors.systemGrey;
    }
  }

  IconData _getCategoryIcon(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.spiritual:
        return CupertinoIcons.heart;
      case TaskCategory.academic:
        return CupertinoIcons.book;
      case TaskCategory.development:
        return CupertinoIcons.hammer;
      case TaskCategory.health:
        return CupertinoIcons.leaf_arrow_circlepath;
      case TaskCategory.other:
        return CupertinoIcons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor(task.category);

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(
                task.start,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                  color: isCurrent
                      ? color
                      : CupertinoDynamicColor.resolve(
                          CupertinoColors.secondaryLabel,
                          context,
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent ? color : Colors.transparent,
                  border: Border.all(color: color, width: 2),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? color.withOpacity(0.1)
                      : CupertinoDynamicColor.resolve(
                          CupertinoColors.secondarySystemBackground,
                          context,
                        ),
                  borderRadius: BorderRadius.circular(12),
                  border: isCurrent ? Border.all(color: color, width: 2) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      _getCategoryIcon(task.category),
                      color: color,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isCurrent
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${task.start} - ${task.end}",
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
                    Icon(
                      task.isCompleted
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      color: task.isCompleted ? color : color.withOpacity(0.3),
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
