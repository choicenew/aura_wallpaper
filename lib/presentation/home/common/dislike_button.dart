import 'package:flutter/material.dart';

class DislikeButton extends StatelessWidget {
  final VoidCallback onTap;

  const DislikeButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.thumb_down_off_alt_outlined),
      color: Colors.white,
      iconSize: 28,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black26,
        padding: const EdgeInsets.all(12),
      ),
    );
  }
}
