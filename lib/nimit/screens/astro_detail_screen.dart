import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../l10n/l10n.dart';
import '../services/astrology_insights.dart';
import '../services/astrology_service.dart';
import '../theme.dart';
import '../widgets/chart_wheel.dart';
import '../widgets/common.dart';
import '../widgets/cycle_insight_view.dart';

const _glyphStyle = TextStyle(fontFamilyFallback: ['Apple Symbols']);

/// A planet or point (Sun, Moon, Rising, Mercury...) in a sign, explained:
/// what the placement means, the sign's strengths and challenges, love, work
/// and wellbeing, compatible signs and advice.
class AstroPlacementScreen extends StatelessWidget {
  /// 'Sun', 'Moon', 'Rising', 'Mercury', ...
  final String placement;
  final ZodiacSign sign;

  /// Small line above the title, e.g. 'Your Sun Sign' or 'In the sky now'.
  final String caption;

  /// Degree inside the sign, when known.
  final double? degree;

  /// Extra line for a transit, e.g. which house it lights up.
  final String? note;

  const AstroPlacementScreen({
    super.key,
    required this.placement,
    required this.sign,
    required this.caption,
    this.degree,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final p = AstrologyInsights.placement(placement);
    final s = AstrologyInsights.sign(sign);
    final color = elementColor(sign.element);
    return DetailScaffold(
      title: '$placement in ${sign.name}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Hero(
            color: color,
            symbol: sign.symbol,
            caption: caption,
            title: '$placement in ${sign.name}',
            subtitle: degree == null
                ? sign.dates
                : '${sign.name} ${degree!.floor()}°',
            tags: [
              TagChip(sign.element, color: color),
              TagChip(sign.modality, color: NimitColors.teal),
              TagChip('Ruled by ${sign.ruler}', color: NimitColors.amber),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: 12),
            NimitCard(
              color: NimitColors.goldWash,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 20,
                    color: NimitColors.goldDeep,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(note!, style: NimitText.body)),
                ],
              ),
            ),
          ],
          const SectionTitle('What it means'),
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.meaning, style: NimitText.body),
                const SizedBox(height: 10),
                Text(
                  p.asks,
                  style: const TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontStyle: FontStyle.italic,
                    fontSize: 16,
                    color: NimitColors.goldDeep,
                  ),
                ),
                const SizedBox(height: 14),
                _Line(
                  icon: Icons.wb_sunny_outlined,
                  color: NimitColors.jade,
                  title: 'When it flows',
                  text: p.whenStrong,
                ),
                const SizedBox(height: 12),
                _Line(
                  icon: Icons.cloud_outlined,
                  color: NimitColors.fire,
                  title: 'When it is stressed',
                  text: p.whenStressed,
                ),
              ],
            ),
          ),
          SectionTitle('${sign.name} energy'),
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sign.summary, style: NimitText.body),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final k in sign.keywords) TagChip(k, color: color),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InsightListCard(
            title: 'Strengths',
            icon: Icons.check_circle_outline,
            color: NimitColors.jade,
            items: s.strengths,
          ),
          const SizedBox(height: 12),
          InsightListCard(
            title: 'Challenges',
            icon: Icons.error_outline,
            color: NimitColors.fire,
            items: s.challenges,
          ),
          const SectionTitle('Areas of life'),
          NimitCard(
            child: Column(
              children: [
                _Line(
                  icon: Icons.favorite_outline,
                  color: NimitColors.rose,
                  title: 'Love',
                  text: s.love,
                  circle: true,
                ),
                const SizedBox(height: 14),
                _Line(
                  icon: Icons.work_outline,
                  color: NimitColors.amber,
                  title: 'Work & money',
                  text: s.work,
                  circle: true,
                ),
                const SizedBox(height: 14),
                _Line(
                  icon: Icons.spa_outlined,
                  color: NimitColors.jade,
                  title: 'Wellbeing',
                  text: s.wellbeing,
                  circle: true,
                ),
              ],
            ),
          ),
          const SectionTitle('Compatibility'),
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Flows easily with', style: NimitText.caption),
                const SizedBox(height: 8),
                _SignChips(AstrologyInsights.harmonious(sign)),
                const SizedBox(height: 14),
                const Text('Growth through', style: NimitText.caption),
                const SizedBox(height: 8),
                _SignChips(AstrologyInsights.challenging(sign)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _AdviceCard(text: s.advice),
        ],
      ),
    );
  }
}

