import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/controllers/controller.dart';
import 'package:peakx/data/types_and_data.dart';

import 'package:peakx/views/widgets.dart';

// -
// -------------------- UI --------------------

class ScheduleView extends StatelessWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PeakXController>();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          Obx(() {
            final theme =
                dayThemes[controller.currentDayName.value] ??
                DayTheme("Your Day", "✨");
            return CupertinoSliverNavigationBar(
              largeTitle: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(theme.emoji),
                  const SizedBox(width: 8),
                  Text(theme.title),
                ],
              ),
              leading: CupertinoButton(
                padding: EdgeInsets.zero,
                child: Icon(CupertinoIcons.chevron_left),
                onPressed: () => controller.changeDay(-1),
              ),
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                child: Icon(CupertinoIcons.chevron_right),
                onPressed: () => controller.changeDay(1),
              ),
              backgroundColor: CupertinoDynamicColor.resolve(
                CupertinoColors.systemBackground,
                context,
              ).withOpacity(0.9),
            );
          }),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  controller.getGreeting(),
                  style: TextStyle(
                    fontSize: 14,
                    color: CupertinoDynamicColor.resolve(
                      CupertinoColors.secondaryLabel,
                      context,
                    ),
                  ),
                ),

                Obx(
                  () => Text(
                    controller.currentDateDisplay.value,
                    style: TextStyle(
                      fontSize: 13,
                      color: CupertinoDynamicColor.resolve(
                        CupertinoColors.tertiaryLabel,
                        context,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const CurrentTaskCard(),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Obx(() {
            if (controller.todayTasks.isEmpty) {
              return const SliverFillRemaining(
                child: Center(child: Text("No tasks for today")),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final task = controller.todayTasks[index];
                final isCurrent = controller.currentTaskIndex.value == index;

                return TimelineItem(
                  task: task.obs.value,
                  isCurrent: isCurrent,
                  onToggle: () => controller.toggleTask(index),
                );
              }, childCount: controller.todayTasks.length),
            );
          }),
          const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
        ],
      ),
    );
  }
}
