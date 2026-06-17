import 'package:flutter/material.dart';

class DuoPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final bool slideFromBottom;

  DuoPageRoute({required this.child, this.slideFromBottom = false})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide transition: starts from offscreen (right or bottom) and moves to zero.
            final begin = slideFromBottom ? const Offset(0.0, 1.0) : const Offset(1.0, 0.0);
            const end = Offset.zero;
            
            // Duolingo-style spring overshoot curve for entering screens
            const curve = Curves.easeOutBack;

            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            // Scale transition: slightly expands from 96% to 100%
            var scaleTween = Tween<double>(begin: 0.96, end: 1.0).chain(CurveTween(curve: Curves.easeOutCubic));
            var scaleAnimation = animation.drive(scaleTween);

            return SlideTransition(
              position: offsetAnimation,
              child: ScaleTransition(
                scale: scaleAnimation,
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 550),
          reverseTransitionDuration: const Duration(milliseconds: 350),
        );
}
