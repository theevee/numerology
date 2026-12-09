import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../theme.dart';
import 'art.dart';
import 'common.dart';

/// One tradition Nimit covers, as shown in the About sheet.
class _Topic {
  final String name;
  final String tagline;
  final String about;
  final String inNimit;
  final IconData icon;
  final Color color;
  const _Topic(
    this.name,
    this.tagline,
    this.about,
    this.inNimit,
    this.icon,
    this.color,
  );
}

const _topics = [
  _Topic(
    'Numerology',
    'Numbers & Life Path',
    'Numerology finds meaning in numbers. Your birth date and the letters of '
        'your name each reduce to a number, and every number carries its own '
        'character, strengths and lessons.',
    'Your Life Path, Destiny, Soul Urge and Personality numbers, karmic '
        'lessons, and the personal year, month and day cycles you are moving '
        'through.',
    Icons.tag,
    NimitColors.teal,
  ),
  _Topic(
    'Astrology',
    'Birth Chart & Planetary Influences',
    'Western astrology maps where the Sun, Moon and planets stood at the '
        'moment you were born. Each planet stands for a part of you, and its '
        'sign shows how that part expresses itself.',
    'Your birth chart with the Sun, Moon and planets, what each placement '
        'means, and how today\'s sky touches your chart.',
    Icons.public,
    NimitColors.violet,
  ),
  _Topic(
    'BaZi',
    'Four Pillars & Element Analysis',
    'BaZi, or the Four Pillars of Destiny, is a Chinese system that reads '
        'your birth year, month, day and hour as pairs of characters. Together '
        'they show the balance of the five elements: Wood, Fire, Earth, Metal '
        'and Water.',
    'Your four pillars, your Day Master (the element that stands for you), '
        'your element balance, and the ten-year luck cycles ahead.',
    Icons.grid_view_rounded,
    NimitColors.amber,
  ),
  _Topic(
    'Khmer Metaphysics',
    'Good Days, Calendar & Zodiac',
    'Cambodia\'s own traditions follow the lunar calendar and the twelve-animal '
        'zodiac. They have long been used to choose good days for weddings, '
        'moving house, travel and new beginnings.',
    'Your Khmer zodiac animal, the lunar date, and which days are good or '
        'best avoided for the things you plan.',
    Icons.calendar_month_outlined,
    NimitColors.jade,
  ),
  _Topic(
    'Compatibility',
    'Love, Family & Relationships',
    'Compatibility compares two people\'s Life Path numbers to show where '
        'they flow together and where they may need patience.',
    'Match yourself with a partner, family member or friend and see your '
        'harmony score, your strengths together and the areas to work on.',
    Icons.favorite_border,
    NimitColors.rose,
  ),
  _Topic(
    'I Ching',
    'Ancient divination & daily hexagram',
    'The I Ching, or Book of Changes, is one of the oldest Chinese classics. '
        'You hold a question in mind and cast six lines, which form one of 64 '
        'hexagrams that speak to your situation.',
    'Ask a question and cast a hexagram, read the answer and its changing '
        'lines, and keep past readings to look back on.',
    Icons.wb_sunny_outlined,
    NimitColors.peach,
  ),
];

/// Shows what Nimit is and explains each tradition it covers.
Future<void> showAboutNimit(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: NimitColors.cream,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const Center(child: NimitLogo(height: 72)),
          const SizedBox(height: 16),
          const Text(
            'Nimit is your personal metaphysics companion. Enter your birth '
            'details once, and Nimit brings several traditions together in '
            'one calm, private app to help you understand yourself and choose '
            'your timing.',
            textAlign: TextAlign.center,
            style: NimitText.body,
          ),
          const SectionTitle('What Nimit Covers'),
          for (final t in _topics) ...[
            _TopicCard(topic: t),
            const SizedBox(height: 12),
          ],
          const SectionTitle('Good to Know'),
          const NimitCard(
            child: Text(
              'Your profiles and readings stay on your device. Nimit is free '
              'and supported by ads from Google AdMob. It is meant for '
              'reflection and guidance, not as a replacement for professional '
              'advice.',
              style: NimitText.body,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TopicCard extends StatelessWidget {
  final _Topic topic;
  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: topic.icon, color: topic.color, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(topic.name, style: NimitText.section),
                    Text(topic.tagline, style: NimitText.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(topic.about, style: NimitText.body),
          const SizedBox(height: 10),
          Text(
            'In Nimit',
            style: NimitText.caption.copyWith(
              color: topic.color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(topic.inNimit, style: NimitText.body),
        ],
      ),
    );
  }
}
