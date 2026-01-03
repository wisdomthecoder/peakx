import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/controllers/controller.dart';
import 'package:peakx/theme.dart';

// -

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
