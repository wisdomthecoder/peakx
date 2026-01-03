import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';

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

class FocusTimerController extends GetxController {
  final box = GetStorage();

  // Timer State
  var timerSeconds = 1500.obs; // 25 mins default
  var remainingSeconds = 1500.obs;
  var isRunning = false.obs;
  var currentPreset = 0.obs;
  var isFullScreen = false.obs;

  // Animation
  var gradientOffset = 0.0.obs;

  // Presets
  var presets = <TimerPreset>[
    TimerPreset(
      name: 'Focus',
      duration: 1500,
      color: CupertinoColors.systemIndigo,
    ), // 25 min
    TimerPreset(
      name: 'Short Break',
      duration: 300,
      color: CupertinoColors.systemGreen,
    ), // 5 min
    TimerPreset(
      name: 'Long Break',
      duration: 900,
      color: CupertinoColors.systemTeal,
    ), // 15 min
    TimerPreset(
      name: 'Deep Work',
      duration: 3600,
      color: CupertinoColors.systemPurple,
    ), // 60 min
  ].obs;

  Timer? _countdownTimer;
  Timer? _gradientTimer;

  @override
  void onInit() {
    super.onInit();
    _loadTimerState();
    _loadCustomPresets();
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
    final savedSeconds = box.read('timer_remaining');
    final savedPreset = box.read('timer_preset') ?? 0;
    final wasRunning = box.read('timer_running') ?? false;
    final savedTimestamp = box.read('timer_timestamp');

    if (savedSeconds != null && savedTimestamp != null) {
      final elapsed =
          DateTime.now().millisecondsSinceEpoch - savedTimestamp as int;
      final elapsedSeconds = elapsed ~/ 1000;

      remainingSeconds.value = max(0, savedSeconds - elapsedSeconds);
      currentPreset.value = savedPreset;
      timerSeconds.value = presets[currentPreset.value].duration;

      if (wasRunning && remainingSeconds.value > 0) {
        isRunning.value = true;
        _startCountdown();
      }
    } else {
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

        // Haptic feedback at certain intervals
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
    _saveCustomPresets();
  }

  void _saveCustomPresets() {
    final customPresets = presets.sublist(4); // Skip default 4
    final json = customPresets.map((p) => p.toJson()).toList();
    box.write('custom_presets', jsonEncode(json));
  }

  void _loadCustomPresets() {
    final saved = box.read('custom_presets');
    if (saved != null) {
      final List decoded = jsonDecode(saved);
      final custom = decoded.map((j) => TimerPreset.fromJson(j)).toList();
      presets.addAll(custom);
    }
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
