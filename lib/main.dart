import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

// -------------------- MODELS & ENUMS --------------------

enum TaskCategory { spiritual, academic, development, health, other }

class Task {
  final String title;
  final String start;
  final String end;
  final TaskCategory category;
  bool isCompleted;
  String persistenceKey;

  Task({
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    this.isCompleted = false,
    this.persistenceKey = '',
  });
}

// -------------------- DATA --------------------

final Map<String, List<Task>> scheduleData = {
  "Monday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "MTH309/CSC305",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Breakfast Clean Up, WhatsApp",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "MTH309",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "MTH309",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Meeting",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Development",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Lunch, Pause",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Read Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Development/Walk",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "UX Test",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "15min Pause",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Break and Walk",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "AI or Fun",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.other,
    ),
  ],
  "Tuesday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "CSC302/PHY202",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Free",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Development",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Read Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Development/Walk",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "15min Pause",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Break and Walk",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.other,
    ),
  ],
  "Wednesday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "CSC304/CSC301",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Free",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Development",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Read Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Development/Walk",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "UX Test",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Bible Study",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Bible Study",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.other,
    ),
  ],
  "Thursday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "MTH318/CSC303",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Free",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Review",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Development",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Meeting",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Development",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Read Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Development/Walk",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "15min Pause",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Break and Walk",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.other,
    ),
  ],
  "Friday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "CSC307/CSC306",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Free",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "MTH318",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "MTH318",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Development",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Read Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Development/Walk",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Development",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Review",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Prayer",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Prayer",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Golang",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Golang",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Next.Js",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.development,
    ),
  ],
  "Saturday": [
    Task(
      title: "AN 1hr with Jesus",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "BreakkFast",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "User Experience",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "MTH309/PHY202",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.academic,
    ),
    Task(
      title: "Free",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Laundry",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Laundry",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Phone Break",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Next.Js",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Golang",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Free",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Planning",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Visit",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Visit",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Flutter in Prod",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Golang",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.development,
    ),
    Task(
      title: "Golang",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.development,
    ),
  ],
  "Sunday": [
    Task(
      title: "Prayer/QuietTime",
      start: "03:00",
      end: "03:30",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "03:30",
      end: "07:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "07:00",
      end: "08:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "S Service",
      start: "08:00",
      end: "09:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "S Service",
      start: "09:00",
      end: "10:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "S Service",
      start: "10:00",
      end: "11:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "11:00",
      end: "12:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Read Break",
      start: "12:00",
      end: "13:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Relax",
      start: "13:00",
      end: "14:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "Relax",
      start: "14:00",
      end: "15:00",
      category: TaskCategory.health,
    ),
    Task(
      title: "FCS Service",
      start: "15:00",
      end: "16:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "FCS Service",
      start: "16:00",
      end: "17:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "FCS Service",
      start: "17:00",
      end: "18:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "FCS Service",
      start: "18:00",
      end: "19:00",
      category: TaskCategory.spiritual,
    ),
    Task(
      title: "Free",
      start: "19:00",
      end: "20:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "20:00",
      end: "21:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "21:00",
      end: "22:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "22:00",
      end: "23:00",
      category: TaskCategory.other,
    ),
    Task(
      title: "Free",
      start: "23:00",
      end: "00:00",
      category: TaskCategory.other,
    ),
  ],
};

// -------------------- MOTIVATIONAL MESSAGES --------------------

class MotivationService {
  static final Random _rng = Random();

  static final Map<TaskCategory, List<String>> _messages = {
    TaskCategory.spiritual: [
      "🙏 Drawing closer to the divine",
      "✨ Your spirit is being renewed",
      "💫 Faith moves mountains, start here",
      "🕊️ Peace be with you in this moment",
      "E don tey wey you pray like this! 🔥",
      "God dey see your dedication o 🙌",
    ],
    TaskCategory.academic: [
      "📚 Knowledge is power in motion",
      "🎯 Every lesson shapes your future",
      "🧠 Your mind is expanding right now",
      "💡 Excellence is built one class at a time",
      "You go carry first class, I swear! 📖",
      "This reading go pay off, trust me 🎓",
    ],
    TaskCategory.development: [
      "💻 Building the future, one line at a time",
      "🚀 Your code changes lives",
      "⚡ Ship it, iterate, dominate",
      "🔥 Debugging is problem-solving artistry",
      "Guy, you don dey code like senior dev! 👨‍💻",
      "Na you go build the next big thing 🌟",
    ],
    TaskCategory.health: [
      "🥗 Nourishing body, mind, and soul",
      "💪 Rest is productive, embrace it",
      "🌿 Health is wealth, invest wisely",
      "☕ Recharge to perform at your peak",
      "Abeg rest well, no be machine you be 😌",
      "Your body say thank you! 💚",
    ],
    TaskCategory.other: [
      "✨ Life is happening right now",
      "🎨 Free time fuels creativity",
      "🌈 Balance brings brilliance",
      "⭐ Enjoy this moment fully",
      "Na now you fit vibe small 🎵",
      "Cruise control activated! 😎",
    ],
  };

