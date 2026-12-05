class NumberMeaning {
  final int number;
  final String title;
  final String archetype;
  final List<String> keywords;
  final String lifePathDescription;
  final String destinyDescription;
  final String soulUrgeDescription;
  final String personalityDescription;
  final String birthdayDescription;
  final String businessDescription;
  final List<String> strengths;
  final List<String> challenges;
  final List<String> careers;
  final String resonantGemstone;
  final String rulingElement;

  const NumberMeaning({
    required this.number,
    required this.title,
    required this.archetype,
    required this.keywords,
    required this.lifePathDescription,
    required this.destinyDescription,
    required this.soulUrgeDescription,
    required this.personalityDescription,
    required this.birthdayDescription,
    required this.businessDescription,
    required this.strengths,
    required this.challenges,
    required this.careers,
    required this.resonantGemstone,
    required this.rulingElement,
  });
}

class NumerologyInterpretations {
  /// Meaning for [n], falling back from a master number to its base. A name
  /// with no vowels (or no consonants) gives 0, which has no meaning; that
  /// returns [notEnoughLetters] instead of failing.
  static NumberMeaning meaningOf(int n) =>
      numberMeanings[n] ??
      numberMeanings[switch (n) {
        11 => 2,
        22 => 4,
        33 => 6,
        _ => n,
      }] ??
      notEnoughLetters;

  static const notEnoughLetters = NumberMeaning(
    number: 0,
    title: 'Not enough letters in the name to work this out',
    archetype: 'Not enough letters',
    keywords: [],
    lifePathDescription: _noLetters,
    destinyDescription: _noLetters,
    soulUrgeDescription: _noLetters,
    personalityDescription: _noLetters,
    birthdayDescription: _noLetters,
    businessDescription: _noLetters,
    strengths: [],
    challenges: [],
    careers: [],
    resonantGemstone: '—',
    rulingElement: '—',
  );

  static const _noLetters =
      'This number comes from the letters of the name. Soul Urge uses the vowels and Personality uses the consonants, so a name without any of them gives 0, which has no meaning. Check the full birth name is spelled out.';

