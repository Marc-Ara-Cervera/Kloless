import 'package:flutter/material.dart';
import '../theme/summer_theme.dart';

class DuoTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final String obscuringCharacter;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Color activeBorderColor;
  final Color inactiveBorderColor;
  final Color activeShadowColor;
  final Color inactiveShadowColor;
  final Color backgroundColor;
  final int maxLines;

  const DuoTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.focusNode,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.suffixIcon,
    this.prefixIcon,
    this.activeBorderColor = SummerTheme.tertiary,
    this.inactiveBorderColor = SummerTheme.textDark,
    this.activeShadowColor = SummerTheme.tertiaryShadow,
    this.inactiveShadowColor = SummerTheme.cardShadowColor,
    this.backgroundColor = Colors.white,
    this.maxLines = 1,
  });

  @override
  State<DuoTextField> createState() => _DuoTextFieldState();
}

class _DuoTextFieldState extends State<DuoTextField> with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);

    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 3.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuint),
    );

    if (_focusNode.hasFocus) {
      _isFocused = true;
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
    if (_focusNode.hasFocus) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final dy = _animation.value;
        final currentBorderColor = _isFocused ? widget.activeBorderColor : widget.inactiveBorderColor;
        final currentShadowColor = _isFocused ? widget.activeShadowColor : widget.inactiveShadowColor;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.labelText != null) ...[
              Text(
                widget.labelText!,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: SummerTheme.textDark,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Transform.translate(
              offset: Offset(0, dy),
              child: Container(
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: currentBorderColor,
                    width: 3.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: currentShadowColor,
                      offset: Offset(0, 4.0 - dy),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscureText,
                  obscuringCharacter: widget.obscuringCharacter,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  maxLines: widget.maxLines,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: SummerTheme.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: TextStyle(
                      color: SummerTheme.textGrey.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w600,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: InputBorder.none,
                    prefixIcon: widget.prefixIcon,
                    suffixIcon: widget.suffixIcon,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6), // Space for shadow sink down offset
          ],
        );
      },
    );
  }
}
