import 'package:flutter/material.dart';

class LogoText extends StatelessWidget {
  const LogoText({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'TakeCare',
      style: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
        shadows: [
          Shadow(
            blurRadius: 10,
            color: Colors.blue.withOpacity(0.3),
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}