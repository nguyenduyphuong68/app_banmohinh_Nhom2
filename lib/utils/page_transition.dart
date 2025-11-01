import 'package:flutter/material.dart';

/// Hiệu ứng chuyển trang mượt giữa các màn hình.
class PageTransition extends PageRouteBuilder {
  final Widget page;
  final AxisDirection direction;
  final Duration duration;

  PageTransition({
    required this.page,
    this.direction = AxisDirection.right,
    this.duration = const Duration(milliseconds: 300),
  }) : super(
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const curve = Curves.easeInOut;

            // Slide ngang
            if (direction == AxisDirection.left || direction == AxisDirection.right) {
              final begin = Offset(direction == AxisDirection.right ? 1.0 : -1.0, 0.0);
              final end = Offset.zero;
              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(position: animation.drive(tween), child: child);
            }

            // Slide dọc
            if (direction == AxisDirection.up || direction == AxisDirection.down) {
              final begin = Offset(0.0, direction == AxisDirection.up ? 1.0 : -1.0);
              final end = Offset.zero;
              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(position: animation.drive(tween), child: child);
            }

            // Mặc định: hiệu ứng mờ dần
            return FadeTransition(opacity: animation, child: child);
          },
        );
}
