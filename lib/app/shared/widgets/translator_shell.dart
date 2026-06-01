import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'asymmetric_wave_clipper.dart';
import 'sidebar_menu.dart';

class TranslatorShell extends StatelessWidget {
  final String title;
  final Widget heroContent;
  final Widget bodyContent;
  final Widget? trailing;
  final Widget? heroFooter;
  final double heroHeight;
  final double bodyOverlap;
  final bool showDrawer;
  final Color bodyBackgroundColor;

  const TranslatorShell({
    super.key,
    required this.title,
    required this.heroContent,
    required this.bodyContent,
    this.trailing,
    this.heroFooter,
    this.heroHeight = 371,
    this.bodyOverlap = 0,
    this.showDrawer = true,
    this.bodyBackgroundColor = AppTheme.bodyBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: showDrawer ? const SidebarMenu() : null,
      backgroundColor: AppTheme.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxH = constraints.maxHeight;
          final maxTopHeight = math.max(280.0, maxH * 0.52);
          final topHeight = heroHeight.clamp(280.0, maxTopHeight).toDouble();
          final overlap = bodyOverlap.clamp(0.0, topHeight - 1).toDouble();

          return Stack(
            fit: StackFit.expand,
            children: [
              // Hero Section (Purple Gradient)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topHeight,
                child: _HeroSection(
                  title: title,
                  heroContent: heroContent,
                  trailing: trailing,
                  heroFooter: heroFooter,
                  showDrawer: showDrawer,
                ),
              ),

              // White Body Section
              Positioned(
                top: topHeight - overlap,
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipPath(
                  clipper: const AsymmetricWaveClipper(
                    curveRadius: 38,
                    dropOffset: 26,
                    smoothTransition: 10,
                  ),
                  child: Material(
                    color: bodyBackgroundColor,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: SafeArea(
                                top: false,
                                child: bodyContent,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final String title;
  final Widget heroContent;
  final Widget? trailing;
  final Widget? heroFooter;
  final bool showDrawer;

  const _HeroSection({
    required this.title,
    required this.heroContent,
    required this.trailing,
    required this.heroFooter,
    required this.showDrawer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(56),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(
              top: -72,
              right: -42,
              child: _HeroGlow(
                size: 176,
                color: Color(0x26FFFFFF),
              ),
            ),
            const Positioned(
              left: -58,
              bottom: -54,
              child: _HeroGlow(
                size: 164,
                color: Color(0x1A7BD6FF),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (showDrawer)
                        Builder(
                          builder: (context) => IconButton(
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            icon: const Icon(Icons.menu_rounded),
                            color: Colors.white,
                            iconSize: 25,
                            splashRadius: 24,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              width: 42,
                              height: 42,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 42),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      trailing ??
                          ShellActionButton(
                            icon: Icons.graphic_eq_rounded,
                            onTap: () {},
                          ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: heroContent),
                  if (heroFooter != null) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: heroFooter!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShellActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final BorderRadius borderRadius;

  const ShellActionButton({
    super.key,
    required this.icon,
    this.onTap,
    this.backgroundColor = const Color(0x26FFFFFF),
    this.iconColor = Colors.white,
    this.size = 40,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

typedef LanguageSwitcher = LanguageSwitcherBar;

class LanguageSwitcherBar extends StatelessWidget {
  final String sourceLanguage;
  final String targetLanguage;
  final VoidCallback onSwap;
  final VoidCallback? onSourceTap;
  final VoidCallback? onTargetTap;

  const LanguageSwitcherBar({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.onSwap,
    this.onSourceTap,
    this.onTargetTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onSourceTap,
                borderRadius: BorderRadius.circular(999),
                child: Center(
                  child: Text(
                    sourceLanguage,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Material(
            color: const Color(0xffEEF0FF),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSwap,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.swap_horiz_rounded,
                    color: AppTheme.primary, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Material(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onTargetTap,
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 50,
                  child: Center(
                    child: Text(
                      targetLanguage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TranslateHeroButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool isLoading;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;

  const TranslateHeroButton({
    super.key,
    required this.onTap,
    this.isLoading = false,
    this.alignment = Alignment.centerRight,
    this.padding = const EdgeInsets.only(right: 4),
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: padding,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          elevation: 6,
          shadowColor: Colors.black26,
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.primary),
                    )
                  else
                    const Icon(Icons.translate_rounded,
                        color: AppTheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    isLoading ? 'Translating...' : 'Translate',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _HeroGlow({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.02),
          ],
        ),
      ),
    );
  }
}
