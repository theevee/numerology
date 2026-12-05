import 'astrology_service.dart';

/// In-depth reading of one zodiac sign: gifts, challenges and guidance for
/// love, work and wellbeing.
class SignInsight {
  final List<String> strengths;
  final List<String> challenges;
  final String love;
  final String work;
  final String wellbeing;
  final String advice;

  const SignInsight({
    required this.strengths,
    required this.challenges,
    required this.love,
    required this.work,
    required this.wellbeing,
    required this.advice,
  });
}

/// What a planet (or the Rising point) governs in a chart.
class PlacementInsight {
  final String meaning;
  final String asks;
  final String whenStrong;
  final String whenStressed;

  const PlacementInsight({
    required this.meaning,
    required this.asks,
    required this.whenStrong,
    required this.whenStressed,
  });
}

/// What an aspect between two planets means.
class AspectInsight {
  final String meaning;
  final String gift;
  final String challenge;
  final String tip;

  const AspectInsight({
    required this.meaning,
    required this.gift,
    required this.challenge,
    required this.tip,
  });
}

class AstrologyInsights {
  static SignInsight sign(ZodiacSign s) => _signs[s.index];

  static PlacementInsight placement(String name) =>
      _placements[name] ?? _placements['Sun']!;

  static AspectInsight aspect(String name) =>
      _aspects[name] ?? _aspects['Conjunction']!;

  /// Signs that blend most easily with [s]: its own element and the element
  /// that feeds it (Fire with Air, Earth with Water).
  static List<ZodiacSign> harmonious(ZodiacSign s) {
    const partner = {
      'Fire': 'Air',
      'Air': 'Fire',
      'Earth': 'Water',
      'Water': 'Earth',
    };
    return [
      for (final o in AstrologyService.signs)
        if (o.index != s.index &&
            (o.element == s.element || o.element == partner[s.element]))
          o,
    ];
  }

  /// Signs that test [s]: the ones square to it (three signs away).
  static List<ZodiacSign> challenging(ZodiacSign s) => [
    AstrologyService.signs[(s.index + 3) % 12],
    AstrologyService.signs[(s.index + 9) % 12],
  ];

