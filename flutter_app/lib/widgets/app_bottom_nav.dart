import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/routes/app_routes.dart';
import '../core/routes/scan_flow.dart';
import '../core/theme/app_colors.dart';

/// Persistent bottom nav shown on Home, Recognition, History, Settings.
/// currentIndex should match: 0 Home, 1 Learn, 2 Scan, 3 History, 4 Settings.
/// Learn (1) is pushed on top of the current screen (like Help/Profile)
/// rather than tab-replacing it — Learn Signs has no bottom nav of its own,
/// so there's no "active" state to manage once you're on it. Scan (2) goes
/// through [navigateToScan] rather than a direct route — it needs a
/// session + camera-permission check first (see scan_flow.dart).
///
/// Custom-built rather than a stock [BottomNavigationBar] so the center
/// "Scan" slot can be a genuinely floating, docked circular button —
/// Flutter's built-in widget has no support for that shape.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const _routes = {
    0: AppRoutes.home,
    3: AppRoutes.history,
    4: AppRoutes.settings,
  };

  static const double _barHeight = 75;
  static const double _scanSize = 64;
  static const double _scanOffset = -20;

  Future<void> _onTap(BuildContext context, WidgetRef ref, int index) async {
    if (index == 1) {
      Navigator.of(context).pushNamed(AppRoutes.learnSigns);
      return;
    }
    if (index == 2) {
      await navigateToScan(context, ref);
      return;
    }
    if (index == currentIndex) return;
    final route = _routes[index];
    if (route != null) {
      Navigator.of(context).pushReplacementNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ref access is scoped to a Consumer here (rather than making this
    // whole widget a ConsumerWidget) — it's only ever needed inside
    // _onTap's Scan branch, not during build itself.
    return Consumer(
      builder: (context, ref, _) => _buildNav(context, ref),
    );
  }

  Widget _buildNav(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBg = isDark ? AppColors.navBackground : AppColors.lightNavBackground;
    final inactiveColor =
        isDark ? AppColors.navInactive : AppColors.lightNavInactive;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    // Windows spans the full viewport width — a centered, capped-width bar
    // reads as a mobile layout stranded in a desktop window. Mobile keeps
    // the cap: an uncapped Row of 5 tabs plus the floating Scan button
    // spreads out awkwardly once the window is much wider than a phone
    // screen.
    final barContent = Stack(
      clipBehavior: Clip.none,
      children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: _barHeight,
                decoration: BoxDecoration(
                  color: navBg,
                  border: Border(
                    top: BorderSide(color: borderColor, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.home_rounded,
                        inactiveIcon: Icons.home_outlined,
                        label: 'Home',
                        active: currentIndex == 0,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, ref, 0),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.auto_stories_rounded,
                        inactiveIcon: Icons.auto_stories_outlined,
                        label: 'Learn',
                        active: currentIndex == 1,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, ref, 1),
                      ),
                    ),
                    // Reserved gap the floating Scan button sits above —
                    // same flex share as the other tabs so Learn/History
                    // stay evenly spaced either side of it.
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.history_rounded,
                        inactiveIcon: Icons.history_outlined,
                        label: 'History',
                        active: currentIndex == 3,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, ref, 3),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.settings_rounded,
                        inactiveIcon: Icons.settings_outlined,
                        label: 'Settings',
                        active: currentIndex == 4,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, ref, 4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: _scanOffset,
              left: 0,
              right: 0,
              child: Center(
                child: _ScanButton(onTap: () => _onTap(context, ref, 2)),
              ),
            ),
      ],
    );

    return SafeArea(
      top: false,
      bottom: true,
      // SizedBox is the outermost sizing wrapper so this widget always
      // reports a fixed _barHeight to the Scaffold — regardless of the
      // loose constraints Scaffold's bottomNavigationBar measurement pass
      // hands down. On mobile, Center/ConstrainedBox nest inside it purely
      // to cap and horizontally center the bar's contents on wide windows;
      // putting Center outermost let it expand to fill whatever height
      // Scaffold offered, which starved the body slot of height. Windows
      // skips the cap entirely so the bar spans the full viewport width.
      child: SizedBox(
        height: _barHeight,
        child: Platform.isWindows
            ? barContent
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: barContent,
                ),
              ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final bool active;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
    required this.active,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.darkPrimary : inactiveColor;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              active ? activeIcon : inactiveIcon,
              key: ValueKey(active),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }
}

class _ScanButton extends StatefulWidget {
  final VoidCallback onTap;

  const _ScanButton({required this.onTap});

  @override
  State<_ScanButton> createState() => _ScanButtonState();
}

class _ScanButtonState extends State<_ScanButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Material(
              color: AppColors.darkPrimary,
              shape: const CircleBorder(),
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.5),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onTap,
                child: const SizedBox(
                  width: AppBottomNav._scanSize,
                  height: AppBottomNav._scanSize,
                  child: Icon(
                    Icons.center_focus_strong,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Scan',
          style: TextStyle(
            color: AppColors.darkPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