  static const Map<int, NumberMeaning> numberMeanings = {
    1: NumberMeaning(
      number: 1,
      title: 'The Pioneer & Independent Leader',
      archetype: 'The Trailblazer',
      keywords: [
        'Leadership',
        'Independence',
        'Originality',
        'Ambition',
        'Courage',
      ],
      lifePathDescription:
          'Your life path is one of forging original pathways and standing tall in your authentic autonomy. You are destined to initiate breakthroughs, lead projects, and inspire others through self-reliance and bold decision-making.',
      destinyDescription:
          'Your destiny calls you to manifest innovative visions into existence. You excel when steering your own course rather than following the footsteps of the crowd.',
      soulUrgeDescription:
          'Deep inside, your soul craves sovereignty, creative freedom, and the ability to dictate your own destiny without constraint or micromanagement.',
      personalityDescription:
          'Others perceive you as charismatic, self-assured, decisive, and commanding—someone who naturally commands respect and steps forward in a crisis.',
      birthdayDescription:
          'Endowed with natural executive abilities, high vitality, and a relentless drive to initiate action.',
      businessDescription:
          'A natural-born startup founder and solo entrepreneur. Your name vibrates with pioneering energy, making you ideal for launching innovative ventures, leading from the front, and carving entirely new markets.',
      strengths: [
        'Inventive thinking',
        'Unshakeable willpower',
        'Decisive leadership',
        'Self-motivation',
      ],
      challenges: [
        'Impatience',
        'Stubbornness',
        'Ego resistance',
        'Reluctance to seek help',
      ],
      careers: [
        'Entrepreneur',
        'Director / CEO',
        'Inventor',
        'Creative Producer',
        'Military Officer',
      ],
      resonantGemstone: 'Ruby / Garnet',
      rulingElement: 'Fire / Sun',
    ),
    2: NumberMeaning(
      number: 2,
      title: 'The Diplomat & Intuitive Peacemaker',
      archetype: 'The Harmonizer',
      keywords: [
        'Diplomacy',
        'Intuition',
        'Empathy',
        'Partnership',
        'Gentleness',
      ],
      lifePathDescription:
          'Your life journey centers on creating harmony, bridging opposing perspectives, and mastering emotional wisdom. You possess profound sensitivity to energetic subtleties and human feelings.',
      destinyDescription:
          'Your divine mission is to heal divisions, bring balance, and cultivate supportive alliances. You bring out the finest qualities in everyone you collaborate with.',
      soulUrgeDescription:
          'Your soul seeks genuine love, emotional reciprocity, peaceful environments, and deep heartfelt connection with kindred spirits.',
      personalityDescription:
          'You radiate calm, approachability, refined manners, and warmth. People instinctively confide in you because they feel genuinely heard.',
      birthdayDescription:
          'Gifted with perceptive emotional antennae, artistic taste, and diplomatic grace that defuses tension effortlessly.',
      businessDescription:
          'Excels in partnership-based businesses, consulting, and service-oriented ventures. Your name carries cooperative energy, making you perfect for mediation firms, HR consultancies, and collaborative enterprises that thrive on empathy and trust.',
      strengths: [
        'Deep empathy',
        'Discreet diplomacy',
        'Subtle intuition',
        'Patience & loyalty',
      ],
      challenges: [
        'Over-sensitivity',
        'Avoiding confrontation',
        'Self-doubt',
        'Codependency',
      ],
      careers: [
        'Diplomat / Mediator',
        'Psychologist',
        'Counselor',
        'Architect of Alliances',
        'Artist',
      ],
      resonantGemstone: 'Moonstone / Pearl',
      rulingElement: 'Water / Moon',
    ),
    3: NumberMeaning(
      number: 3,
      title: 'The Creative Communicator & Expressive Catalyst',
      archetype: 'The Joyful Creator',
      keywords: [
        'Creativity',
        'Self-Expression',
        'Joy',
        'Charisma',
        'Optimism',
      ],
      lifePathDescription:
          'Your journey is an exploration of joyful creative expression. You are here to uplift, entertain, inspire, and awaken the world’s imagination through words, art, and vibrant social connection.',
      destinyDescription:
          'Destined to be a cultural voice, storyteller, or creative luminary. Your words and artistic creations possess transformative power to illuminate dark days.',
      soulUrgeDescription:
          'At your core, you yearn for free self-expression, creative recognition, playful laughter, and an affectionate social circle.',
      personalityDescription:
          'Charming, witty, stylish, and effervescent. Your presence lights up a room, and people are drawn to your humor and effortless sparkle.',
      birthdayDescription:
          'Blessed with spontaneous wit, verbal flair, artistic ingenuity, and an eternally youthful zest for life.',
      businessDescription:
          'Thrives in creative industries, marketing agencies, entertainment, and brand-building businesses. Your name resonates with expressive energy, making you a natural fit for media companies, design studios, and any venture where communication and charisma drive success.',
      strengths: [
        'Eloquent articulation',
        'Abundant creativity',
        'Irresistible charm',
        'Infectious optimism',
      ],
      challenges: [
        'Scattered focus',
        'Emotional superficiality when stressed',
        'Procrastination',
        'Extravagance',
      ],
      careers: [
        'Author / Journalist',
        'Actor / Performer',
        'Designer',
        'Public Speaker',
        'Brand Strategist',
      ],
      resonantGemstone: 'Citrine / Topaz',
      rulingElement: 'Air / Jupiter',
    ),
    4: NumberMeaning(
      number: 4,
      title: 'The Master Builder & Pillar of Stability',
      archetype: 'The Architect',
      keywords: [
        'Discipline',
        'Reliability',
        'Systematic Order',
        'Practicality',
        'Integrity',
      ],
      lifePathDescription:
          'Your sacred mission is to turn abstract dreams into tangible, enduring reality. You lay down the sturdy foundations, legal frameworks, and practical systems upon which civilization flourishes.',
      destinyDescription:
          'You are called to build enterprises, structures, and systems that stand the test of time. Your work represents trustworthiness, stability, and impeccable craftsmanship.',
      soulUrgeDescription:
          'Your inner self yearns for security, predictable order, clear expectations, and the quiet satisfaction of a job performed with excellence.',
      personalityDescription:
          'You project solid dependability, calm gravitas, honesty, and grounded poise. Others look to you as a bedrock in times of chaos.',
      birthdayDescription:
          'Endowed with methodical precision, logistical mastery, exceptional work ethic, and unwavering loyalty.',
      businessDescription:
          'Built for structured, process-driven enterprises—construction, engineering, accounting, and logistics. Your name carries the vibration of stability and reliability, making your business one that clients trust with their most critical operations.',
      strengths: [
        'Unyielding persistence',
        'Organizational mastery',
        'High integrity',
        'Pragmatism',
      ],
      challenges: [
        'Rigidity',
        'Fear of sudden change',
        'Workaholism',
        'Overly critical eye',
      ],
      careers: [
        'Civil Engineer',
        'Financial Strategist',
        'Software Architect',
        'Operations Executive',
        'Lawyer',
      ],
      resonantGemstone: 'Emerald / Jade',
      rulingElement: 'Earth / Saturn',
    ),
    5: NumberMeaning(
      number: 5,
      title: 'The Dynamic Free Spirit & Adventurer',
      archetype: 'The Visionary Explorer',
      keywords: [
        'Freedom',
        'Versatility',
        'Adventure',
        'Curiosity',
        'Adaptability',
      ],
      lifePathDescription:
          'Your path is a thrilling odyssey of dynamic change, sensory exploration, and total freedom. You thrive on the frontier of life, embracing cultural diversity, travel, and swift evolution.',
      destinyDescription:
          'Destined to catalyze progressive change, shatter stale dogmas, and teach humanity the art of adaptable, fear-free living.',
      soulUrgeDescription:
          'Your soul suffocates in monotonous routine. You crave open horizons, spontaneous travels, intellectual stimulation, and multifaceted adventures.',
      personalityDescription:
          'Charismatic, magnetic, modern, and exciting. You radiate youthful curiosity, worldliness, and fearless enthusiasm.',
      birthdayDescription:
          'Equipped with quicksilver adaptability, multifaceted talents, persuasive speech, and high resilience to change.',
      businessDescription:
          'Ideal for travel, e-commerce, tech startups, and fast-pivoting ventures. Your name vibrates with dynamic change and versatility, attracting customers who seek innovation, excitement, and fresh experiences. Great for businesses that disrupt the status quo.',
      strengths: [
        'Swift adaptability',
        'Magnetic communication',
        'Curiosity',
        'Resourcefulness',
      ],
      challenges: [
        'Restlessness',
        'Impulsiveness',
        'Difficulty with long commitments',
        'Overindulgence',
      ],
      careers: [
        'Foreign Correspondent',
        'Travel Pioneer',
        'Public Relations Specialist',
        'Pilot / Explorer',
        'Marketing Visionary',
      ],
      resonantGemstone: 'Aquamarine / Turquoise',
      rulingElement: 'Air / Mercury',
    ),
    6: NumberMeaning(
      number: 6,
      title: 'The Nurturing Guardian & Healer',
      archetype: 'The Cosmic Caregiver',
      keywords: ['Love', 'Responsibility', 'Nurturance', 'Harmony', 'Family'],
      lifePathDescription:
          'Your life path is one of selfless love, healing service, and domestic beauty. You are the emotional heart of your community, family, and workplace, providing sanctuary and compassionate counsel.',
      destinyDescription:
          'Your destiny involves uplifting communities, protecting the vulnerable, establishing harmonious homes, and raising aesthetic standards in your surroundings.',
      soulUrgeDescription:
          'You deeply desire to be needed, appreciated, and surrounded by loving family, peace, and beautiful harmonious surroundings.',
      personalityDescription:
          'Warm, protective, artistic, and generous. People instinctively perceive you as a loving guardian figure who can soothe wounded spirits.',
      birthdayDescription:
          'Gifted with therapeutic presence, eye for design and symmetry, moral integrity, and exceptional parental warmth.',
      businessDescription:
          'Perfect for hospitality, healthcare, interior design, education, and wellness enterprises. Your name radiates nurturing warmth and responsibility, drawing loyal clientele who value personal care, beautiful spaces, and heartfelt community service.',
      strengths: [
        'Unconditional compassion',
        'Artistic aesthetics',
        'Protective loyalty',
        'Community leadership',
      ],
      challenges: [
        'Tendency to micromanage loved ones',
        'Martyr syndrome',
        'Difficulty letting go',
        'Self-neglect',
      ],
      careers: [
        'Doctor / Nurse',
        'Teacher / Educator',
        'Interior Architect',
        'Family Counselor',
        'Social Reformer',
      ],
      resonantGemstone: 'Rose Quartz / Opal',
      rulingElement: 'Earth / Venus',
    ),
    7: NumberMeaning(
      number: 7,
      title: 'The Mystic Scholar & Spiritual Seeker',
      archetype: 'The Wise Philosopher',
      keywords: [
        'Wisdom',
        'Analysis',
        'Spiritual Insight',
        'Solitude',
        'Truth',
      ],
      lifePathDescription:
          'Your path is the sacred quest for hidden truth, intellectual mastery, and spiritual wisdom. You look far beneath superficial appearances to decode the spiritual and scientific laws of the universe.',
      destinyDescription:
          'Destined to be an authority in specialized knowledge, scientific research, mystical philosophy, or esoteric understanding.',
      soulUrgeDescription:
          'Your soul longs for serene solitude, intellectual depth, communion with nature, and unvarnished cosmic truth.',
      personalityDescription:
          'Enigmatic, dignified, perceptive, and thoughtful. You possess a quiet depth that makes others feel you can see through their facades.',
      birthdayDescription:
          'Endowed with razor-sharp analytical powers, profound intuition, technical acumen, and an independent meditative mind.',
      businessDescription:
          'Suited for research firms, technology labs, data analytics, and specialized consulting. Your name carries the vibration of deep expertise and intellectual rigor, attracting clients who need precision, thoroughness, and cutting-edge technical insight.',
      strengths: [
        'Deep contemplative intellect',
        'Technical precision',
        'Spiritual intuition',
        'Discernment',
      ],
      challenges: [
        'Aloofness / cynicism',
        'Overthinking',
        'Secretiveness',
        'Emotional detachment',
      ],
      careers: [
        'Scientific Researcher',
        'Data Scientist / Cryptographer',
        'Philosopher',
        'Investigator',
        'Spiritual Teacher',
      ],
      resonantGemstone: 'Amethyst / Lapis Lazuli',
      rulingElement: 'Water / Neptune',
    ),
    8: NumberMeaning(
      number: 8,
      title: 'The Executive Powerhouse & Manifestor of Abundance',
      archetype: 'The Sovereign Leader',
      keywords: [
        'Abundance',
        'Executive Power',
        'Mastery',
        'Karma',
        'Efficiency',
      ],
      lifePathDescription:
          'Your path is the mastery of material reality, business leadership, and karmic justice. You are endowed with immense capacity to organize human and financial capital to achieve monumental goals.',
      destinyDescription:
          'Your destiny is to build financial empires, manage vast resources ethically, and use material power to create lasting philanthropic prosperity.',
      soulUrgeDescription:
          'You crave material mastery, high achievement, executive respect, and the autonomy that substantial wealth and influence provide.',
      personalityDescription:
          'Authoritative, polished, dignified, and undeniably powerful. You carry yourself with the natural gravitas of a global leader.',
      birthdayDescription:
          'Possesses superior commercial acumen, executive judgment, physical stamina, and understanding of karmic balance.',
      businessDescription:
          'The ultimate business number—powerfully suited for finance, real estate, investment, and corporate leadership. Your name resonates with abundance and authority, naturally attracting wealth, high-profile clients, and large-scale deals. Born to build empires.',
      strengths: [
        'Visionary execution',
        'Financial mastery',
        'Resilience under high pressure',
        'Fair judgment',
      ],
      challenges: [
        'Materialism',
        'Domineering attitude',
        'Suppression of vulnerability',
        'Workaholic burnout',
      ],
      careers: [
        'Investment Banker / CFO',
        'Corporate CEO',
        'Real Estate Mogul',
        'Judge / Magistrate',
        'Philanthropist',
      ],
      resonantGemstone: 'Sapphire / Obsidian',
      rulingElement: 'Earth / Saturn',
    ),
    9: NumberMeaning(
      number: 9,
      title: 'The Universal Humanitarian & Compassionate Sage',
      archetype: 'The Enlightened Philanthropist',
      keywords: [
        'Universal Love',
        'Compassion',
        'Idealism',
        'Artistry',
        'Completion',
      ],
      lifePathDescription:
          'Your journey represents the completion of the soul’s cycle—the integration of all lessons. You are here to serve universal humanity without prejudice, embodying forgiveness, wisdom, and selfless generosity.',
      destinyDescription:
          'Called to influence humanity on a broad global scale through art, social reform, humanitarian initiatives, and spiritual teachings.',
      soulUrgeDescription:
          'Your soul craves a world free of suffering, deep artistic beauty, spiritual fellowship, and contributing to the greater good of humankind.',
      personalityDescription:
          'Magnanimous, aristocratic, warm, and inspiring. People feel elevated and seen in your compassionate presence.',
      birthdayDescription:
          'Endowed with universal empathy, dramatic artistic talent, intuitive vision, and broad philosophical tolerance.',
      businessDescription:
          'Flourishes in non-profit organizations, global philanthropy, arts, and socially conscious enterprises. Your name carries the vibration of universal compassion, attracting customers and partners who share your vision of making the world a better, more beautiful place.',
      strengths: [
        'Boundless generosity',
        'Artistic brilliance',
        'Broad perspective',
        'Spiritual forgiveness',
      ],
      challenges: [
        'Difficulty with personal boundaries',
        'Living in impractical ideals',
        'Carrying world grief',
        'Mood swings',
      ],
      careers: [
        'International Humanitarian',
        'Diplomat / UN Envoy',
        'Environmental Leader',
        'Fine Artist / Musician',
        'Spiritual Mentor',
      ],
      resonantGemstone: 'Diamond / Clear Quartz',
      rulingElement: 'Fire / Mars & Neptune',
    ),
    11: NumberMeaning(
      number: 11,
      title: 'The Master Intuitive & Spiritual Illuminator (11/2)',
      archetype: 'The Cosmic Messenger',
      keywords: [
        'Spiritual Illumination',
        'High Intuition',
        'Inspiration',
        'Visionary',
        'Channeling',
      ],
      lifePathDescription:
          'As a Master Number 11, you are a spiritual antenna transmitting high-frequency insight into the world. You bridge the mundane and divine, inspiring thousands through your intuitive clarity and visionary ideas.',
      destinyDescription:
          'Destined to be an inspirational guide, spiritual reformer, or creative genius whose work awakens human consciousness.',
      soulUrgeDescription:
          'Your soul seeks spiritual enlightenment, profound mystical connection, and lifting humanity to a higher moral plane.',
      personalityDescription:
          'Ethereal, magnetic, sensitive, and deeply perceptive. Others sense an otherworldly luminescence in your energy.',
      birthdayDescription:
          'Endowed with lightning-flash intuition, prophetic dreams, poetic inspiration, and intense nervous energy.',
      businessDescription:
          'Resonates with visionary, consciousness-raising ventures\u2014coaching practices, wellness brands, spiritual publishing, and inspirational media. Your name carries an illuminating frequency that attracts people seeking meaning, so lead with your message rather than hard-sell tactics.',
      strengths: [
        'Visionary foresight',
        'High vibrational intuition',
        'Inspiring leadership',
        'Creative genius',
      ],
      challenges: [
        'Nervous exhaustion',
        'Over-sensory overload',
        'Imposter syndrome',
        'Self-criticism',
      ],
      careers: [
        'Spiritual Teacher',
        'Visionary Philosopher',
        'Psychic Counselor',
        'Inventive Artist',
        'Transformational Speaker',
      ],
      resonantGemstone: 'Labradorite / Selenite',
      rulingElement: 'Air & Spirit / Uranus',
    ),
    22: NumberMeaning(
      number: 22,
      title: 'The Master Builder & Manifestor of Dreams (22/4)',
      archetype: 'The World Architect',
      keywords: [
        'Master Builder',
        'Practical Vision',
        'Global Impact',
        'Monumental Success',
        'Transcendence',
      ],
      lifePathDescription:
          'The Master Number 22 is widely regarded as the most powerful creative vibration in numerology. You possess the spiritual vision of the 11 combined with the grounded structural genius of the 4, capable of manifesting monumental projects for humanity.',
      destinyDescription:
          'Destined to construct tangible systems, global institutions, or technological infrastructure that serve generations to come.',
      soulUrgeDescription:
          'Your soul is driven by grand, world-scale ambitions—leaving a permanent, uplifting legacy stamped upon human history.',
      personalityDescription:
          'Commanding, composed, remarkably capable, and possessing quiet monumental strength. When you speak, people know reality will shift.',
      birthdayDescription:
          'Gifted with supreme executive power, infallible practical intuition, and ability to handle immense responsibility calmly.',
      businessDescription:
          'Built for enterprises of scale\u2014infrastructure, international expansion, institution-building, and legacy ventures. Your name vibrates with master-builder authority, equipping you to turn sweeping visions into durable organizations that outlast you.',
      strengths: [
        'Unrivaled manifestation power',
        'Vast organizational genius',
        'Unshakable perseverance',
        'Global vision',
      ],
      challenges: [
        'Crushing internal pressure',
        'Fear of failure on high stage',
        'Impatience with small thinkers',
      ],
      careers: [
        'Global Enterprise Founder',
        'Megaproject Architect',
        'Statesperson',
        'International Planner',
        'Pioneering Engineer',
      ],
      resonantGemstone: 'Jade / Black Tourmaline',
      rulingElement: 'Earth & Spirit / Vulcan',
    ),
    33: NumberMeaning(
      number: 33,
      title: 'The Master Teacher & Avatar of Compassion (33/6)',
      archetype: 'The Cosmic Healer',
      keywords: [
        'Christ Consciousness',
        'Universal Healing',
        'Selfless Devotion',
        'Spiritual Guidance',
        'Wisdom',
      ],
      lifePathDescription:
          'The rarest of Master Numbers, the Master Teacher 33 represents pure selfless devotion, universal love, and spiritual enlightenment in practical service. You uplift the collective vibration of everyone who crosses your path.',
      destinyDescription:
          'Called to be a beacon of unconditional love, guiding communities through profound collective transformation and healing.',
      soulUrgeDescription:
          'Your soul desires the alleviation of all suffering and the realization of universal peace and spiritual brotherhood.',
      personalityDescription:
          'Radiates serene, healing warmth and unconditional acceptance. Your aura offers immediate solace to distressed souls.',
      businessDescription:
          'Thrives in healing, education, and community-centred enterprises\u2014clinics, training academies, counselling practices, and social ventures. Your name carries nurturing authority that earns deep trust; guard against over-giving and price your service fairly.',
      birthdayDescription:
          'Gifted with miraculous empathy, artistic grace, healing touch, and selfless wisdom beyond standard human years.',
      strengths: [
        'Miraculous compassion',
        'Spiritual healing presence',
        'Supreme artistic touch',
        'Selfless wisdom',
      ],
      challenges: [
        'Carrying the emotional weight of the world',
        'Boundary dissolution',
        'Martyrdom',
      ],
      careers: [
        'Spiritual Leader',
        'Master Holistic Healer',
        'World Philanthropist',
        'Pioneering Social Saint',
        'Master Artist',
      ],
      resonantGemstone: 'Moldavite / Rose Quartz',
      rulingElement: 'All Elements / Divine Spirit',
    ),
  };

