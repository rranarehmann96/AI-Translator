import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// English input box — Figma grey card, live typing.
class FigmaSourceTextCard extends StatelessWidget {
  final String language;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback? onSpeak;
  final VoidCallback? onClear;
  final Widget? languageLabel;

  const FigmaSourceTextCard({
    super.key,
    required this.language,
    required this.controller,
    required this.focusNode,
    this.onSpeak,
    this.onClear,
    this.languageLabel,
  });

  static const _blue = Color(0xff0A35DA);
  static const _bg = Color(0xffF5F6FA);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onSpeak,
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.volume_up_rounded, size: 18, color: _blue),
                      const SizedBox(width: 8),
                      languageLabel ??
                          Text(
                            language,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff6B6D78),
                            ),
                          ),
                    ],
                  ),
                ),
                const Spacer(),
                if (onClear != null)
                  InkWell(
                    onTap: onClear,
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xff6B6D78)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('figma_source_field'),
              controller: controller,
              focusNode: focusNode,
              maxLines: null,
              minLines: 2,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: Color(0xff20202A),
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: 'Type or paste text to translate...',
                hintStyle: TextStyle(
                  color: Color(0xffB6B8C5),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, __) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${value.text.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xffB6B8C5),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Portuguese output box — Figma white card + shadow.
class FigmaTargetTextCard extends StatelessWidget {
  final String language;
  final String text;
  final int charCount;
  final VoidCallback? onSpeak;
  final VoidCallback? onCopy;

  const FigmaTargetTextCard({
    super.key,
    required this.language,
    required this.text,
    this.charCount = 0,
    this.onSpeak,
    this.onCopy,
  });

  static const _blue = Color(0xff0A35DA);

  @override
  Widget build(BuildContext context) {
    final isEmpty = text.isEmpty || text == 'Translation will appear here...';
    final count = charCount > 0 ? charCount : (isEmpty ? 0 : text.length);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onSpeak,
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.volume_up_rounded, size: 18, color: _blue),
                      const SizedBox(width: 8),
                      Text(
                        language,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff6B6D78),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Icon(Icons.star_rounded, size: 20, color: Color(0xffDDA615)),
                const SizedBox(width: 10),
                if (onCopy != null)
                  InkWell(
                    onTap: onCopy,
                    child: const Icon(Icons.copy_rounded, size: 18, color: Color(0xff6B6D78)),
                  ),
                const SizedBox(width: 10),
                const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xff6B6D78)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: isEmpty ? const Color(0xffB6B8C5) : const Color(0xff20202A),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(height: 8),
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

/// Reactive language label for source card header.
Widget figmaLanguageLabel(String Function() read) {
  return Obx(
    () => Text(
      read(),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xff6B6D78),
      ),
    ),
  );
}