  static const _signs = <SignInsight>[
    // Aries
    SignInsight(
      strengths: [
        'Courage to start what others only talk about',
        'Honest and direct, so people know where they stand',
        'Fast recovery after setbacks',
        'A natural leader in a crisis',
      ],
      challenges: [
        'Impatience when things move slowly',
        'Starting many projects but finishing few',
        'A quick temper that cools just as fast',
        'Acting before thinking through the details',
      ],
      love:
          'You love the chase and need a partner who can match your energy. Keep the spark alive with shared adventures, and practise listening before reacting.',
      work:
          'You thrive where you can lead, compete or launch something new: entrepreneurship, sports, sales, emergency work. Routine without challenge drains you.',
      wellbeing:
          'Burn off your fire with daily exercise. Watch for headaches and stress from rushing; rest is part of winning.',
      advice:
          'Count to ten before you charge. Your courage is a gift when it is aimed well.',
    ),
    // Taurus
    SignInsight(
      strengths: [
        'Reliable and loyal; you keep your word',
        'Patience to build lasting wealth and skill',
        'A calm presence others lean on',
        'Strong sense of beauty, taste and comfort',
      ],
      challenges: [
        'Stubbornness once your mind is made up',
        'Resisting change even when it is needed',
        'Over-indulging in food, money or comfort',
        'Possessiveness in relationships',
      ],
      love:
          'You love slowly and deeply. Security, touch and small acts of care matter more than grand words. Let your partner see your softer side.',
      work:
          'You excel at work that builds tangible results over time: finance, property, food, design, farming, crafts. Stability motivates you.',
      wellbeing:
          'Your body loves routine, good food and nature. Protect your throat and neck, and keep moving so comfort does not become stagnation.',
      advice:
          'Change is not a threat; it is how your garden grows. Try one new thing each week.',
    ),
    // Gemini
    SignInsight(
      strengths: [
        'Quick mind that learns anything fast',
        'Witty, charming and easy to talk to',
        'Adaptable when plans change',
        'Brings people and ideas together',
      ],
      challenges: [
        'Restlessness and difficulty focusing',
        'Spreading yourself too thin',
        'Saying what people want to hear',
        'Overthinking instead of feeling',
      ],
      love:
          'You need a partner who is also your best friend and favourite conversation. Variety keeps you interested; honesty about your feelings keeps you close.',
      work:
          'Writing, teaching, media, marketing, sales and anything with variety suits you. Two careers or side projects at once can be perfect for you.',
      wellbeing:
          'Your nerves need rest from screens and chatter. Breathing exercises, walks and good sleep calm a busy mind.',
      advice:
          'Choose one thing and finish it. Depth will make your brilliance last.',
    ),
    // Cancer
    SignInsight(
      strengths: [
        'Deep care for family and friends',
        'Strong intuition about people',
        'Excellent memory and loyalty',
        'Creates a home where everyone feels safe',
      ],
      challenges: [
        'Moodiness that follows the Moon',
        'Holding on to old hurts',
        'Retreating into your shell when upset',
        'Worrying about everyone except yourself',
      ],
      love:
          'You love with your whole heart and need to feel emotionally safe. Say what you need instead of hoping it will be guessed.',
      work:
          'Caring and nurturing roles fit you: health care, teaching, hospitality, food, real estate, family business. You do best in a team that feels like family.',
      wellbeing:
          'Your stomach reacts to your emotions. Eat calmly, journal your feelings and spend time near water.',
      advice:
          'Care for yourself as tenderly as you care for others. Your feelings are valid even when they change.',
    ),
    // Leo
    SignInsight(
      strengths: [
        'Warm, generous and big-hearted',
        'Confident presence that lifts a room',
        'Creative and expressive',
        'Fiercely loyal to the people you love',
      ],
      challenges: [
        'Needing praise and attention',
        'Pride that makes apologising hard',
        'Taking criticism personally',
        'Overspending to impress',
      ],
      love:
          'You love grandly and want to feel adored in return. Romance, loyalty and appreciation keep your heart open. Share the spotlight with your partner.',
      work:
          'You shine in leadership, performance, entertainment, design, teaching and any role where your creativity is seen. Recognition fuels your best work.',
      wellbeing:
          'Your heart and back need care. Joyful exercise like dance or sport keeps your energy high; avoid burning out to please others.',
      advice:
          'Your light is enough without applause. Lead with generosity and others will follow.',
    ),
    // Virgo
    SignInsight(
      strengths: [
        'Sharp eye for detail and quality',
        'Practical problem-solver',
        'Modest, helpful and dependable',
        'Always improving yourself and your craft',
      ],
      challenges: [
        'Perfectionism and self-criticism',
        'Worrying over small things',
        'Criticising others when stressed',
        'Difficulty relaxing or asking for help',
      ],
      love:
          'You show love through acts of service and practical care. Let your partner help you too, and remember that love does not need to be perfect.',
      work:
          'Health, analysis, editing, accounting, research, craft and service work suit your precision. You are the person who makes systems work.',
      wellbeing:
          'Your digestion follows your stress. Simple routines, clean food and time off your to-do list keep you well.',
      advice:
          'Done is better than perfect. Be as kind to yourself as you are helpful to others.',
    ),
    // Libra
    SignInsight(
      strengths: [
        'Natural diplomat who sees both sides',
        'Charming, gracious and sociable',
        'Strong sense of fairness and justice',
        'Eye for beauty, harmony and style',
      ],
      challenges: [
        'Indecision when choices are hard',
        'Avoiding conflict at your own expense',
        'Depending on others for balance',
        'People-pleasing',
      ],
      love:
          'Partnership is central to your life. You bring romance and fairness; you need a partner who also gives back. Speak up about what you want.',
      work:
          'Law, design, fashion, art, counselling, diplomacy, HR and any role that brings people together suit you. Ugly or hostile workplaces drain you.',
      wellbeing:
          'Balance is your medicine: rest and activity, people and solitude. Look after your lower back and kidneys, and drink enough water.',
      advice:
          'Peace that costs your truth is not peace. Your opinion matters too.',
    ),
    // Scorpio
    SignInsight(
      strengths: [
        'Emotional depth and powerful intuition',
        'Determined; you do not give up',
        'Loyal and protective',
        'Able to transform and rise after hardship',
      ],
      challenges: [
        'Jealousy and suspicion',
        'Holding grudges',
        'Secrecy that keeps people out',
        'All-or-nothing thinking',
      ],
      love:
          'You want soul-deep connection and total trust. Once committed you are devoted. Let people earn your trust gradually instead of testing them.',
      work:
          'Research, psychology, medicine, investigation, finance and crisis work suit your depth. You excel where others fear to look.',
      wellbeing:
          'Release intense emotions through exercise, therapy or creative work. Detox habits and good sleep restore you.',
      advice:
          'Letting go is a form of power. Forgiveness frees you more than anyone else.',
    ),
    // Sagittarius
    SignInsight(
      strengths: [
        'Optimism that inspires others',
        'Love of learning, travel and truth',
        'Honest, funny and open-minded',
        'Generous with ideas and encouragement',
      ],
      challenges: [
        'Restlessness and fear of being tied down',
        'Bluntness that hurts without meaning to',
        'Over-promising',
        'Avoiding responsibility and detail',
      ],
      love:
          'You need freedom and a partner who is also a fellow explorer. Shared adventures and honest talk keep love alive.',
      work:
          'Teaching, travel, publishing, law, philosophy, sport and international work suit you. You need meaning, not just money.',
      wellbeing:
          'Outdoor movement keeps you happy. Watch your hips and thighs, and do not overindulge just because life is good.',
      advice:
          'Freedom grows stronger with commitment. Follow through on your big ideas.',
    ),
    // Capricorn
    SignInsight(
      strengths: [
        'Ambitious, disciplined and hardworking',
        'Responsible; people trust you with a lot',
        'Patient strategist with long-term vision',
        'Dry humour and quiet strength',
      ],
      challenges: [
        'Working too much and resting too little',
        'Being too serious or pessimistic',
        'Measuring worth by achievement',
        'Hiding emotions behind duty',
      ],
      love:
          'You take love seriously and build it to last. You show care through providing and protecting. Make time for tenderness, not just responsibility.',
      work:
          'Management, business, government, finance, engineering and any field with a ladder to climb suits you. You become more successful with age.',
      wellbeing:
          'Care for your bones, knees and teeth. Schedule rest like an appointment; your body is your longest-term investment.',
      advice:
          'You are worthy before you achieve anything. Enjoy the climb, not only the summit.',
    ),
    // Aquarius
    SignInsight(
      strengths: [
        'Original thinker ahead of your time',
        'Friendly, fair and humanitarian',
        'Independent and true to yourself',
        'Good with technology and new ideas',
      ],
      challenges: [
        'Emotional distance',
        'Stubborn about your opinions',
        'Rebelling just to be different',
        'Feeling like an outsider',
      ],
      love:
          'Friendship is the base of your love. You need space and a partner who respects your individuality. Share your feelings, not only your ideas.',
      work:
          'Technology, science, social causes, innovation, community work and anything future-focused suit you. You do best with freedom to experiment.',
      wellbeing:
          'Circulation and nerves need care. Move often, spend time with your community and switch off from screens.',
      advice:
          'Changing the world starts with the people close to you. Let them in.',
    ),
    // Pisces
    SignInsight(
      strengths: [
        'Compassion and empathy for all',
        'Rich imagination and artistic gifts',
        'Strong intuition and spiritual sense',
        'Gentle, adaptable and forgiving',
      ],
      challenges: [
        'Escaping into fantasy or avoidance',
        'Absorbing other people\'s emotions',
        'Weak boundaries',
        'Feeling like a victim when overwhelmed',
      ],
      love:
          'You love romantically and selflessly. Choose a partner who protects your sensitivity, and keep your own identity within the relationship.',
      work:
          'Art, music, healing, spirituality, charity, film and caring professions suit you. You need work with meaning and a calm environment.',
      wellbeing:
          'Your feet and immune system are sensitive. Sleep, meditation, water and time alone help you recharge.',
      advice:
          'Boundaries are an act of compassion too. Protect your gentle heart.',
    ),
  ];