  static String getMotivation(TaskCategory category) {
    final list = _messages[category] ?? _messages[TaskCategory.other]!;
    return list[_rng.nextInt(list.length)];
  }
}

// -------------------- DAY THEMES --------------------

class DayTheme {
  final String title;
  final String emoji;

  const DayTheme(this.title, this.emoji);
}

final Map<String, DayTheme> dayThemes = {
  "Monday": DayTheme("Momentum Monday", "🚀"),
  "Tuesday": DayTheme("Transformation Tuesday", "⚡"),
  "Wednesday": DayTheme("Wisdom Wednesday", "💡"),
  "Thursday": DayTheme("Thrive Thursday", "🌟"),
  "Friday": DayTheme("Flow Friday", "🌊"),
  "Saturday": DayTheme("Soul Saturday", "🎯"),
  "Sunday": DayTheme("Sacred Sunday", "✨"),
};

// -------------------- APP COLORS --------------------

class AppColors {
  static const indigo = CupertinoColors.systemIndigo;
  static const purple = CupertinoColors.systemPurple;
  static const blue = CupertinoColors.systemBlue;
  static const teal = CupertinoColors.systemTeal;
  static const green = CupertinoColors.systemGreen;
  static const pink = CupertinoColors.systemPink;
  static const orange = CupertinoColors.systemOrange;

  static const Map<String, CupertinoDynamicColor> colorOptions = {
    'Indigo': indigo,
    'Purple': purple,
    'Blue': blue,
    'Teal': teal,
    'Green': green,
    'Pink': pink,
    'Orange': orange,
  };
}

// -------------------- CONTROLLER --------------------

void main() async {
  await GetStorage.init();
  runApp(const PeakXApp());
}

class PeakXApp extends StatelessWidget {
  const PeakXApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PeakXController());

    return Obx(
      () => CupertinoApp(
        title: 'PeakX Routine',
        debugShowCheckedModeBanner: false,
        theme: CupertinoThemeData(
          brightness: controller.isDarkMode.value
              ? Brightness.dark
              : Brightness.light,
          primaryColor: controller.primaryColor.value,
          scaffoldBackgroundColor: controller.isDarkMode.value
              ? CupertinoColors.black
              : const Color(0xFFF2F2F7),
        ),
        home: const MainPage(),
      ),
    );
  }
}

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
            icon: Icon(CupertinoIcons.settings),
            activeIcon: Icon(CupertinoIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        if (index == 0) return const ScheduleView();
        if (index == 1) return const FocusTimerView();
        return const SettingsView();
      },
    );
  }
}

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

class FocusTimerView extends StatelessWidget {
  const FocusTimerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PeakXController>();

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text("Focus Timer")),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(
                  () => Text(
                    controller.timerMode.value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: controller.primaryColor.value,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Obx(
                  () => Text(
                    controller.timerString,
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -2,
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CupertinoButton.filled(
                      onPressed: controller.toggleTimer,
                      child: Obx(
                        () => Icon(
                          controller.isTimerRunning.value
                              ? CupertinoIcons.pause_fill
                              : CupertinoIcons.play_fill,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    CupertinoButton(
                      onPressed: controller.resetTimer,
                      child: const Icon(CupertinoIcons.refresh, size: 32),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                CupertinoButton(
                  onPressed: controller.switchTimerMode,
                  child: Obx(
                    () => Text(
                      controller.timerMode.value == "Focus"
                          ? "Switch to Break"
                          : "Switch to Focus",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PeakXController>();

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text("Settings")),
      child: SafeArea(
        child: ListView(
          children: [
            const SizedBox(height: 20),
            CupertinoFormSection.insetGrouped(
              header: const Text("APPEARANCE"),
              children: [
                CupertinoFormRow(
                  prefix: const Row(
                    children: [
                      Icon(CupertinoIcons.moon_fill, size: 20),
                      SizedBox(width: 12),
                      Text("Dark Mode"),
                    ],
                  ),
                  child: Obx(
                    () => CupertinoSwitch(
                      value: controller.isDarkMode.value,
                      onChanged: (_) => controller.toggleDarkMode(),
                    ),
                  ),
                ),
              ],
            ),
            CupertinoFormSection.insetGrouped(
              header: const Text("THEME COLOR"),
              children: AppColors.colorOptions.entries.map((entry) {
                return GestureDetector(
                  onTap: () => controller.changePrimaryColor(entry.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: CupertinoDynamicColor.resolve(
                        CupertinoColors.secondarySystemBackground,
                        context,
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: CupertinoDynamicColor.resolve(
                            CupertinoColors.separator,
                            context,
                          ),
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: entry.value,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(entry.key, style: const TextStyle(fontSize: 16)),
                        const Spacer(),
                        Obx(
                          () => controller.primaryColor.value == entry.value
                              ? Icon(
                                  CupertinoIcons.checkmark_alt,
                                  color: entry.value,
                                  size: 20,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "PeakX Routine v1.0",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: CupertinoDynamicColor.resolve(
                    CupertinoColors.secondaryLabel,
                    context,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
