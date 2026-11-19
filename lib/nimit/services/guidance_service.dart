import 'package:flutter/material.dart';
import '../../services/numerology_calculator.dart';

class GuidanceActivity {
  final IconData icon;
  final String title;
  final String detail;
  const GuidanceActivity(this.icon, this.title, this.detail);
}

class DailyGuidance {
  final int personalDay;
  final String theme;
  final String message;
  final String quote;
  final List<GuidanceActivity> auspicious;
  final List<GuidanceActivity> avoid;
  final String luckyColor;
  final int luckyNumber;

  const DailyGuidance({
    required this.personalDay,
    required this.theme,
    required this.message,
    required this.quote,
    required this.auspicious,
    required this.avoid,
    required this.luckyColor,
    required this.luckyNumber,
  });
}

/// Daily guidance keyed on the numerology Personal Day (1..9).
class GuidanceService {
  static DailyGuidance forPersonalDay(int personalDay) {
    final base = NumerologyCalculator.toSingleDigitBase(personalDay);
    final t = _table[base]!;
    return DailyGuidance(
      personalDay: personalDay,
      theme: t.$1,
      message: t.$2,
      quote: t.$3,
      auspicious: t.$4,
      avoid: t.$5,
      luckyColor: t.$6,
      luckyNumber: base,
    );
  }

  static final Map<
    int,
    (
      String,
      String,
      String,
      List<GuidanceActivity>,
      List<GuidanceActivity>,
      String,
    )
  >
  _table = {
    1: (
      'New Beginnings',
      'A fresh cycle opens today. Take the first step on something that matters to you.',
      'Small steps today create big changes tomorrow.',
      const [
        GuidanceActivity(
          Icons.rocket_launch_outlined,
          'Start a new project',
          'Good for career and growth',
        ),
        GuidanceActivity(
          Icons.record_voice_over_outlined,
          'Pitch an idea',
          'Your confidence is noticed',
        ),
        GuidanceActivity(
          Icons.directions_run,
          'Begin a new habit',
          'Momentum is on your side',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.hourglass_empty,
          'Waiting for permission',
          'Hesitation wastes today\'s energy',
        ),
      ],
      'Red',
    ),
    2: (
      'Partnership & Patience',
      'Cooperation beats force today. Listen closely and let things unfold.',
      'Gentle hands open the heaviest doors.',
      const [
        GuidanceActivity(
          Icons.handshake_outlined,
          'Collaborate',
          'Partnerships flourish',
        ),
        GuidanceActivity(
          Icons.favorite_border,
          'Reconnect with someone',
          'Kind words go far',
        ),
        GuidanceActivity(
          Icons.edit_note,
          'Sign important documents',
          'Favorable for long-term agreements',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.flash_on_outlined,
          'Confrontations',
          'Tempers misread easily today',
        ),
      ],
      'Silver',
    ),
    3: (
      'Joy & Expression',
      'Creativity and conversation are favoured. Share what you feel.',
      'Let your light be seen; it gives others permission to shine.',
      const [
        GuidanceActivity(
          Icons.palette_outlined,
          'Create something',
          'Inspiration flows freely',
        ),
        GuidanceActivity(
          Icons.groups_outlined,
          'Socialise',
          'Gatherings bring opportunity',
        ),
        GuidanceActivity(
          Icons.campaign_outlined,
          'Share your work',
          'Your voice carries',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.shopping_bag_outlined,
          'Impulse spending',
          'Joy can tip into excess',
        ),
      ],
      'Yellow',
    ),
    4: (
      'Foundations & Focus',
      'A day for steady work. Organise, plan and build something solid.',
      'Strong roots grow quiet strength.',
      const [
        GuidanceActivity(
          Icons.checklist,
          'Organise and plan',
          'Order brings peace of mind',
        ),
        GuidanceActivity(
          Icons.savings_outlined,
          'Review your finances',
          'Good for budgeting',
        ),
        GuidanceActivity(
          Icons.home_repair_service_outlined,
          'Fix what\'s broken',
          'Repairs hold well',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.casino_outlined,
          'Risky shortcuts',
          'Cutting corners backfires',
        ),
      ],
      'Green',
    ),
    5: (
      'Change & Adventure',
      'Expect the unexpected. Flexibility turns surprises into opportunities.',
      'The wind changes; adjust your sails, not your destination.',
      const [
        GuidanceActivity(
          Icons.flight_takeoff,
          'Travel',
          'Brings new opportunities',
        ),
        GuidanceActivity(
          Icons.explore_outlined,
          'Try something new',
          'Curiosity is rewarded',
        ),
        GuidanceActivity(
          Icons.campaign_outlined,
          'Market and promote',
          'Messages spread quickly',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.gavel_outlined,
          'Binding commitments',
          'Details may shift',
        ),
      ],
      'Turquoise',
    ),
    6: (
      'Home & Harmony',
      'Love, family and responsibility are highlighted. Care for your people.',
      'Where there is care, there is home.',
      const [
        GuidanceActivity(Icons.family_restroom, 'Family time', 'Bonds deepen'),
        GuidanceActivity(
          Icons.home_outlined,
          'Beautify your space',
          'Harmony at home lifts everything',
        ),
        GuidanceActivity(
          Icons.volunteer_activism_outlined,
          'Help someone',
          'Kindness returns to you',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.do_not_disturb_on_outlined,
          'Over-giving',
          'Protect your own energy',
        ),
      ],
      'Pink',
    ),
    7: (
      'Reflection & Insight',
      'Turn inward. Study, meditate and trust your intuition.',
      'In stillness, the answer finds you.',
      const [
        GuidanceActivity(
          Icons.self_improvement,
          'Meditate',
          'Clarity comes in silence',
        ),
        GuidanceActivity(
          Icons.menu_book_outlined,
          'Study or research',
          'Deep focus pays off',
        ),
        GuidanceActivity(
          Icons.park_outlined,
          'Spend time in nature',
          'Restores your spirit',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.account_balance_outlined,
          'Major financial decisions',
          'May bring unexpected costs',
        ),
      ],
      'Violet',
    ),
    8: (
      'Power & Abundance',
      'Ambition is rewarded. Make the confident move you have been considering.',
      'Abundance flows toward clear intention.',
      const [
        GuidanceActivity(
          Icons.trending_up,
          'Negotiate or invest',
          'Good for wealth and status',
        ),
        GuidanceActivity(
          Icons.work_outline,
          'Career moves',
          'Leadership is recognised',
        ),
        GuidanceActivity(
          Icons.edit_note,
          'Sign important documents',
          'Favorable for long-term success',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.local_fire_department_outlined,
          'Power struggles',
          'Pride can cost you',
        ),
      ],
      'Gold',
    ),
    9: (
      'Completion & Release',
      'A cycle closes. Finish, forgive and clear space for what comes next.',
      'Letting go is how the river reaches the sea.',
      const [
        GuidanceActivity(
          Icons.task_alt,
          'Finish open tasks',
          'Completion brings relief',
        ),
        GuidanceActivity(
          Icons.cleaning_services_outlined,
          'Declutter',
          'Release makes room',
        ),
        GuidanceActivity(
          Icons.volunteer_activism_outlined,
          'Give generously',
          'Compassion is your strength',
        ),
      ],
      const [
        GuidanceActivity(
          Icons.rocket_launch_outlined,
          'Starting big ventures',
          'Better to begin tomorrow',
        ),
      ],
      'White',
    ),
  };
}
