import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

import 'package:peakx/controllers/controller.dart';
import 'package:peakx/main_page.dart';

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
      () => GetCupertinoApp(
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
