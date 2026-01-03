import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:peakx/data/types_and_data.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/theme.dart';

// -

class PeakXController extends GetxController {
  final box = GetStorage();
  var selectedTab = 0.obs;

  // Theme Settings
  var isDarkMode = false.obs;
  var primaryColor = AppColors.indigo.obs;

  // Schedule State
  var todayTasks = <Task>[].obs;
  var currentTaskIndex = (-1).obs;
  var currentDayName = "".obs;
  var currentDateDisplay = "".obs;
  var selectedDate = DateTime.now().obs;
  var dayProgress = 0.0.obs;

  // Card State
  var isCardExpanded = false.obs;

  // Timer State
  var timerValue = 1500.obs;
  var isTimerRunning = false.obs;
  var timerMode = "Focus".obs;
  Timer? _scheduleTimer;
  Timer? _focusTimer;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    loadTodayTasks();
    _startScheduleClock();
  }

  @override
  void onClose() {
    _scheduleTimer?.cancel();
    _focusTimer?.cancel();
    super.onClose();
  }

  void _loadSettings() {
    isDarkMode.value = box.read('darkMode') ?? false;
    final colorName = box.read('primaryColor') ?? 'Indigo';
    primaryColor.value = AppColors.colorOptions[colorName] ?? AppColors.indigo;
  }

  void toggleDarkMode() {
    isDarkMode.value = !isDarkMode.value;
    box.write('darkMode', isDarkMode.value);
  }

  void changePrimaryColor(String colorName) {
    primaryColor.value = AppColors.colorOptions[colorName] ?? AppColors.indigo;
    box.write('primaryColor', colorName);
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  void loadTodayTasks() {
    final now = selectedDate.value;
    currentDateDisplay.value = DateFormat('MMM d, yyyy').format(now);
    currentDayName.value = DateFormat('EEEE').format(now);

    final dayKey = currentDayName.value;
    final rawTasks = scheduleData[dayKey] ?? [];

    todayTasks.value = rawTasks.map((templateTask) {
      final dateKey = DateFormat('yyyyMMdd').format(now);
      final persistenceKey =
          "task_${dateKey}_${dayKey}_${templateTask.title}_${templateTask.start}";

      return Task(
        title: templateTask.title,
        start: templateTask.start,
        end: templateTask.end,
        category: templateTask.category,
        isCompleted: box.read(persistenceKey) ?? false,
        persistenceKey: persistenceKey,
      );
    }).toList();

    updateCurrentTaskStatus();
    calculateDayProgress();
  }

  void changeDay(int offset) {
    selectedDate.value = selectedDate.value.add(Duration(days: offset));
    loadTodayTasks();
  }

  void updateCurrentTaskStatus() {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    int foundIndex = -1;
    for (int i = 0; i < todayTasks.length; i++) {
      final task = todayTasks[i];
      final startMins = _toMinutes(task.start);
      final endMins = _toMinutes(task.end);
      final effectiveEnd = endMins == 0 ? 1440 : endMins;

      if (currentMinutes >= startMins && currentMinutes < effectiveEnd) {
        foundIndex = i;
        break;
      }
    }
    currentTaskIndex.value = foundIndex;
  }

  void calculateDayProgress() {
    if (todayTasks.isEmpty) {
      dayProgress.value = 0.0;
      return;
    }

    final completed = todayTasks.where((t) => t.isCompleted).length;
    dayProgress.value = completed / todayTasks.length;
  }

  void _startScheduleClock() {
    _scheduleTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (DateFormat('EEEE').format(DateTime.now()) != currentDayName.value) {
        selectedDate.value = DateTime.now();
        loadTodayTasks();
      } else {
        updateCurrentTaskStatus();
      }
    });
  }

  void toggleTask(int index) {
    final task = todayTasks[index];
    task.isCompleted = !task.isCompleted;
    box.write(task.persistenceKey, task.isCompleted);
    todayTasks.refresh();
    calculateDayProgress();
  }

  void toggleCardExpansion() {
    isCardExpanded.value = !isCardExpanded.value;
  }

  int _toMinutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // Timer Logic
  void toggleTimer() {
    if (isTimerRunning.value) {
      _focusTimer?.cancel();
      isTimerRunning.value = false;
    } else {
      isTimerRunning.value = true;
      _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (timerValue.value > 0) {
          timerValue.value--;
        } else {
          _focusTimer?.cancel();
          isTimerRunning.value = false;
        }
      });
    }
  }

  void resetTimer() {
    _focusTimer?.cancel();
    isTimerRunning.value = false;
    timerValue.value = timerMode.value == "Focus" ? 1500 : 300;
  }

  void switchTimerMode() {
    _focusTimer?.cancel();
    isTimerRunning.value = false;
    if (timerMode.value == "Focus") {
      timerMode.value = "Break";
      timerValue.value = 300;
    } else {
      timerMode.value = "Focus";
      timerValue.value = 1500;
    }
  }

  String get timerString {
    final minutes = (timerValue.value / 60).floor();
    final seconds = timerValue.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
