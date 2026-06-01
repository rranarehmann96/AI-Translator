import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import 'sidebar_menu.dart';

class PremiumInfoPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> highlights;
  final String primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  const PremiumInfoPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.highlights,
    this.primaryActionLabel = 'Back to Home',
    this.onPrimaryAction,
  });

  static const Color _background = Color(0xffF5F5FA);
  static const Color _primary = Color(0xff4128D9);
  static const Color _primaryLight = Color(0xff5E43F2);
  static const Color _primaryDark = Color(0xff2E1AB0);
  static const Color _textDark = Color(0xff20202A);
  static const Color _textMuted = Color(0xff6B6D78);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SidebarMenu(),
      backgroundColor: _background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final topHeight =
              (constraints.maxHeight * 0.38).clamp(250.0, 320.0).toDouble();
          const overlap = 54.0;

          return Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: _background),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topHeight,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_primaryLight, _primaryDark],
                    ),
                    borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(48)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Builder(
                                builder: (context) => IconButton(
                                  onPressed: () =>
                                      Scaffold.of(context).openDrawer(),
                                  icon: const Icon(Icons.menu),
                                  color: Colors.white,
                                  iconSize: 28,
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  'AI Translator',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  shape: BoxShape.circle,
                                ),
                                child:
                                    Icon(icon, color: Colors.white, size: 20),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 13,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 22),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topHeight - overlap,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: _background,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(78),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ...highlights.map(
                        (highlight) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HighlightCard(
                            title: highlight,
                            textColor: _textDark,
                            mutedColor: _textMuted,
                            accent: _primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: onPrimaryAction ??
                            () => Get.offAllNamed(AppRoutes.home),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          primaryActionLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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

class _HighlightCard extends StatelessWidget {
  final String title;
  final Color textColor;
  final Color mutedColor;
  final Color accent;

  const _HighlightCard({
    required this.title,
    required this.textColor,
    required this.mutedColor,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Smooth Figma-style layout',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
