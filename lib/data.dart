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