  static const _placements = <String, PlacementInsight>{
    'Sun': PlacementInsight(
      meaning:
          'Your Sun sign is your core self: your identity, purpose and the energy you are here to grow into. It is what makes you feel most alive.',
      asks: 'Who am I, and what do I want to create?',
      whenStrong:
          'You feel confident, creative and clear about your direction.',
      whenStressed:
          'You may feel lost, seek approval or overplay the shadow side of your sign.',
    ),
    'Moon': PlacementInsight(
      meaning:
          'Your Moon sign is your emotional nature: what you need to feel safe, how you react under stress, and what truly comforts you.',
      asks: 'What do I need to feel at home?',
      whenStrong: 'You feel calm, nurtured and able to care for others.',
      whenStressed: 'Moods swing, old habits return and you feel unsettled.',
    ),
    'Rising': PlacementInsight(
      meaning:
          'Your Rising sign (Ascendant) is the sign rising on the eastern horizon at your birth. It shapes your first impression, your style and how you approach new situations.',
      asks: 'How do I meet the world?',
      whenStrong:
          'You make a natural, confident first impression and adapt easily.',
      whenStressed:
          'You hide behind a mask and others misread who you really are.',
    ),
    'Mercury': PlacementInsight(
      meaning:
          'Mercury rules your mind: how you think, learn, speak, write and make decisions.',
      asks: 'How do I think and communicate?',
      whenStrong: 'Ideas flow, conversations go well and learning is easy.',
      whenStressed: 'Misunderstandings, nervous worry and scattered focus.',
    ),
    'Venus': PlacementInsight(
      meaning:
          'Venus shows how you love, what you find beautiful, and how you attract people, pleasure and money.',
      asks: 'What and how do I love?',
      whenStrong:
          'Relationships feel sweet, finances flow and you feel attractive.',
      whenStressed: 'People-pleasing, overspending or feeling unloved.',
    ),
    'Mars': PlacementInsight(
      meaning:
          'Mars is your drive: how you go after what you want, assert yourself, handle anger and use your physical energy.',
      asks: 'How do I take action?',
      whenStrong: 'You feel motivated, brave and physically energetic.',
      whenStressed: 'Anger, impatience, conflict or burnout.',
    ),
    'Jupiter': PlacementInsight(
      meaning:
          'Jupiter shows where you grow, find luck and meaning. It is your inner teacher and the source of your optimism.',
      asks: 'Where do I find growth and luck?',
      whenStrong: 'Opportunities appear, faith is strong and generosity flows.',
      whenStressed:
          'Overconfidence, excess or promising more than you can give.',
    ),
    'Saturn': PlacementInsight(
      meaning:
          'Saturn shows where life asks for discipline and patience. Its lessons are hard, but they build lasting strength and mastery.',
      asks: 'What must I build with patience?',
      whenStrong: 'You feel mature, focused and rewarded for hard work.',
      whenStressed: 'Delays, fear, self-doubt and heavy responsibility.',
    ),
  };

