import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:peakx/controllers/controller.dart';
import 'package:peakx/features/focus/focus_view.dart';
import 'package:peakx/features/schedule_view.dart';
import 'package:peakx/features/settings_view.dart' hide FocusTimerView;
import 'package:peakx/features/todo/todo_view.dart';

// -
// -------------------- UI --------------------

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PeakXController>();

    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.list_bullet),
            activeIcon: Icon(CupertinoIcons.list_bullet),
            label: 'Routine',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.timer),
            activeIcon: Icon(CupertinoIcons.timer),
            label: 'Focus',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.checkmark_alt_circle),
            activeIcon: Icon(CupertinoIcons.timer),
            label: 'Todo',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.money_dollar_circle),
            label: 'Finance',
          ), // NEW
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            activeIcon: Icon(CupertinoIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        if (index == 0) return const ScheduleView();
        if (index == 1) return const FocusTimerView();
        if (index == 2) return const TodoView();
        return const SettingsView();
      },
    );
  }
}
