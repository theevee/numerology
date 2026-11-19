import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../../models/numerology_models.dart';
import '../../services/numerology_calculator.dart';
import '../app_state.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/save_reading.dart';
import 'profile_form.dart';

class CompatibilityScreen extends StatefulWidget {
  const CompatibilityScreen({super.key});

  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> {
  String? _partnerId;

  NumerologyProfile? _partner(AppState state) {
    final others = state.profiles
        .where((p) => p.id != state.active!.id)
        .toList();
    if (others.isEmpty) return null;
    return others.firstWhere(
      (p) => p.id == _partnerId,
      orElse: () => others.first,
    );
  }

  void _addPartner(AppState state) {
    ProfileForm.showSheet(
      context,
      title: 'Add a Person',
      submitLabel: 'Compare',
      onSubmit: (p) async {
        await state.saveProfile(p, makeActive: false);
        if (mounted) setState(() => _partnerId = p.id);
      },
    );
  }

  void _pickPartner(AppState state) {
    final others =
        state.profiles.where((p) => p.id != state.active!.id).toList()..sort(
          (a, b) =>
              a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          // Long lists scroll; the add row stays pinned below them.
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Compare with', style: NimitText.title),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in others)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: NimitColors.goldWash,
                          child: Text(
                            p.fullName[0].toUpperCase(),
                            style: const TextStyle(color: NimitColors.goldDeep),
                          ),
                        ),
                        title: Text(p.fullName),
                        subtitle: Text(
                          'Life Path ${NumerologyCalculator.calculateLifePath(p.birthDate).number}',
                        ),
                        onTap: () {
                          setState(() => _partnerId = p.id);
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: NimitColors.gold,
                  child: Icon(Icons.add, color: Colors.white),
                ),
                title: const Text('Add someone new'),
                onTap: () {
                  Navigator.pop(ctx);
                  _addPartner(state);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.active!;
    final partner = _partner(state);

    return DetailScaffold(
      title: 'Compatibility',
      actions: partner == null
          ? null
          : [
              SaveReadingButton(
                kind: ReadingKind.compatibility,
                title:
                    '${me.fullName.split(' ').first} & ${partner.fullName.split(' ').first}',
                summary:
                    '${NumerologyCalculator.evaluateCompatibility(me, partner).harmonyScore}% harmony',
              ),
            ],
      body: partner == null
          ? EmptyState(
              icon: Icons.favorite_border,
              title: 'Who would you like to compare?',
              message:
                  'Add a partner, family member, colleague or friend to see how your numbers work together.',
              action: GoldButton(
                label: 'Add a person',
                icon: Icons.add,
                expand: false,
                onPressed: () => _addPartner(state),
              ),
            )
          : _Body(
              me: me,
              partner: partner,
              onChangePartner: () => _pickPartner(state),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  final NumerologyProfile me;
  final NumerologyProfile partner;
  final VoidCallback onChangePartner;

  const _Body({
    required this.me,
    required this.partner,
    required this.onChangePartner,
  });

  static const _kinds = [
    ('Romantic', Icons.favorite_border, NimitColors.rose),
    ('Family', Icons.home_outlined, NimitColors.jade),
    ('Business', Icons.work_outline, NimitColors.amber),
    ('Friends', Icons.people_outline, NimitColors.teal),
  ];

  @override
  Widget build(BuildContext context) {
    final a = NumerologyCalculator.evaluateCompatibility(me, partner);
    final strengths = _strengths[a.level]!;
    final myName = me.fullName.trim().split(RegExp(r'\s+')).first;
    final theirName = partner.fullName.trim().split(RegExp(r'\s+')).first;
    final myBase = NumerologyCalculator.toSingleDigitBase(a.lifePath1);
    final theirBase = NumerologyCalculator.toSingleDigitBase(a.lifePath2);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        SectionTitle(
          'You & ${partner.fullName.split(' ').first}',
          padding: const EdgeInsets.only(top: 4, bottom: 10),
          trailing: TextButton(
            onPressed: onChangePartner,
            child: const Text(
              'Change',
              style: TextStyle(color: NimitColors.goldDeep),
            ),
          ),
        ),
        NimitCard(
          child: Row(
            children: [
              _Person(profile: me, lifePath: a.lifePath1),
              const Expanded(
                child: Icon(Icons.favorite, color: NimitColors.gold, size: 22),
              ),
              _Person(profile: partner, lifePath: a.lifePath2),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NimitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Compatibility Score', style: NimitText.section),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ScoreRing(score: a.harmonyScore),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TagChip(
                          _levelLabel(a.level),
                          color: _levelColor(a.level),
                        ),
                        const SizedBox(height: 8),
                        Text(a.summary, style: NimitText.body),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle('How You Work Together'),
        NimitCard(child: Text(a.relationshipDynamics, style: NimitText.body)),
        const SectionTitle('Advice'),
        NimitCard(
          color: NimitColors.goldWash,
          child: Text(a.advice, style: NimitText.body),
        ),
        const SectionTitle('By Relationship'),
        for (final (i, (label, icon, color)) in _kinds.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _KindCard(
              label: label,
              icon: icon,
              color: color,
              brings: [
                (myName, a.lifePath1, _roles[myBase]![i].$1),
                (theirName, a.lifePath2, _roles[theirBase]![i].$1),
              ],
              strengths: strengths[i].take(2).toList(),
              focus: _needs(
                i,
                myName,
                _roles[myBase]![i].$2,
                theirName,
                _roles[theirBase]![i].$2,
              ),
            ),
          ),
      ],
    );
  }

  static String _levelLabel(CompatibilityLevel l) => switch (l) {
    CompatibilityLevel.soulmate => 'Deep Harmony',
    CompatibilityLevel.harmonious => 'Harmonious',
    CompatibilityLevel.complementary => 'Complementary',
    CompatibilityLevel.challenging => 'Growth Pairing',
  };

  static Color _levelColor(CompatibilityLevel l) => switch (l) {
    CompatibilityLevel.soulmate => NimitColors.rose,
    CompatibilityLevel.harmonious => NimitColors.jade,
    CompatibilityLevel.complementary => NimitColors.teal,
    CompatibilityLevel.challenging => NimitColors.amber,
  };

  /// What each Life Path brings (.$1) and needs (.$2) in a romantic,
  /// family, business and friendship bond, in that order.
  static const Map<int, List<(String, String)>> _roles = {
    1: [
      ('Bold devotion', 'room to lead'),
      ('Protective drive', 'respect for their independence'),
      ('Vision and initiative', 'clear authority over their part'),
      ('Courage and adventure', 'space to do their own thing'),
    ],
    2: [
      ('Tender attentiveness', 'reassurance and gentleness'),
      ('Keeping the peace', 'to feel appreciated'),
      ('Diplomacy and detail', 'a calm, cooperative pace'),
      ('Loyal listening', 'kindness when you disagree'),
    ],
    3: [
      ('Playful affection', 'fun, laughter and compliments'),
      ('Joy and laughter', 'freedom to express their feelings'),
      ('Ideas and charm with people', 'creative room'),
      ('Humour and energy', 'someone who enjoys their stories'),
    ],
    4: [
      ('Steady commitment', 'reliability and routine'),
      ('Stability and planning', 'order at home'),
      ('Systems and follow-through', 'realistic plans'),
      ('Dependability', 'plans made in advance'),
    ],
    5: [
      ('Excitement and passion', 'freedom and variety'),
      ('Fresh experiences', 'not too many rules'),
      ('Adaptability and sales energy', 'variety and movement'),
      ('Spontaneous adventures', 'space without guilt'),
    ],
    6: [
      ('Devoted care', 'to feel needed and appreciated'),
      ('Warmth and responsibility', 'help sharing the load'),
      ('Service and loyalty', 'a mission they believe in'),
      ('Generous support', 'care given back to them'),
    ],
    7: [
      ('Depth and quiet loyalty', 'trust and time alone'),
      ('Calm and wisdom', 'privacy'),
      ('Analysis and expertise', 'time to think things through'),
      ('Meaningful conversations', 'low-key time together'),
    ],
    8: [
      ('Strength and provision', 'respect for their ambitions'),
      ('Security and direction', 'recognition for their efforts'),
      ('Ambition and money sense', 'measurable goals'),
      ('Motivation and generosity', 'friends who share their drive'),
    ],
    9: [
      ('Compassion and romance', 'a shared higher purpose'),
      ('Tolerance and forgiveness', 'room to help others too'),
      ('Big-picture purpose', 'work that matters'),
      ('Acceptance and wisdom', 'open-minded company'),
    ],
  };

  static const _kindTips = [
    'Make time for that, and the romance stays alive.',
    'Keep both in mind and home stays a calm place.',
    'Agree on this early, before money or deadlines are on the line.',
    'Give each other that and the friendship lasts.',
  ];

  static String _needs(
    int kind,
    String me,
    String myNeed,
    String them,
    String theirNeed,
  ) {
    final tip = _kindTips[kind];
    if (myNeed == theirNeed) return 'You both need $myNeed. $tip';
    return '$me needs $myNeed, and $them needs $theirNeed. $tip';
  }

  static const Map<CompatibilityLevel, List<List<String>>> _strengths = {
    CompatibilityLevel.soulmate: [
      [
        'Natural emotional understanding',
        'Shared values and dreams',
        'Deep loyalty',
      ],
      [
        'Warm, effortless bond',
        'Mutual care and protection',
        'Shared traditions',
      ],
      ['Aligned vision', 'Complementary skills', 'High trust'],
      ['Easy companionship', 'Shared sense of humour', 'Lifelong potential'],
    ],
    CompatibilityLevel.harmonious: [
      ['Mutual respect', 'Shared values', 'Emotional support'],
      [
        'Supportive home life',
        'Respect for each other\'s space',
        'Steady affection',
      ],
      ['Good communication', 'Similar work ethic', 'Reliable follow-through'],
      ['Fun together', 'Honest conversations', 'Common interests'],
    ],
    CompatibilityLevel.complementary: [
      [
        'You fill each other\'s gaps',
        'Balanced strengths',
        'Room to grow together',
      ],
      [
        'Different gifts that help the family',
        'Learning from each other',
        'Patient care',
      ],
      ['Complementary skill sets', 'Wider perspective', 'Balanced risk-taking'],
      [
        'New experiences through each other',
        'Mutual curiosity',
        'Gentle support',
      ],
    ],
    CompatibilityLevel.challenging: [
      [
        'Strong attraction of opposites',
        'Big growth potential',
        'Lessons in patience',
      ],
      [
        'Builds understanding across differences',
        'Teaches compromise',
        'Resilient ties',
      ],
      [
        'Healthy challenge to ideas',
        'Covers each other\'s blind spots',
        'Clear roles help',
      ],
      [
        'Honest, stimulating debates',
        'Broadens your world',
        'Rewarding with effort',
      ],
    ],
  };
}

class _KindCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final List<(String, int, String)> brings;
  final List<String> strengths;
  final String focus;

  const _KindCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.brings,
    required this.strengths,
    required this.focus,
  });

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(icon: icon, color: color, size: 36),
              const SizedBox(width: 12),
              Text(label, style: NimitText.section),
            ],
          ),
          const SizedBox(height: 12),
          for (final (name, number, gift) in brings)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  TintCircle(text: '$number', color: color, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$name brings ',
                            style: const TextStyle(color: NimitColors.inkSoft),
                          ),
                          TextSpan(
                            text: gift.toLowerCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: NimitColors.ink,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final s in strengths) TagChip(s, color: color)],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  focus,
                  style: NimitText.body.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  final NumerologyProfile profile;
  final int lifePath;
  const _Person({required this.profile, required this.lifePath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: NimitColors.cream,
              border: Border.all(color: NimitColors.goldSoft, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              profile.fullName.trim()[0].toUpperCase(),
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 24,
                color: NimitColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile.fullName.split(' ').first,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: NimitColors.ink,
            ),
          ),
          Text('Life Path $lifePath', style: NimitText.caption),
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  final int score;
  const _ScoreRing({required this.score});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score / 100),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(v),
          child: Center(
            child: Text(
              '${(v * 100).round()}%',
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 22,
                color: NimitColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(5);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = NimitColors.creamDeep,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = NimitColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}