/// An aspect between two planets in the birth chart, explained.
class AspectDetailScreen extends StatelessWidget {
  final Aspect aspect;
  const AspectDetailScreen({super.key, required this.aspect});

  static const aspectGlyphs = {
    'Conjunction': '☌',
    'Sextile': '⚹',
    'Square': '□',
    'Trine': '△',
    'Opposition': '☍',
  };

  @override
  Widget build(BuildContext context) {
    final a = aspect;
    final i = AstrologyInsights.aspect(a.name);
    final color = a.harmonious ? NimitColors.water : NimitColors.fire;
    final title = '${a.a.name} ${a.name.toLowerCase()} ${a.b.name}';
    return DetailScaffold(
      title: a.name,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Hero(
            color: color,
            symbol: '${a.a.symbol} ${aspectGlyphs[a.name] ?? ''} ${a.b.symbol}',
            caption: 'Birth chart',
            title: title,
            subtitle: '${a.angle.round()}°',
            tags: [TagChip(a.harmonious ? 'Flowing' : 'Dynamic', color: color)],
          ),
          const SectionTitle('What it means'),
          NimitCard(child: Text(i.meaning, style: NimitText.body)),
          const SizedBox(height: 12),
          NimitCard(
            child: Column(
              children: [
                _Line(
                  icon: Icons.card_giftcard,
                  color: NimitColors.jade,
                  title: 'Gift',
                  text: i.gift,
                  circle: true,
                ),
                const SizedBox(height: 14),
                _Line(
                  icon: Icons.bolt_outlined,
                  color: NimitColors.fire,
                  title: 'Challenge',
                  text: i.challenge,
                  circle: true,
                ),
              ],
            ),
          ),
          const SectionTitle('The planets involved'),
          for (final p in [a.a, a.b])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NimitCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AstroPlacementScreen(
                      placement: p.name,
                      sign: p.sign,
                      caption: 'Birth chart',
                      degree: p.degreeInSign,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TintCircle(
                      text: p.symbol,
                      color: elementColor(p.sign.element),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.name} in ${p.sign.name}',
                            style: NimitText.section,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AstrologyInsights.placement(p.name).meaning,
                            style: NimitText.body,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: NimitColors.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 2),
          _AdviceCard(text: i.tip),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final Color color;
  final String symbol;
  final String caption;
  final String title;
  final String subtitle;
  final List<Widget> tags;

  const _Hero({
    required this.color,
    required this.symbol,
    required this.caption,
    required this.title,
    required this.subtitle,
    required this.tags,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: 0.08),
          NimitColors.card,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 84),
            height: 84,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  symbol,
                  style: _glyphStyle.copyWith(fontSize: 34, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(caption, style: NimitText.caption),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: kSerif,
              fontFamilyFallback: kSerifFallback,
              fontSize: 22,
              color: NimitColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: NimitText.caption),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: tags,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool circle;

  const _Line({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (circle)
          TintCircle(icon: icon, color: color, size: 40)
        else
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, color: color, size: 20),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: NimitText.section.copyWith(color: color)),
              const SizedBox(height: 2),
              Text(text, style: NimitText.body),
            ],
          ),
        ),
      ],
    );
  }
}

class _SignChips extends StatelessWidget {
  final List<ZodiacSign> signs;
  const _SignChips(this.signs);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final s in signs)
          TagChip('${s.symbol} ${tr(s.name)}', color: elementColor(s.element)),
      ],
    );
  }
}

class _AdviceCard extends StatelessWidget {
  final String text;
  const _AdviceCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      color: NimitColors.goldWash,
      child: Column(
        children: [
          const Text('Advice', style: NimitText.caption),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: kSerif,
              fontFamilyFallback: kSerifFallback,
              fontStyle: FontStyle.italic,
              fontSize: 17,
              height: 1.4,
              color: NimitColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
