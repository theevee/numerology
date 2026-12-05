import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../theme.dart';

/// For name fields: numerology reads Latin letters only, so typing any other
/// script (such as Khmer) or digits is blocked. Accented Latin letters are
/// fine, as are spaces, hyphens, apostrophes and full stops.
final List<TextInputFormatter> latinNameInput = [
  FilteringTextInputFormatter.allow(
    RegExp(r"[\p{Script=Latin}\s'’.\-]", unicode: true),
  ),
];

class NimitCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  const NimitCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: color ?? NimitColors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: NimitColors.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8C6A3F).withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Switches to the next or previous tab on a horizontal swipe.
class SwipeTabs extends StatelessWidget {
  final int selected;
  final int count;
  final ValueChanged<int> onChanged;
  final Widget child;

  const SwipeTabs({
    super.key,
    required this.selected,
    required this.count,
    required this.onChanged,
    required this.child,
  });

  /// Minimum fling speed, in logical pixels per second, to count as a swipe.
  static const minVelocity = 250.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < minVelocity) return;
        // Swipe left (negative velocity) goes to the next tab.
        final next = selected + (v < 0 ? 1 : -1);
        if (next >= 0 && next < count) onChanged(next);
      },
      child: child,
    );
  }
}

/// The pill-style segmented tabs used at the top of each detail screen.
class SegmentTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const SegmentTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NimitColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: NimitColors.border),
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: i == selected
                        ? NimitColors.gold
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: i == selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: i == selected ? Colors.white : NimitColors.inkSoft,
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

/// Underlined text tabs for sections inside a screen or tab, quieter than
/// the gold [SegmentTabs] above them.
class UnderlineTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: NimitColors.border)),
      ),
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: i == selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: i == selected
                              ? NimitColors.goldDeep
                              : NimitColors.inkMuted,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3,
                      decoration: BoxDecoration(
                        color: i == selected
                            ? NimitColors.goldDeep
                            : Colors.transparent,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scaffold for the detail screens: back chevron, centred title, segment tabs.
class DetailScaffold extends StatelessWidget {
  final String title;
  final List<String>? tabs;
  final int selectedTab;
  final ValueChanged<int>? onTabChanged;
  final Widget body;
  final Widget? background;
  final List<Widget>? actions;

  const DetailScaffold({
    super.key,
    required this.title,
    required this.body,
    this.tabs,
    this.selectedTab = 0,
    this.onTabChanged,
    this.background,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (background != null) Positioned.fill(child: background!),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, size: 28),
                        color: NimitColors.ink,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: NimitText.title,
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: actions == null ? null : Row(children: actions!),
                      ),
                    ],
                  ),
                ),
                if (tabs != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: SegmentTabs(
                      labels: tabs!,
                      selected: selectedTab,
                      onChanged: onTabChanged ?? (_) {},
                    ),
                  ),
                // Keep content clear of the system navigation bar.
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: tabs == null || onTabChanged == null
                        ? body
                        : SwipeTabs(
                            selected: selectedTab,
                            count: tabs!.length,
                            onChanged: onTabChanged!,
                            child: body,
                          ),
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

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final button = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: onPressed == null
            ? null
            : const LinearGradient(
                colors: [Color(0xFFD4B07A), Color(0xFFB98E55)],
              ),
        color: onPressed == null ? NimitColors.goldSoft : null,
        boxShadow: [
          BoxShadow(
            color: NimitColors.goldDeep.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class TagChip extends StatelessWidget {
  final String label;
  final Color color;
  const TagChip(this.label, {super.key, this.color = NimitColors.teal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Color.lerp(color, Colors.black, 0.25),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  const SectionTitle(
    this.text, {
    super.key,
    this.trailing,
    this.padding = const EdgeInsets.only(top: 20, bottom: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Text(text, style: NimitText.section)),
          ?trailing,
        ],
      ),
    );
  }
}

/// Rounded gradient square with an icon: the feature tiles on Home.
/// Whether [s] starts with a zodiac sign (U+2648 Aries … U+2653 Pisces).
/// False only where colour emoji can't be drawn (the store screenshot
/// renderer); emoji badges (U+1F000 and up) then show their icon instead.
bool kDrawEmoji = true;

bool _isZodiacSign(String s) =>
    s.isNotEmpty && s.runes.first >= 0x2648 && s.runes.first <= 0x2653;

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final String? text;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 54,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.25)!, color],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: text != null && (kDrawEmoji || text!.runes.first < 0x1F000)
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.12),
              // Tints emoji white like the icons. Zodiac sign emoji are a
              // white glyph on a coloured disc: keep only the bright glyph.
              child: ColorFiltered(
                colorFilter: _isZodiacSign(text!)
                    ? const ColorFilter.matrix([
                        0, 0, 0, 0, 255, //
                        0, 0, 0, 0, 255, //
                        0, 0, 0, 0, 255, //
                        3, 3, 3, 0, -2040,
                      ])
                    : const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.42,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
            )
          : Icon(icon, color: Colors.white, size: size * 0.48),
    );
  }
}

/// Small circle with a soft tint, used for list leading icons.
class TintCircle extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final Color color;
  final double size;

  const TintCircle({
    super.key,
    this.icon,
    this.text,
    this.color = NimitColors.gold,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: text != null
          ? Text(
              text!,
              style: TextStyle(
                color: color,
                fontSize: size * 0.42,
                fontWeight: FontWeight.w600,
              ),
            )
          : Icon(icon, color: color, size: size * 0.5),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TintCircle(icon: icon, size: 64),
            const SizedBox(height: 16),
            Text(title, style: NimitText.section),
            const SizedBox(height: 6),
            Text(message, style: NimitText.body, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// EN / ខ្មែរ pill that switches the app language.
/// [onDark] styles it for a photo or dark background (intro screen);
/// otherwise it suits the light cream pages.
class LanguageToggle extends StatelessWidget {
  final AppState state;
  final bool onDark;
  const LanguageToggle({super.key, required this.state, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final idle = onDark ? const Color(0xFFF3E7D3) : NimitColors.inkSoft;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: onDark
            ? NimitColors.nightDeep.withValues(alpha: 0.55)
            : NimitColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: onDark ? const Color(0x55F3E7D3) : NimitColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in AppState.languages.entries)
            GestureDetector(
              onTap: () => state.setLanguage(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: e.key == state.language
                      ? NimitColors.gold
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  e.key == 'en' ? 'EN' : e.value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: e.key == state.language ? Colors.white : idle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
