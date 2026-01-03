import 'package:flutter/cupertino.dart';

// -------------------- MODELS & ENUMS --------------------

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

// ------
