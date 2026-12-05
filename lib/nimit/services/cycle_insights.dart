/// Deeper guidance for the Personal Year, Month and Day numbers (1..9).
///
/// Written from the common reading of the 9-year numerology cycle: 1 begins,
/// 2 cooperates, 3 expresses, 4 builds, 5 changes, 6 cares, 7 reflects,
/// 8 achieves and 9 completes. Every string is an English key for the Khmer
/// table (tool/km/09_cycles.json), so each one must be unique.
library;

enum CycleKind { year, month, day }

class CycleInsight {
  /// What the period is about, in a few sentences. Empty for days.
  final String focus;

  /// Things to lean into. Empty for days, which have their own lists.
  final List<String> embrace;

  /// Things to watch out for. Empty for days.
  final List<String> watch;

  final String love;
  final String work;
  final String wellbeing;
  final String affirmation;

  const CycleInsight({
    this.focus = '',
    this.embrace = const [],
    this.watch = const [],
    required this.love,
    required this.work,
    required this.wellbeing,
    required this.affirmation,
  });
}

class CycleInsights {
  /// [n] is reduced to 1..9 by the caller (master numbers use their base).
  static CycleInsight? of(CycleKind kind, int n) => switch (kind) {
    CycleKind.year => _years[n],
    CycleKind.month => _months[n],
    CycleKind.day => _days[n],
  };

