import 'package:flutter/material.dart';

import '../main.dart';

class CategoryButton extends StatelessWidget {
  final String text;
  final bool aktif;
  final VoidCallback onTap;

  const CategoryButton({
    super.key,
    required this.text,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin: const EdgeInsets.only(right: 8),

        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),

        decoration: BoxDecoration(
          color: aktif ? cocoa : Colors.white,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: khaki),
        ),

        child: Text(
          text,

          style: TextStyle(
            color: aktif ? Colors.white : espresso,

            fontWeight: FontWeight.w600,

            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