  /// One-line venture character for each candidate business number (1..9).
  /// Used by the Business Number suggestion engine.
  static const Map<int, String> businessVentureStyles = {
    1: 'Founder-led startups, original products, and solo practices where you hold the wheel.',
    2: 'Partnerships, agencies, and service firms that run on trust, mediation, and repeat clients.',
    3: 'Creative studios, media, hospitality, and any brand that sells through charm and visibility.',
    4: 'Systems-heavy trades\u2014construction, logistics, accounting\u2014built on process and reliability.',
    5: 'Travel, e-commerce, and fast-pivoting tech where change itself is the product.',
    6: 'Wellness, education, food, and home\u2014businesses people come back to for care.',
    7: 'Research, niche expertise, and premium consulting sold on depth rather than volume.',
    8: 'Finance, property, and scale\u2014the strongest raw wealth current, and the least forgiving.',
    9: 'Mission-driven, non-profit, and arts ventures whose story matters as much as the margin.',
  };

  /// Practical places a chosen business number can be expressed.
  static const List<String> businessNumberApplications = [
    'Trading / brand name',
    'Domain or handle',
    'Registration number',
    'Office or unit number',
    'Launch date',
  ];

  static const Map<int, String> personalYearGuidance = {
    1: 'Year 1: A New 9-Year Cycle Begins. Plant seeds, take bold initiatives, launch new projects, and assert your personal independence. The universe supports fresh beginnings.',
    2: 'Year 2: Cultivation & Patience. Nurture the seeds planted last year. Focus on partnerships, diplomatic alliances, patience, and fine-tuning details behind the scenes.',
    3: 'Year 3: Creative Expansion & Social Joy. Your self-expression blossoms. Express yourself through writing, public engagement, creative arts, and joyful celebration.',
    4: 'Year 4: Discipline & Foundation Building. Roll up your sleeves and construct the solid structures. Focus on health, career systems, savings, and physical grounding.',
    5: 'Year 5: Major Shifts & Dynamic Freedom. The midpoint of the cycle brings winds of change, travel, new opportunities, and breaking free from outdated limitations.',
    6: 'Year 6: Family, Home & Harmonious Responsibilities. Dedicate your energy to loved ones, home improvement, marriage, health, and community service.',
    7: 'Year 7: Spiritual Sabbatical & Inner Deepening. Step back into study, meditation, rest, and intellectual research. Inner growth triumphs over outer ambition this year.',
    8: 'Year 8: Harvest, Power & Material Manifestation. The fruits of your 9-year labor arrive. Step into executive authority, financial expansion, and karmic harvest.',
    9: 'Year 9: Completion & Sacred Release. Clear out the old, forgive debts and grievances, complete unfinished business, and prepare your slate for the next 9-year cycle.',
  };

  static const Map<int, String> karmicLessonDescriptions = {
    1: 'Missing 1: Needs to cultivate self-confidence, initiative, and assertiveness. Practice making independent decisions without waiting for validation.',
    2: 'Missing 2: Needs to develop patience, diplomatic tact, and listening skills. Learn to collaborate gracefully and trust your emotional intuition.',
    3: 'Missing 3: Needs to unblock joyful self-expression and creativity. Overcome fear of speaking up, share your talents, and embrace healthy optimism.',
    4: 'Missing 4: Needs to build discipline, punctuality, and organization. Practice consistency and respect for step-by-step methodology.',
    5: 'Missing 5: Needs to welcome healthy change, overcome rigidity, and embrace adaptability. Step out of your comfort zone into adventure.',
    6: 'Missing 6: Needs to embrace compassionate responsibility and balance family service without running away from domestic duties.',
    7: 'Missing 7: Needs to deepen faith, cultivate solitude, and explore spiritual/intellectual understanding rather than staying on the surface.',
    8: 'Missing 8: Needs to master practical business sense, financial stewardship, and healthy relationship with power and material abundance.',
    9: 'Missing 9: Needs to expand empathy to universal humanitarian love, practice forgiveness, and release narrow self-centered attitudes.',
  };
}
