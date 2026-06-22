import 'package:flutter/material.dart';
import 'package:instagram_clone/colors.dart';

class MyButton extends StatelessWidget {
  final String text;
  final Color? color, fontcolor;
  final VoidCallback? onTap;

  const MyButton({
    super.key,
    required this.text,
    this.color,
    this.fontcolor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: blueColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(text, style: TextStyle(fontSize: 18, color: fontcolor)),
        ),
      ),
    );
  }
}
