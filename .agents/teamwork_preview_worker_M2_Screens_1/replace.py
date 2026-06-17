import os
import glob
import re

screens_dir = r"c:\Users\arace\proyectos\Caloget\lib\screens"

# Mapping from AppTheme to SummerTheme/Colors
color_replacements = [
    (r"AppTheme\.primary", r"SummerTheme.pinkWatermelon"),
    (r"AppTheme\.background", r"Colors.white"),
    (r"AppTheme\.onBackground", r"Colors.black87"),
    (r"AppTheme\.onSurfaceVariant", r"Colors.black54"),
    (r"AppTheme\.surfaceContainerHigh", r"SummerTheme.blueOcean.withOpacity(0.2)"),
    (r"AppTheme\.surface", r"Colors.white"),
    (r"AppTheme\.secondaryContainer", r"SummerTheme.yellowSunshine"),
    (r"AppTheme\.onSecondaryContainer", r"SummerTheme.orangeSunset"),
    (r"AppTheme\.onSurface", r"Colors.black87"),
    (r"AppTheme\.onPrimary", r"Colors.white"),
    (r"AppTheme\.error", r"Colors.red"),
    (r"AppTheme\.onError", r"Colors.white"),
]

for filepath in glob.glob(os.path.join(screens_dir, "*.dart")):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # 1. Imports
    if "import '../theme/app_theme.dart';" in content:
        content = content.replace("import '../theme/app_theme.dart';", "import '../theme/summer_theme.dart';\nimport 'package:lottie/lottie.dart';")
    elif "import 'package:lottie/lottie.dart';" not in content:
        content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport 'package:lottie/lottie.dart';\nimport '../theme/summer_theme.dart';")

    # 2. Colors
    for old, new in color_replacements:
        content = re.sub(old, new, content)

    # 3. Lottie
    content = re.sub(r"const CircularProgressIndicator\(\)", r"Lottie.asset('assets/animation.json')", content)
    content = re.sub(r"CircularProgressIndicator\(\)", r"Lottie.asset('assets/animation.json')", content)
    
    # 4. Backgrounds and Clippers
    # If there's a Scaffold with an AppBar, we can wrap the body or add a sun background.
    # Let's add CustomPaint(painter: SunPainter()) as the first child of a Stack in the body if it's not too complex.
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

print("Basic replacements done.")
