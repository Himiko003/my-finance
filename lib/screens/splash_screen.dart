import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Calm, finite launch animation that transitions smoothly into [child].
class SplashTransitionGate extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const SplashTransitionGate({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 950),
  });

  @override
  State<SplashTransitionGate> createState() => _SplashTransitionGateState();
}

class _SplashTransitionGateState extends State<SplashTransitionGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  bool _showChild = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _showChild = true;
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        setState(() {
          _showChild = true;
        });
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slide,
            child: child,
          ),
        );
      },
      child: _showChild
          ? KeyedSubtree(
              key: const ValueKey('app_home'),
              child: widget.child,
            )
          : _SplashContent(
              key: const ValueKey('app_splash'),
              controller: _controller,
              fadeAnimation: _fadeAnimation,
              scaleAnimation: _scaleAnimation,
            ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  final AnimationController controller;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;

  const _SplashContent({
    super.key,
    required this.controller,
    required this.fadeAnimation,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = AppTokens.pageBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedColor = AppTokens.textMuted(context);
    final badgeBg = AppTokens.appBarBadgeBg(context);
    final badgeFg = AppTokens.appBarBadgeFg(context);
    final isDark = AppTokens.isDark(context);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(
              scale: scaleAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                        border: isDark
                            ? Border.all(
                                color: AppTokens.gold.withValues(alpha: 0.35),
                              )
                            : null,
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: badgeFg,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'MyFinance',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Menyiapkan ringkasan keuangan...',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 140,
                      child: AnimatedBuilder(
                        animation: controller,
                        builder: (context, _) {
                          return ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusSm),
                            child: LinearProgressIndicator(
                              value: controller.value,
                              minHeight: 4,
                              backgroundColor: isDark
                                  ? AppTokens.darkInput
                                  : Colors.black.withValues(alpha: 0.08),
                              color: AppTokens.gold,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
