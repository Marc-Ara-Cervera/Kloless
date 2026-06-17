import 'dart:io';

void main() async {
  final dir = Directory(r'c:\Users\arace\proyectos\Caloget\lib\screens');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    var content = await file.readAsString();

    content = content.replaceAll('const Center(child: Lottie.asset', 'Center(child: Lottie.asset');
    content = content.replaceAll('const Center(\n                          child: Lottie.asset', 'Center(\n                          child: Lottie.asset');

    await file.writeAsString(content);
  }
  print("Fixes done.");
}
