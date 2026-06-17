import 'package:flutter/material.dart';
import '../theme/summer_theme.dart';

class DuoCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color shadowColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;

  const DuoCard({
    Key? key,
    required this.child,
    this.backgroundColor = Colors.white,
    this.shadowColor = SummerTheme.cardShadowColor,
    this.borderColor = SummerTheme.textDark,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 32.0,
    this.borderWidth = 3.0,
    this.shadowOffset = 4.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: shadowOffset > 0
            ? [
                BoxShadow(
                  color: shadowColor,
                  offset: Offset(0, shadowOffset),
                  blurRadius: 0, // Sombra dura
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
