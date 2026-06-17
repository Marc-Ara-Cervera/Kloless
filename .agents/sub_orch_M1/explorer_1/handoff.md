# Reporte de Estrategia para Milestone 1 (M1_Setup)

## 1. Observaciones
- Se ha analizado el archivo `pubspec.yaml` actual, que contiene las dependencias (como `http`, `provider`, etc.) pero le falta la dependencia de `lottie`.
- En la sección `flutter:` de `pubspec.yaml`, no se ha definido el directorio de `assets/` para cargar archivos estáticos como las animaciones.

## 2. Cadena de Lógica
- **Dependencia de Lottie:** Para poder renderizar animaciones Lottie, es necesario añadir el paquete `lottie` en la sección de `dependencies:`.
- **Directorio de Assets:** Para que Flutter pueda encontrar el archivo de animación Lottie (`assets/animation.json`), se debe declarar la carpeta en la sección de `assets:` bajo la directiva `flutter:`.
- **Animación Lottie Mínima:** Lottie requiere un JSON con una estructura específica (`v`, `fr`, `ip`, `op`, `w`, `h`, `layers`). Un JSON con las propiedades mínimas, un tamaño base y sin capas funcionará como un "placeholder" válido sin causar errores.
- **Tema de Verano:** Un tema "vibrant summer" se logra mejor combinando colores cálidos (naranja, amarillo sol) y colores frescos (azul océano). Para las formas personalizadas, una ola (`WavePainter` extendiendo `CustomPainter`) y un sol (`SunClipPath` extendiendo `CustomClipper`) capturan la esencia del verano y satisfacen los requisitos.

## 3. Estrategia de Implementación (Archivos y Cambios Propuestos)

### A. Modificación en `pubspec.yaml`
Se deben añadir las siguientes líneas:

1. **En `dependencies:`** (línea 43 aprox.):
```yaml
  lottie: ^3.1.3
```

2. **En la sección `flutter:`** (línea 66 aprox.):
```yaml
  assets:
    - assets/
```

### B. Creación del Archivo de Animación Lottie (`assets/animation.json`)
El implementador debe crear la carpeta `assets` en la raíz del proyecto y el archivo `assets/animation.json` con el siguiente contenido (que representa un lienzo vacío válido):
```json
{"v":"5.5.2","fr":60,"ip":0,"op":60,"w":512,"h":512,"nm":"Empty","ddd":0,"assets":[],"layers":[]}
```

### C. Creación del Tema (`lib/theme/summer_theme.dart`)
El implementador debe crear la carpeta `lib/theme` y el archivo `summer_theme.dart` con este código:

```dart
import 'package:flutter/material.dart';

class SummerTheme {
  static const Color primaryColor = Color(0xFFFF9800); // Naranja vibrante
  static const Color secondaryColor = Color(0xFF03A9F4); // Azul océano
  static const Color accentColor = Color(0xFFFFEB3B); // Amarillo sol
  static const Color backgroundColor = Color(0xFFFFF8E1); // Arena cálida

  static ThemeData get themeData {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentColor,
        surface: backgroundColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

// Forma personalizada: Una ola utilizando CustomPaint
class WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = SummerTheme.secondaryColor.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    var path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
        size.width * 0.25, size.height * 0.6, size.width * 0.5, size.height * 0.75);
    path.quadraticBezierTo(
        size.width * 0.75, size.height * 0.9, size.width, size.height * 0.7);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Forma personalizada: Un recorte para el sol utilizando ClipPath
class SunClipPath extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.addOval(Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2,
    ));
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
```

## 4. Caveats
- Se asume que la versión `^3.1.3` de `lottie` es compatible con el SDK de Dart especificado (`^3.11.4`). Si hubiera conflictos de versión, se puede ajustar a la última versión disponible (`lottie: any` temporalmente o actualizando).
- `ColorScheme.background` se ha reemplazado por `ColorScheme.surface` en las últimas versiones de Flutter. He usado `surface` en el código para mantener la compatibilidad y evitar warnings.
- No se han agregado las dependencias en el archivo original, dado que mi labor se limita al análisis en esta fase.

## 5. Conclusión
La estrategia propuesta cubre todas las necesidades de la "M1_Setup": Añade Lottie, define cómo incorporar sus assets, y proporciona una paleta veraniega con herramientas (`CustomPainter`, `ClipPath`) que los desarrolladores pueden emplear para construir las interfaces de usuario.

## 6. Método de Verificación
1. **Compilación y Dependencias:** Una vez implementados los cambios, el implementador ejecutará `flutter pub get`. No deben aparecer errores de resolución de paquetes.
2. **Assets:** Ejecutar la aplicación (por ejemplo con `flutter run` o `flutter test`) debería poder cargar `assets/animation.json` de manera correcta sin lanzar la excepción `AssetNotFoundException`.
3. **Temas y Shapes:** Instanciar `SummerTheme.themeData`, `WavePainter` o `SunClipPath` en cualquier widget visual para confirmar que no existan errores de sintaxis en Dart.
