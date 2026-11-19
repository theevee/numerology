/// Detailed teaching content for karmic lessons (numbers 1–9 missing from a
/// name) and karmic debt numbers (13, 14, 16, 19).
class KarmicDetail {
  final int number;
  final String theme;
  final String summary;
  final List<String> learn;
  final List<String> signs;
  final List<String> practices;
  final String affirmation;

  const KarmicDetail({
    required this.number,
    required this.theme,
    required this.summary,
    required this.learn,
    required this.signs,
    required this.practices,
    required this.affirmation,
  });

  bool get isDebt => number > 9;

  /// Letters carrying this number in the Pythagorean chart (lessons only).
  String get letters => KarmicContent.letters[number] ?? '';
}

class KarmicContent {
  static const letters = {
    1: 'A, J, S',
    2: 'B, K, T',
    3: 'C, L, U',
    4: 'D, M, V',
    5: 'E, N, W',
    6: 'F, O, X',
    7: 'G, P, Y',
    8: 'H, Q, Z',
    9: 'I, R',
  };

  static KarmicDetail? of(int number) => lessons[number] ?? debts[number];

  static const lessons = {
    1: KarmicDetail(
      number: 1,
      theme: 'Independence & Self-Belief',
      summary:
          'With no 1 in the name, this soul did not practise standing alone in past lives. In this life it is here to learn to trust its own judgement, take the first step and lead its own way.',
      learn: [
        'Making decisions without waiting for permission or approval',
        'Believing in your own ideas and voicing them clearly',
        'Starting things yourself instead of waiting for others',
        'Standing up for yourself calmly and without guilt',
      ],
      signs: [
        'Leaning on others to choose or take the lead',
        'Doubting yourself even when you are right',
        'Situations that suddenly force you to act alone',
      ],
      practices: [
        'Make one small decision each day entirely on your own',
        'Start a personal project that belongs only to you',
        'Speak first in a meeting or conversation once a week',
      ],
      affirmation: 'I trust myself. I am able to lead my own life.',
    ),
    2: KarmicDetail(
      number: 2,
      theme: 'Patience & Cooperation',
      summary:
          'With no 2 in the name, the gentle arts of partnership are new to this soul. It is here to learn patience, sensitivity to others and the quiet strength of working together.',
      learn: [
        'Listening fully before responding',
        'Sharing credit and working as part of a team',
        'Being patient with timing and with people',
        'Paying attention to small details and feelings',
      ],
      signs: [
        'Impatience when things move slowly',
        'Missing the emotional undercurrent in a room',
        'Partnerships that test your tact and diplomacy',
      ],
      practices: [
        'In each conversation, ask one more question before giving your view',
        'Choose a shared project where you play a supporting role',
        'Wait one day before replying to anything that upsets you',
      ],
      affirmation: 'I move gently. Together we achieve more.',
    ),
    3: KarmicDetail(
      number: 3,
      theme: 'Self-Expression & Joy',
      summary:
          'With no 3 in the name, this soul is learning to let its inner world out. It is here to discover its voice, its creativity and the lightness of simply enjoying life.',
      learn: [
        'Expressing feelings and ideas in words, art or movement',
        'Socialising and letting others see the real you',
        'Finding optimism and humour in difficult times',
        'Believing your creative work has value',
      ],
      signs: [
        'Shyness or holding back in groups',
        'Difficulty putting feelings into words',
        'Being too serious or self-critical about creative work',
      ],
      practices: [
        'Write, draw, sing or dance for ten minutes a day, just for you',
        'Tell someone how you really feel once a week',
        'Do one thing purely for fun with no goal attached',
      ],
      affirmation: 'My voice matters. I express myself with joy.',
    ),
    4: KarmicDetail(
      number: 4,
      theme: 'Discipline & Foundations',
      summary:
          'With no 4 in the name, steady effort did not come easily in past lives. This life asks the soul to build solid foundations through order, routine and patient hard work.',
      learn: [
        'Following through on tasks until they are complete',
        'Creating routines, plans and budgets',
        'Valuing hard work over shortcuts',
        'Being reliable and on time',
      ],
      signs: [
        'Feeling restless with routine or detail work',
        'Unfinished projects piling up',
        'Life repeatedly asking you to rebuild from the ground up',
      ],
      practices: [
        'Keep a simple daily schedule and review it each evening',
        'Finish one task fully before starting the next',
        'Track your money for a month',
      ],
      affirmation: 'Step by step, I build something that lasts.',
    ),
    5: KarmicDetail(
      number: 5,
      theme: 'Freedom & Adaptability',
      summary:
          'With no 5 in the name, this soul tends to hold on to the familiar. It is here to learn to welcome change, take healthy risks and experience the wider world.',
      learn: [
        'Adapting when plans change',
        'Trying new experiences, places and people',
        'Letting go of what no longer serves you',
        'Trusting that change can bring growth',
      ],
      signs: [
        'Fear of the unknown or of travel',
        'Staying too long in situations that feel stuck',
        'Sudden changes that push you out of your comfort zone',
      ],
      practices: [
        'Try one new thing each week: food, route, hobby or place',
        'Say yes to an invitation you would normally decline',
        'Travel somewhere new this year, even nearby',
      ],
      affirmation: 'I welcome change. Every new door brings growth.',
    ),
    6: KarmicDetail(
      number: 6,
      theme: 'Responsibility & Love',
      summary:
          'With no 6 in the name, commitment to family and community is a lesson for this lifetime. The soul is here to learn loving responsibility, care for others and harmony at home.',
      learn: [
        'Keeping commitments to family and loved ones',
        'Caring for others without losing yourself',
        'Creating harmony and beauty at home',
        'Accepting responsibility willingly',
      ],
      signs: [
        'Avoiding commitment or family duties',
        'Feeling trapped by the needs of others',
        'Relationships that ask you to show up consistently',
      ],
      practices: [
        'Do one caring act for a family member each week',
        'Make your living space beautiful and peaceful',
        'Keep every promise you make for one month',
      ],
      affirmation:
          'I give love freely and accept my responsibilities with grace.',
    ),
    7: KarmicDetail(
      number: 7,
      theme: 'Faith & Inner Wisdom',
      summary:
          'With no 7 in the name, this soul is learning to look beneath the surface. It is here to develop faith, reflection and deeper spiritual or intellectual understanding.',
      learn: [
        'Spending time alone in reflection',
        'Studying a subject deeply instead of skimming',
        'Trusting your intuition and inner knowing',
        'Building a personal spiritual practice',
      ],
      signs: [
        'Discomfort with silence or solitude',
        'Accepting things at face value',
        'Moments that shake your faith and ask you to look deeper',
      ],
      practices: [
        'Meditate or sit quietly for ten minutes daily',
        'Read one serious book on a subject that fascinates you',
        'Spend time in nature without your phone',
      ],
      affirmation: 'In stillness I find my truth.',
    ),
    8: KarmicDetail(
      number: 8,
      theme: 'Power & Material Mastery',
      summary:
          'With no 8 in the name, money and authority are unfamiliar ground. This soul is here to learn to manage resources wisely and to use power with fairness.',
      learn: [
        'Managing money, saving and investing wisely',
        'Taking charge and making firm decisions',
        'Seeing yourself as worthy of abundance',
        'Using authority with fairness and integrity',
      ],
      signs: [
        'Money slipping through your fingers',
        'Discomfort being in charge or asking for what you are worth',
        'Lessons around debt, business or control',
      ],
      practices: [
        'Make a monthly budget and savings goal and keep to it',
        'Ask for fair pay or price for your work',
        'Take on a leadership role in a small project',
      ],
      affirmation: 'I am worthy of abundance and I use my power wisely.',
    ),
    9: KarmicDetail(
      number: 9,
      theme: 'Compassion & Letting Go',
      summary:
          'With no 9 in the name, this soul is learning to open its heart to the wider world. It is here to practise compassion, forgiveness and service beyond its own circle.',
      learn: [
        'Seeing the world through other people\'s eyes',
        'Forgiving others and yourself',
        'Giving without expecting something back',
        'Letting go of the past gracefully',
      ],
      signs: [
        'Focusing mainly on personal concerns',
        'Holding grudges or struggling to let go',
        'Endings that ask you to release and move on',
      ],
      practices: [
        'Volunteer or help a stranger each month',
        'Write a letter of forgiveness, even if you never send it',
        'Learn about a culture or cause different from your own',
      ],
      affirmation: 'I release the past and open my heart to all.',
    ),
  };

