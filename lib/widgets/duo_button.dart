import 'package:flutter/material.dart';

class DuoButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final IconData? icon;
  final Widget? iconWidget;
  final bool isFullWidth;
  final double height;

  const DuoButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.color,
    required this.shadowColor,
    this.icon,
    this.iconWidget,
    this.isFullWidth = true,
    this.height = 56.0,
  });

  @override
  State<DuoButton> createState() => _DuoButtonState();
}

class _DuoButtonState extends State<DuoButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 6.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuint),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isPressed = false;

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed == null) return;
    _controller.reverse();
    if (!_isPressed) {
      _isPressed = true;
      widget.onPressed!();
    }
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    return GestureDetector(
      onTapDown: isDisabled ? null : _onTapDown,
      onTapUp: isDisabled ? null : _onTapUp,
      onTapCancel: isDisabled ? null : _onTapCancel,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final dy = _animation.value;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Container(
              height: widget.height,
              width: widget.isFullWidth ? double.infinity : null,
              padding: widget.isFullWidth ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isDisabled ? Colors.grey : widget.color,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: isDisabled
                    ? []
                    : [
                        BoxShadow(
                          color: widget.shadowColor,
                          offset: Offset(0, 6.0 - dy),
                          blurRadius: 0,
                        ),
                      ],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.iconWidget != null) ...[
                      widget.iconWidget!,
                      const SizedBox(width: 8),
                    ] else if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.text.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
