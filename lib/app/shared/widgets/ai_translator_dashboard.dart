import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AiTranslatorDashboard extends StatelessWidget {
  final String? selectedFeature;
  final bool showMenuButton;
  final VoidCallback? onMenuTap;
  final void Function(String feature)? onFeatureTap;

  const AiTranslatorDashboard({
    super.key,
    this.selectedFeature,
    this.showMenuButton = true,
    this.onMenuTap,
    this.onFeatureTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 14) / 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (showMenuButton)
                  Builder(
                    builder: (ctx) => IconButton(
                      onPressed:
                          onMenuTap ?? () => Scaffold.of(ctx).openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                      color: AppTheme.primary,
                      iconSize: 25,
                    ),
                  )
                else
                  const SizedBox(width: 42),
                const Spacer(),
                _ActionButton(
                  icon: Icons.graphic_eq_rounded,
                  onTap: () {},
                  backgroundColor: const Color(0xffEEF0FF),
                  iconColor: AppTheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'AI Translator',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Fast, accurate translation in over 100\nlanguages powered by advanced AI.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 28),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                _FeatureTile(
                  width: cardWidth,
                  title: 'Text',
                  icon: const Text(
                    'T',
                    style: TextStyle(
                      fontSize: 34,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                  selected: selectedFeature == 'Text',
                  onTap: () => onFeatureTap?.call('Text'),
                ),
                _FeatureTile(
                  width: cardWidth,
                  title: 'Voice',
                  icon: const Icon(
                    Icons.mic_rounded,
                    size: 34,
                    color: AppTheme.primary,
                  ),
                  selected: selectedFeature == 'Voice',
                  onTap: () => onFeatureTap?.call('Voice'),
                ),
                _FeatureTile(
                  width: cardWidth,
                  title: 'Camera',
                  icon: const Icon(
                    Icons.camera_alt_rounded,
                    size: 34,
                    color: AppTheme.primary,
                  ),
                  selected: selectedFeature == 'Camera',
                  onTap: () => onFeatureTap?.call('Camera'),
                ),
                _FeatureTile(
                  width: cardWidth,
                  title: 'Import',
                  icon: const Icon(
                    Icons.image_outlined,
                    size: 34,
                    color: AppTheme.primary,
                  ),
                  selected: selectedFeature == 'Import',
                  onTap: () => onFeatureTap?.call('Import'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final double width;
  final String title;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.width,
    required this.title,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: selected ? 4 : 2,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: width,
          height: 128,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppTheme.primary : const Color(0xffE8E9F2),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(height: 14),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppTheme.primary : AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color iconColor;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}
