import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/controllers/controller.dart';
import 'package:peakx/features/focus/focus_controller.dart';
import 'package:peakx/theme.dart';

// -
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