  static const debts = {
    13: KarmicDetail(
      number: 13,
      theme: 'Discipline & Perseverance',
      summary:
          'Karmic Debt 13 (reducing to 4) suggests that in past lives the soul avoided effort or let others carry the load. Now success only comes through steady, honest hard work.',
      learn: [
        'Finishing what you start, even when it gets dull',
        'Accepting that there are no shortcuts',
        'Keeping focus instead of scattering energy',
        'Turning frustration into productive action',
      ],
      signs: [
        'Obstacles that require you to start over',
        'Feeling that you work harder than others for the same result',
        'Temptation to give up just before success',
      ],
      practices: [
        'Set one long-term goal and break it into weekly steps',
        'Build a daily routine and protect it',
        'Celebrate progress, not just results',
      ],
      affirmation: 'Through patient effort, I create lasting success.',
    ),
    14: KarmicDetail(
      number: 14,
      theme: 'Freedom & Moderation',
      summary:
          'Karmic Debt 14 (reducing to 5) suggests that freedom was misused in a past life. The lesson now is moderation, self-control and staying steady through change.',
      learn: [
        'Enjoying pleasures in healthy moderation',
        'Staying committed while life keeps changing',
        'Using freedom responsibly',
        'Building inner stability instead of seeking escape',
      ],
      signs: [
        'Sudden changes and unexpected losses',
        'Pull towards excess in food, drink, spending or thrills',
        'Restlessness that makes commitment hard',
      ],
      practices: [
        'Set clear personal limits and keep them',
        'Practise a grounding habit daily, such as walking or breathing',
        'Pause one day before any big impulsive decision',
      ],
      affirmation: 'I am free, and I choose balance.',
    ),
    16: KarmicDetail(
      number: 16,
      theme: 'Ego Release & Awakening',
      summary:
          'Karmic Debt 16 (reducing to 7) suggests pride or misused love in a past life. This life may bring the fall of false structures so that something truer and more spiritual can rise.',
      learn: [
        'Humility and letting go of ego',
        'Honesty in love and relationships',
        'Rebuilding after loss with wisdom',
        'Trusting a higher purpose',
      ],
      signs: [
        'Sudden upheavals that change everything',
        'Plans or relationships collapsing unexpectedly',
        'A deep pull towards spiritual understanding',
      ],
      practices: [
        'Keep a daily reflection or gratitude journal',
        'Practise meditation or prayer',
        'Treat every setback as a teacher and ask what it shows you',
      ],
      affirmation: 'As the old falls away, my true self rises.',
    ),
    19: KarmicDetail(
      number: 19,
      theme: 'Independence & Interdependence',
      summary:
          'Karmic Debt 19 (reducing to 1) suggests power was used selfishly in a past life. The lesson now is to stand on your own while learning to ask for and accept help.',
      learn: [
        'Asking for help without feeling weak',
        'Considering others when making decisions',
        'Leading with kindness instead of control',
        'Balancing independence with connection',
      ],
      signs: [
        'Feeling isolated or that you must do everything alone',
        'Others resisting your control',
        'Situations that force you to rely on someone',
      ],
      practices: [
        'Ask for help with one thing each week',
        'Thank someone who supported you',
        'Include others in a decision you would normally make alone',
      ],
      affirmation: 'I am strong, and I welcome the support of others.',
    ),
  };
}