  static const _aspects = <String, AspectInsight>{
    'Conjunction': AspectInsight(
      meaning:
          'The two planets sit together and act as one. Their energies fuse and become a strong theme in your life.',
      gift: 'Focus and intensity: these two parts of you work as a team.',
      challenge: 'It can be hard to separate them or see them objectively.',
      tip: 'Use this combined power on purpose rather than letting it run you.',
    ),
    'Sextile': AspectInsight(
      meaning:
          'The planets are 60° apart, a friendly link that opens doors when you make an effort.',
      gift: 'Easy opportunities and talents that grow with practice.',
      challenge: 'It is easy to overlook because it never forces you to act.',
      tip: 'Say yes to the chances this link brings; they reward initiative.',
    ),
    'Square': AspectInsight(
      meaning:
          'The planets are 90° apart and pull in different directions, creating tension that pushes you to grow.',
      gift: 'Drive, resilience and achievement through challenge.',
      challenge: 'Inner conflict, frustration or repeated obstacles.',
      tip: 'Treat the friction as fuel. Small steady actions resolve it.',
    ),
    'Trine': AspectInsight(
      meaning:
          'The planets are 120° apart in the same element, flowing together naturally.',
      gift: 'Natural talent, ease and luck in this area of life.',
      challenge: 'Comfort can make you take the gift for granted.',
      tip: 'Develop this talent consciously; it can become your strength.',
    ),
    'Opposition': AspectInsight(
      meaning:
          'The planets face each other across the zodiac, asking you to balance two sides of your life.',
      gift: 'Awareness and perspective, often through relationships.',
      challenge: 'Swinging between extremes or projecting onto others.',
      tip: 'Look for the middle path; both sides have something to teach.',
    ),
  };
}
