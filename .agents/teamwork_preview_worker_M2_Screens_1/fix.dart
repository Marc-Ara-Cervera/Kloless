import 'dart:io';

void main() async {
  final dir = Directory(r'c:\Users\arace\proyectos\Caloget\lib\screens');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    var content = await file.readAsString();

    content = content.replaceAll('SummerTheme.pinkWatermelonContainer', 'SummerTheme.yellowSunshine');
    content = content.replaceAll('Colors.whiteContainer', 'Colors.black87');
    content = content.replaceAll('Colors.redContainer', 'Colors.red.withOpacity(0.1)');
    content = content.replaceAll('Colors.whiteVariant', 'Colors.grey.shade200');
    content = content.replaceAll('Colors.grey.shade400Variant', 'Colors.grey.shade300');

    await file.writeAsString(content);
  }
  print("Fixes done.");
}