  static const _years = <int, CycleInsight>{
    1: CycleInsight(
      focus:
          'This year opens a new nine-year cycle. What you start now sets the tone for years to come, so choose your direction with care and act on it. Independence and courage are rewarded.',
      embrace: [
        'Launch the project, business or study you have been putting off',
        'Set clear goals for the next nine years',
        'Make decisions on your own and trust your judgement',
      ],
      watch: [
        'Waiting for perfect conditions before you begin',
        'Clinging to people or habits you have outgrown',
        'Impatience and pushing others aside',
      ],
      love:
          'A good year to meet someone new or to bring fresh energy into a relationship. Keep your independence while you stay open.',
      work:
          'Ideal for a new job, promotion or venture. Take the lead and pitch your ideas; spending to start something is worthwhile if it is planned.',
      wellbeing:
          'Energy runs high. Start a new exercise routine and channel restlessness into movement.',
      affirmation: 'I begin with courage and trust the path I choose.',
    ),
    2: CycleInsight(
      focus:
          'Last year you planted seeds; this year they grow quietly beneath the surface. Progress is slower and comes through patience, cooperation and attention to detail.',
      embrace: [
        'Build partnerships and work closely with others',
        'Listen more and use tact in difficult conversations',
        'Polish the details of what you started last year',
      ],
      watch: [
        'Forcing results before they are ready',
        'Taking criticism too personally',
        'Giving in just to avoid conflict',
      ],
      love:
          'A strong year for romance, commitment and deepening bonds. Small gestures and honest feelings matter more than grand plans.',
      work:
          'Teamwork and diplomacy bring results. Support roles and collaborations pay off; keep money steady and avoid big risks.',
      wellbeing:
          'You may feel more sensitive than usual. Protect your sleep and calm, and choose gentle activities such as walking or yoga.',
      affirmation: 'I trust divine timing and grow through patience.',
    ),
    3: CycleInsight(
      focus:
          'Your growth becomes visible and joyful. This year is for self-expression, creativity and connection. Share your ideas and enjoy what you have built.',
      embrace: [
        'Write, speak, create or perform',
        'Widen your circle and say yes to invitations',
        'Celebrate your progress and enjoy life',
      ],
      watch: [
        'Scattering your energy across too many things',
        'Overspending on pleasure',
        'Gossip and careless words',
      ],
      love:
          'Social and flirtatious. Romance can bloom from friendship, and laughter keeps relationships light.',
      work:
          'Creative, communication and marketing work shines. Promote yourself, but keep a budget so fun does not become debt.',
      wellbeing:
          'Good health overall. Watch indulgence in food and late nights, and let creativity relieve stress.',
      affirmation: 'I express my true self with joy.',
    ),
    4: CycleInsight(
      focus:
          'Time to roll up your sleeves. This is a year of work, order and building solid foundations. Effort now creates security that lasts.',
      embrace: [
        'Organise your finances, home and schedule',
        'Commit to steady work and long-term plans',
        'Learn practical skills and finish what you started',
      ],
      watch: [
        'Rigidity and resisting needed change',
        'Overwork that leads to burnout',
        'Shortcuts that weaken what you are building',
      ],
      love:
          'Steady and practical. Show love through loyalty and dependable support; good for planning a shared future.',
      work:
          'Hard work is noticed. Build systems, save money and invest for the long term rather than gambling.',
      wellbeing:
          'Your body needs care. Keep regular routines, watch your back and joints, and make time to rest.',
      affirmation: 'Step by step, I build a life that lasts.',
    ),
    5: CycleInsight(
      focus:
          'The midpoint of your cycle brings change, movement and freedom. Expect the unexpected, and be ready to adapt and explore new paths.',
      embrace: [
        'Travel, learn and meet new people',
        'Make the changes you have been considering',
        'Stay flexible and open to surprises',
      ],
      watch: [
        'Restless, impulsive decisions',
        'Excess in food, drink or spending',
        'Abandoning commitments when they get dull',
      ],
      love:
          'Exciting and unpredictable. New romance may come quickly; existing couples should bring adventure into the relationship.',
      work:
          'Good for a career change, sales or travel-related work. Income may go up and down, so keep savings ready.',
      wellbeing:
          'Restlessness can wear on the nerves. Keep active, stay grounded and avoid overindulgence.',
      affirmation: 'I welcome change and grow with every new experience.',
    ),
    6: CycleInsight(
      focus:
          'Home, family and responsibility take centre stage. This is a year of love, service and making things right with the people who matter most.',
      embrace: [
        'Spend quality time with family and loved ones',
        'Improve or beautify your home',
        'Help your community and those who need you',
      ],
      watch: [
        'Taking on everyone else\'s problems',
        'Perfectionism and trying to control others',
        'Neglecting your own needs',
      ],
      love:
          'A favoured year for commitment, marriage and family. Healing old hurts in a relationship is possible.',
      work:
          'Service, teaching, care and design work thrive. Money comes steadily through responsibility; budget for home and family costs.',
      wellbeing:
          'You may feel tired from caring for others. Set boundaries and look after your own heart and body.',
      affirmation: 'I give love freely and receive it with an open heart.',
    ),
    7: CycleInsight(
      focus:
          'A sabbatical year for the soul. Step back from the rush to study, reflect and deepen your understanding of yourself and life. Inner growth matters more than outer success.',
      embrace: [
        'Study, research or deepen a skill',
        'Spend time alone in nature, meditation or prayer',
        'Trust your intuition',
      ],
      watch: [
        'Isolation and pushing people away',
        'Overthinking and cynicism',
        'Forcing worldly results',
      ],
      love:
          'Quieter and more reflective. You need space and honest, deep conversation; patient partners are a gift.',
      work:
          'Specialise, research and refine rather than expand. Avoid risky investments and big financial moves.',
      wellbeing:
          'Rest is medicine this year. Restore your energy with sleep, quiet and spiritual practice.',
      affirmation: 'In stillness, I find my wisdom.',
    ),
    8: CycleInsight(
      focus:
          'Harvest time. The effort of past years can bring recognition, authority and financial reward. Think big and step into your power.',
      embrace: [
        'Go after promotion, investment or business growth',
        'Take charge and make confident decisions',
        'Manage money wisely and plan for abundance',
      ],
      watch: [
        'Greed or ruthlessness',
        'Burnout from chasing success',
        'Ignoring relationships for work',
      ],
      love:
          'Partnerships with shared goals thrive. Balance ambition with time and attention for the people you love.',
      work:
          'One of the strongest years for career and money. Negotiate, invest and expand, while keeping your dealings honest.',
      wellbeing:
          'Pressure can build up. Manage stress, keep exercising and do not trade your health for wealth.',
      affirmation: 'I welcome abundance and use my power wisely.',
    ),
    9: CycleInsight(
      focus:
          'The end of your nine-year cycle. Complete, release and forgive so you can enter the new cycle lightly. Endings this year make room for what comes next.',
      embrace: [
        'Finish unfinished business',
        'Clear out clutter, old habits and grudges',
        'Give back through kindness and service',
      ],
      watch: [
        'Starting big new ventures too early',
        'Holding on to what is already over',
        'Sadness or loneliness taking over',
      ],
      love:
          'Relationships are tested. Some deepen through compassion; others may end. Let go with grace.',
      work:
          'Wrap up projects and tie loose ends. Hold off on major launches until next year; settle debts.',
      wellbeing:
          'Emotions can run deep. Allow grief and release, and be gentle with yourself.',
      affirmation:
          'I release the past with gratitude and make room for the new.',
    ),
  };

