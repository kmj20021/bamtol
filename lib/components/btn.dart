import 'package:flutter/material.dart';

class Btn extends StatelessWidget {
  final Widget child;
  final Function() onTap;
  final EdgeInsets padding;
  final Color color;
  
  const Btn({
    super.key,
    required this.child,
    required this.onTap,
    this.color = const Color(0xffED7738),
    this.padding = const EdgeInsets.symmetric(vertical: 10, horizontal: 20), //위 아래 좌우 여백
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector( //터치 이벤트 리스너
      onTap: onTap,
      child: ClipRRect( //Rectangle with Rounded Corners
        borderRadius: BorderRadius.circular(7),
        child: Container(
          padding: padding,
          color: color,
          child: child,
        ),
      )
    );
  }
}