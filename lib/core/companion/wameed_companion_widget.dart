import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class WameedCompanionWidget extends StatefulWidget {
  final String mood;
  final int bond;
  final VoidCallback? onTap;
  final double size;

  const WameedCompanionWidget({
    super.key,
    required this.mood,
    required this.bond,
    this.onTap,
    this.size = 76,
  });

  @override
  State<WameedCompanionWidget> createState() => _WameedCompanionWidgetState();
}

class _WameedCompanionWidgetState extends State<WameedCompanionWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dy = (_controller.value - 0.5) * 6;
          return Transform.translate(
            offset: Offset(0, dy),
            child: child,
          );
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                c.secondary.withValues(alpha: 0.9),
                c.primary,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.45),
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
            border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 2),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
                    SizedBox(width: 10),
                    CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
                  ],
                ),
                const SizedBox(height: 5),
                Container(
                  width: 12,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