  static const _months = <int, CycleInsight>{
    1: CycleInsight(
      focus:
          'A month of fresh starts within your year. Act on new ideas and take the first step without waiting for permission.',
      embrace: [
        'Start one important task or habit',
        'Speak up for what you want',
      ],
      watch: ['Hesitation and self-doubt', 'Being too headstrong with others'],
      love:
          'Take the initiative: plan a date, reach out or start an honest conversation.',
      work: 'Pitch ideas, apply for opportunities and begin new projects.',
      wellbeing:
          'Channel your extra energy into a new exercise routine this month.',
      affirmation: 'This month, I take the first step.',
    ),
    2: CycleInsight(
      focus:
          'A slower, gentler month. Cooperate, listen and let things develop at their own pace.',
      embrace: [
        'Work with others and share credit',
        'Pay attention to details and feelings',
      ],
      watch: ['Rushing decisions', 'Hiding your needs to keep the peace'],
      love:
          'A tender month for closeness. Listen deeply and show appreciation.',
      work: 'Teamwork and negotiation go well. Be patient with slow progress.',
      wellbeing:
          'Feelings run deeper this month. Make time for calm and enough sleep.',
      affirmation: 'This month, I move with patience and grace.',
    ),
    3: CycleInsight(
      focus:
          'A lively, social month. Express yourself, create and enjoy the company of others.',
      embrace: ['Share your ideas, writing or art', 'Meet friends and network'],
      watch: ['Scattering your focus', 'Overspending on fun'],
      love:
          'Playful and romantic. Laughter and shared fun bring you closer this month.',
      work: 'Good for presentations, marketing and creative work this month.',
      wellbeing: 'Enjoy yourself, but go easy on late nights and treats.',
      affirmation: 'This month, I share my light with joy.',
    ),
    4: CycleInsight(
      focus:
          'A practical, hard-working month. Get organised and make solid progress on your plans.',
      embrace: [
        'Plan, organise and clear your backlog',
        'Review your budget and paperwork',
      ],
      watch: ['Stubbornness', 'Working without breaks'],
      love: 'Show love through reliability and practical help this month.',
      work: 'Steady effort brings results. Focus on systems and deadlines.',
      wellbeing: 'Keep a regular routine and give your body proper rest.',
      affirmation: 'This month, I build with focus and care.',
    ),
    5: CycleInsight(
      focus:
          'A month of change and movement. Expect surprises and stay open to new experiences.',
      embrace: ['Travel or try something new', 'Adapt quickly to changes'],
      watch: ['Impulsive choices', 'Neglecting your responsibilities'],
      love:
          'Add adventure to your love life. Something new and exciting may appear.',
      work: 'Good for sales, networking and change. Read contracts carefully.',
      wellbeing:
          'Stay active, but avoid excess and get enough rest this month.',
      affirmation: 'This month, I flow with change.',
    ),
    6: CycleInsight(
      focus:
          'A month centred on home, family and responsibility. Care for others and create harmony.',
      embrace: [
        'Spend time with family and fix things at home',
        'Offer help where it is needed',
      ],
      watch: ['Taking on too much for others', 'Being critical or controlling'],
      love: 'A warm month for commitment and family. Heal misunderstandings.',
      work: 'Responsibilities increase. Service and teamwork bring rewards.',
      wellbeing: 'Do not neglect yourself while caring for others this month.',
      affirmation: 'This month, I care for others and myself.',
    ),
    7: CycleInsight(
      focus:
          'A reflective month. Slow down, study and listen to your inner voice.',
      embrace: [
        'Read, learn or research',
        'Spend quiet time alone or in nature',
      ],
      watch: ['Isolating yourself', 'Overanalysing everything'],
      love:
          'You may need space this month. Be honest about it and share your thoughts.',
      work:
          'Analyse, plan and refine. Avoid big financial decisions this month.',
      wellbeing:
          'Rest and recharge. Meditation and sleep are your best medicine.',
      affirmation: 'This month, I listen to my inner wisdom.',
    ),
    8: CycleInsight(
      focus:
          'A powerful month for achievement and money. Take charge and pursue your goals with confidence.',
      embrace: [
        'Negotiate, invest or ask for a raise',
        'Make bold, well-planned decisions',
      ],
      watch: ['Being too controlling', 'Letting work crowd out loved ones'],
      love:
          'Share your goals with your partner and make time for each other this month.',
      work: 'A strong month for career moves, deals and financial planning.',
      wellbeing:
          'Manage stress and keep balance between work and rest this month.',
      affirmation: 'This month, I step into my power.',
    ),
    9: CycleInsight(
      focus:
          'A month of completion. Finish tasks, let go of what no longer serves you and prepare for a new start.',
      embrace: ['Complete unfinished tasks', 'Declutter and forgive'],
      watch: ['Starting major new projects', 'Clinging to the past'],
      love:
          'Let go of old hurts. Compassion and forgiveness heal relationships this month.',
      work: 'Wrap up projects and clear your desk before the next cycle.',
      wellbeing: 'Let your emotions flow and rest well; release brings relief.',
      affirmation: 'This month, I let go with gratitude.',
    ),
  };

