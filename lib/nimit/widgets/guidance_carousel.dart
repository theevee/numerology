import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../theme.dart';

/// One card of a day / month / year guidance carousel.
class GuidanceSlide {
  /// e.g. 'Personal Day', 'Moon in Leo', 'Day Pillar'.
  final String label;

  /// Big mark on the left: a number, glyph, emoji or pillar characters.
  final String badge;

  /// e.g. 'Today', 'December', '2026'.
  final String caption;
  final String body;

  /// Optional bold line above [body].
  final String? theme;

  /// Each card has its own colour so day, month and year read apart.
  final Color color;

  /// Opens the full guidance; null when there is nothing more to show.
  final VoidCallback? onTap;

  /// Font size for [badge]; smaller for wide badges such as two characters.
  final double badgeSize;

  const GuidanceSlide({
    required this.label,
    required this.badge,
    required this.caption,
    required this.body,
    this.theme,
    required this.color,
    this.onTap,
    this.badgeSize = 38,
  });
}

/// Swipeable cards for the day, month and year, with page dots.
class GuidanceCarousel extends StatefulWidget {
  final List<GuidanceSlide> slides;

  /// The selected day. When it changes, the carousel slides back to the Day
  /// card (the first) so the new day's guidance is in view.
  final DateTime day;

  /// Shown in place of the first slide's card, e.g. a calendar's own
  /// detailed card for the selected day.
  final Widget? dayCard;

  const GuidanceCarousel({
    super.key,
    required this.slides,
    required this.day,
    this.dayCard,
  });

  @override
  State<GuidanceCarousel> createState() => _GuidanceCarouselState();
}

class _GuidanceCarouselState extends State<GuidanceCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  int _page = 0;

  @override
  void didUpdateWidget(GuidanceCarousel old) {
    super.didUpdateWidget(old);
    if (widget.day != old.day && _page != 0 && _controller.hasClients) {
      _controller.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _card(int i) {
    if (i == 0 && widget.dayCard != null) return widget.dayCard!;
    final s = widget.slides[i];
    return GestureDetector(
      onTap: s.onTap,
      // Keep carousel cards short; tapping opens the full text.
      child: GuidanceSlideCard(slide: s, maxBodyLines: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // A PageView needs a fixed height, so lay every card out invisibly
        // at page width: the stack takes the tallest card's height and the
        // carousel fills it, with no empty space under short text.
        LayoutBuilder(
          builder: (context, c) {
            final cardWidth = c.maxWidth * _controller.viewportFraction - 10;
            return Stack(
              children: [
                for (var i = 0; i < widget.slides.length; i++)
                  Visibility(
                    visible: false,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: SizedBox(
                      width: c.maxWidth,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(width: cardWidth, child: _card(i)),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: PageView.builder(
                    controller: _controller,
                    padEnds: false,
                    itemCount: widget.slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    // Every card fills the page, so all cards share the
                    // tallest card's height.
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _card(i),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? NimitColors.gold : NimitColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The card face of a [GuidanceSlide]; also used on its own, stacked, on the
/// Guidance screen.
class GuidanceSlideCard extends StatelessWidget {
  final GuidanceSlide slide;

  /// Cuts the description off with an ellipsis after this many lines; null
  /// shows it all.
  final int? maxBodyLines;

  const GuidanceSlideCard({super.key, required this.slide, this.maxBodyLines});

  @override
  Widget build(BuildContext context) {
    final s = slide;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          s.color.withValues(alpha: 0.10),
          NimitColors.card,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: s.color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.badge,
                style: TextStyle(
                  fontFamily: kSerif,
                  fontFamilyFallback: const [
                    ...kSerifFallback,
                    'Apple Symbols',
                  ],
                  fontSize: s.badgeSize,
                  height: 1.1,
                  color: s.color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.label, style: NimitText.section),
                    Text(s.caption, style: NimitText.caption),
                  ],
                ),
              ),
              // Hints that the card opens the full guidance.
              if (s.onTap != null) Icon(Icons.chevron_right, color: s.color),
            ],
          ),
          const SizedBox(height: 10),
          if (s.theme != null)
            Text(
              s.theme!,
              style: NimitText.body.copyWith(
                color: NimitColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          Text(
            s.body,
            maxLines: maxBodyLines,
            overflow: maxBodyLines == null ? null : TextOverflow.ellipsis,
            style: NimitText.body,
          ),
        ],
      ),
    );
  }
}
