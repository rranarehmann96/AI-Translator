import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Figma-style translation body used by voice, camera, and import screens.
class FigmaTranslationPanel extends StatelessWidget {
  final Widget sourceSection;
  final Widget targetSection;
  final EdgeInsetsGeometry padding;
  final double gap;

  const FigmaTranslationPanel({
    super.key,
    required this.sourceSection,
    required this.targetSection,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.gap = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          sourceSection,
          SizedBox(height: gap),
          targetSection,
        ],
      ),
    );
  }
}

/// One card in the panel - speaker + language, actions, text, count.
class FigmaTranslationSection extends StatelessWidget {
  final String language;
  final String text;
  final bool isSource;
  final int charCount;
  final VoidCallback? onSpeak;
  final VoidCallback? onClear;
  final VoidCallback? onCopy;
  final Widget? inputChild;
  final Widget? languageLabel;
  final Color? backgroundColor;

  const FigmaTranslationSection({
    super.key,
    required this.language,
    required this.text,
    required this.isSource,
    this.charCount = 0,
    this.onSpeak,
    this.onClear,
    this.onCopy,
    this.inputChild,
    this.languageLabel,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xff0A35DA);
    final count = inputChild != null ? charCount : (text.isEmpty ? 0 : text.length);
    final surface = backgroundColor ?? (isSource ? AppTheme.softSurface : Colors.white);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSource ? 0.04 : 0.06),
            blurRadius: isSource ? 14 : 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onSpeak,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.volume_up_rounded, size: 18, color: blue),
                        const SizedBox(width: 8),
                        languageLabel ??
                            Text(
                              language,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff6B6D78),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                if (!isSource) ...[
                  const Icon(Icons.star_rounded, size: 20, color: Color(0xffB67A08)),
                  const SizedBox(width: 10),
                  if (onCopy != null)
                    InkWell(
                      onTap: onCopy,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.copy_rounded, size: 18, color: Color(0xff6B6D78)),
                      ),
                    ),
                  const SizedBox(width: 10),
                  const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xff6B6D78)),
                ],
                if (isSource && onClear != null)
                  InkWell(
                    onTap: onClear,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.close_rounded, size: 18, color: Color(0xff6B6D78)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            inputChild ??
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: text.isEmpty ? const Color(0xffB6B8C5) : const Color(0xff20202A),
                  ),
                ),
            if (count > 0) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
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
      ),
    );
  }
}
