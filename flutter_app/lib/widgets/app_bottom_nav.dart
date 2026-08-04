import 'package:flutter/material.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_colors.dart';

/// Persistent bottom nav shown on Home, Recognition, History, Settings.
/// currentIndex should match: 0 Home, 1 Learn, 2 Scan, 3 History, 4 Settings.
/// Learn (1) is pushed on top of the current screen (like Help/Profile)
/// rather than tab-replacing it — Learn Signs has no bottom nav of its own,
/// so there's no "active" state to manage once you're on it.
///
/// Custom-built rather than a stock [BottomNavigationBar] so the center
/// "Scan" slot can be a genuinely floating, docked circular button —
/// Flutter's built-in widget has no support for that shape.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const _routes = {
    0: AppRoutes.home,
    2: AppRoutes.recognition,
    3: AppRoutes.history,
    4: AppRoutes.settings,
  };

  static const double _barHeight = 75;
  static const double _scanSize = 64;
  static const double _scanOffset = -20;

  void _onTap(BuildContext context, int index) {
    if (index == 1) {
      Navigator.of(context).pushNamed(AppRoutes.learnSigns);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBg = isDark ? AppColors.navBackground : AppColors.lightNavBackground;
    final inactiveColor =
        isDark ? AppColors.navInactive : AppColors.lightNavInactive;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return SafeArea(
      top: false,
      bottom: true,
      child: SizedBox(
        height: _barHeight,
        child: Stack(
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
                        onTap: () => _onTap(context, 0),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.auto_stories_rounded,
                        inactiveIcon: Icons.auto_stories_outlined,
                        label: 'Learn',
                        active: currentIndex == 1,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, 1),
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
                        onTap: () => _onTap(context, 3),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        activeIcon: Icons.settings_rounded,
                        inactiveIcon: Icons.settings_outlined,
                        label: 'Settings',
                        active: currentIndex == 4,
                        inactiveColor: inactiveColor,
                        onTap: () => _onTap(context, 4),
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
              child: Center(child: _ScanButton(onTap: () => _onTap(context, 2))),
            ),
          ],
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
