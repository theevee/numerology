import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import 'calculate_screen.dart';
import 'guidance_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'profile_switcher.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Start on Home again (on app launch).
  static void resetTab() => _MainShellState._lastIndex = 0;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // Kept across the rebuild that follows a language change.
  static int _lastIndex = 0;
  int _index = _lastIndex;

  void _go(int i) {
    // The centre button opens the profile list instead of a page.
    if (i == NimitNavBar.profiles) {
      ProfileSwitcher.show(context);
      return;
    }
    if (i != _index) AdService.instance.onScreenChange();
    setState(() => _index = _lastIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onOpenReadings: () => _go(1)),
      const GuidanceScreen(),
      const SizedBox(),
      const CalculateScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      // The banner is app-wide, under every screen: see AdBannerFrame.
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NimitNavBar(
        index: _index,
        onTap: _go,
        dark: _index == 4,
      ),
    );
  }
}

class NimitNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final bool dark;

  const NimitNavBar({
    super.key,
    required this.index,
    required this.onTap,
    this.dark = false,
  });

  /// The raised, enlarged centre item: it opens the profile list.
  static const _centre = 2;
  static const profiles = _centre;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.explore_outlined, Icons.explore, 'Guidance'),
    (Icons.people_outline, Icons.people, 'Profiles'),
    (Icons.calculate_outlined, Icons.calculate, 'Calculation'),
    (Icons.more_horiz, Icons.more_horiz, 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final bg = dark ? NimitColors.nightDeep : NimitColors.card;
    final active = dark ? NimitColors.goldSoft : NimitColors.ink;
    final inactive = dark ? const Color(0xFF7D8288) : NimitColors.inkMuted;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: dark ? const Color(0xFF2B323A) : NimitColors.border,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: i == _centre
                      ? _CentreButton(
                          icon: _items[i].$2,
                          label: _items[i].$3,
                          selected: i == index,
                          labelColor: i == index ? active : inactive,
                          ringColor: bg,
                          onTap: () => onTap(i),
                        )
                      : InkResponse(
                          onTap: () => onTap(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                i == index ? _items[i].$2 : _items[i].$1,
                                color: i == index ? active : inactive,
                                size: 24,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _items[i].$3,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: i == index
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: i == index ? active : inactive,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CentreButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color labelColor;
  final Color ringColor;
  final VoidCallback onTap;

  const _CentreButton({
    required this.ringColor,
    required this.icon,
    required this.label,
    required this.selected,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: OverflowBox(
              maxHeight: 80,
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 60,
                height: 60,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: selected
                        ? const [Color(0xFFD9B57E), Color(0xFFA9803F)]
                        : const [Color(0xFFD4B07A), Color(0xFFB98E55)],
                  ),
                  border: Border.all(color: ringColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: NimitColors.goldDeep.withValues(
                        alpha: selected ? 0.45 : 0.3,
                      ),
                      blurRadius: selected ? 16 : 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? NimitColors.goldDeep : labelColor,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