  static const _days = <int, CycleInsight>{
    1: CycleInsight(
      love: 'Make the first move; a sincere message goes a long way today.',
      work: 'Start the hardest task first and make decisions with confidence.',
      wellbeing: 'Use your energy: a brisk walk or workout clears the mind.',
      affirmation: 'Today, I lead with confidence.',
    ),
    2: CycleInsight(
      love: 'Listen closely and show appreciation to the people you love.',
      work: 'Collaborate and be diplomatic; details matter today.',
      wellbeing: 'Keep the day calm and drink plenty of water.',
      affirmation: 'Today, I choose harmony.',
    ),
    3: CycleInsight(
      love: 'Share a laugh and say what you feel with warmth.',
      work: 'Communicate, present and brainstorm; your words carry weight.',
      wellbeing: 'Do something creative to lift your mood.',
      affirmation: 'Today, I express myself freely.',
    ),
    4: CycleInsight(
      love: 'Show love through practical help and keeping your word.',
      work: 'Organise, plan and work through your to-do list.',
      wellbeing: 'Stick to routine meals and stretch your body.',
      affirmation: 'Today, I build something solid.',
    ),
    5: CycleInsight(
      love: 'Do something spontaneous together and keep it light.',
      work: 'Stay flexible; plans may change, so adapt quickly.',
      wellbeing: 'Move your body, but avoid excess and haste.',
      affirmation: 'Today, I embrace the unexpected.',
    ),
    6: CycleInsight(
      love: 'Spend time with family and offer care where it is needed.',
      work: 'Help colleagues and handle responsibilities with care.',
      wellbeing: 'Nourish yourself with good food and a tidy space.',
      affirmation: 'Today, I give and receive love.',
    ),
    7: CycleInsight(
      love:
          'Give yourself and others a little space; have one deep conversation.',
      work: 'Research, analyse and think things through before acting.',
      wellbeing: 'Take quiet time alone; rest and meditate.',
      affirmation: 'Today, I trust my inner voice.',
    ),
    8: CycleInsight(
      love: 'Be generous and make time for loved ones despite a busy day.',
      work: 'Handle money matters, negotiate and make big decisions.',
      wellbeing: 'Watch your stress level and take short breaks.',
      affirmation: 'Today, I act with power and integrity.',
    ),
    9: CycleInsight(
      love: 'Forgive, let go of small hurts and show kindness.',
      work: 'Finish and tidy up tasks rather than starting new ones.',
      wellbeing: 'Release tension through rest, stretching or a good cry.',
      affirmation: 'Today, I let go of what no longer serves me.',
    ),
  };
}
