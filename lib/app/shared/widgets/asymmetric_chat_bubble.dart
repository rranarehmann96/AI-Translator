import 'package:flutter/material.dart';

/// User message (right, blue): 16/16/16/4 corners.
class UserChatBubble extends StatelessWidget {
  final String text;

  const UserChatBubble({super.key, required this.text});

  static const _blue = Color(0xff0A35DA);
  static const _radius = Radius.circular(16);
  static const _tail = Radius.circular(4);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(left: 48, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.only(
            topLeft: _radius,
            topRight: _radius,
            bottomLeft: _radius,
            bottomRight: _tail,
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}

/// Reply message (left, grey): 4/16/16/16 corners.
class ReplyChatBubble extends StatelessWidget {
  final String text;
  final bool isPlaceholder;

  const ReplyChatBubble({
    super.key,
    required this.text,
    this.isPlaceholder = false,
  });

  static const _bg = Color(0xffF0F1F6);
  static const _radius = Radius.circular(16);
  static const _tail = Radius.circular(4);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(right: 48, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: const BorderRadius.only(
            topLeft: _tail,
            topRight: _radius,
            bottomLeft: _radius,
            bottomRight: _radius,
          ),
          border: isPlaceholder
              ? Border.all(color: const Color(0xffE2E4EC))
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isPlaceholder ? const Color(0xff9A9CA8) : const Color(0xff20202A),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}
