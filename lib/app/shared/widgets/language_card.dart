import 'package:flutter/material.dart';

class LanguageCard extends StatelessWidget {
  final String title;
  final String text;
  final bool isSource;
  final int? characterCount;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;
  final VoidCallback? onSpeak;
  final bool isSpeaking;
  final Widget? child;

  const LanguageCard({
    super.key,
    required this.title,
    required this.text,
    required this.isSource,
    this.characterCount,
    this.onCopy,
    this.onClear,
    this.onSpeak,
    this.isSpeaking = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    const activeVolumeColor = Color(0xff0A35DA);
    final count = characterCount ?? (text.isEmpty ? 0 : text.length);

    Widget leadingWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isSpeaking ? Icons.volume_mute_rounded : Icons.volume_up_rounded,
          size: 18,
          color: activeVolumeColor,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xff6B6D78),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    if (onSpeak != null) {
      leadingWidget = InkWell(
        onTap: onSpeak,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: leadingWidget,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF5F6FA),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              leadingWidget,
              const Spacer(),
              if (!isSource) ...[
                IconButton(
                  icon: const Icon(Icons.star_rounded, size: 20, color: Color(0xffDDA615)),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                ),
                const SizedBox(width: 6),
              ],
              if (onCopy != null) ...[
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xff6B6D78)),
                  onPressed: onCopy,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                ),
                const SizedBox(width: 6),
              ],
              if (onClear != null) ...[
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xff6B6D78)),
                  onPressed: onClear,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                ),
                const SizedBox(width: 6),
              ],
              if (!isSource)
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xff6B6D78)),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child ??
              Text(
                text,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: text.isEmpty ? const Color(0xffB6B8C5) : const Color(0xff20202A),
                ),
              ),
          if (child == null && count > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xffB6B8C5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
