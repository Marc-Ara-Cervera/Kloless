import 'dart:io';

void main() async {
  final dir = Directory(r'c:\Users\arace\proyectos\Caloget\lib\screens');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));

  final colorReplacements = {
    r'AppTheme.primary': r'SummerTheme.pinkWatermelon',
    r'AppTheme.background': r'Colors.white',
    r'AppTheme.onBackground': r'Colors.black87',
    r'AppTheme.onSurfaceVariant': r'Colors.black54',
    r'AppTheme.surfaceContainerHigh': r'SummerTheme.blueOcean.withOpacity(0.2)',
    r'AppTheme.surface': r'Colors.white',
    r'AppTheme.secondaryContainer': r'SummerTheme.yellowSunshine',
    r'AppTheme.onSecondaryContainer': r'SummerTheme.orangeSunset',
    r'AppTheme.onSurface': r'Colors.black87',
    r'AppTheme.onPrimary': r'Colors.white',
    r'AppTheme.error': r'Colors.red',
    r'AppTheme.onError': r'Colors.white',
  };

  for (final file in files) {
    var content = await file.readAsString();

    if (content.contains("import '../theme/app_theme.dart';")) {
      content = content.replaceAll("import '../theme/app_theme.dart';", "import '../theme/summer_theme.dart';\nimport 'package:lottie/lottie.dart';");
    } else if (!content.contains("import 'package:lottie/lottie.dart';")) {
      content = content.replaceAll("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport 'package:lottie/lottie.dart';\nimport '../theme/summer_theme.dart';");
    }

    colorReplacements.forEach((old, newColor) {
      content = content.replaceAll(old, newColor);
    });

    content = content.replaceAll(r'const CircularProgressIndicator()', r"Lottie.asset('assets/animation.json')");
    content = content.replaceAll(r'CircularProgressIndicator()', r"Lottie.asset('assets/animation.json')");

    await file.writeAsString(content);
  }
  print("Basic replacements done.");
}
