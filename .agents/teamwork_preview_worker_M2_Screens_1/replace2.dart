import 'dart:io';

void main() async {
  final dir = Directory(r'c:\Users\arace\proyectos\Caloget\lib\screens');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));

  final colorReplacements = {
    r'AppTheme.primaryContainer': r'SummerTheme.yellowSunshine',
    r'AppTheme.onPrimaryContainer': r'Colors.black87',
    r'AppTheme.primary': r'SummerTheme.pinkWatermelon',
    r'AppTheme.onPrimary': r'Colors.white',
    r'AppTheme.secondaryContainer': r'SummerTheme.yellowSunshine',
    r'AppTheme.onSecondaryContainer': r'SummerTheme.orangeSunset',
    r'AppTheme.secondary': r'SummerTheme.greenPalm',
    r'AppTheme.onSecondary': r'Colors.white',
    r'AppTheme.tertiaryContainer': r'SummerTheme.blueOcean',
    r'AppTheme.onTertiaryContainer': r'Colors.white',
    r'AppTheme.tertiary': r'SummerTheme.pinkWatermelon',
    r'AppTheme.onTertiary': r'Colors.white',
    r'AppTheme.background': r'Colors.white',
    r'AppTheme.onBackground': r'Colors.black87',
    r'AppTheme.surfaceVariant': r'Colors.grey.shade200',
    r'AppTheme.onSurfaceVariant': r'Colors.black54',
    r'AppTheme.surfaceContainerLowest': r'Colors.white',
    r'AppTheme.surfaceContainerHigh': r'SummerTheme.blueOcean.withOpacity(0.2)',
    r'AppTheme.surfaceContainer': r'Colors.white',
    r'AppTheme.surface': r'Colors.white',
    r'AppTheme.onSurface': r'Colors.black87',
    r'AppTheme.outlineVariant': r'Colors.grey.shade300',
    r'AppTheme.outline': r'Colors.grey.shade400',
    r'AppTheme.errorContainer': r'Colors.red.withOpacity(0.1)',
    r'AppTheme.onErrorContainer': r'Colors.red',
    r'AppTheme.error': r'Colors.red',
    r'AppTheme.onError': r'Colors.white',
  };

  for (final file in files) {
    var content = await file.readAsString();

    colorReplacements.forEach((old, newColor) {
      content = content.replaceAll(old, newColor);
    });

    await file.writeAsString(content);
  }
  print("All AppTheme replacements done.");
}
