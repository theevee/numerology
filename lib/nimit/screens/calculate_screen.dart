import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../../constants/numerology_interpretations.dart';
import '../../models/numerology_models.dart';
import '../../services/numerology_calculator.dart';
import '../app_state.dart';
import '../services/bazi_service.dart';
import '../services/khmer_year_service.dart';
import '../services/life_graph_service.dart';
import '../theme.dart';
import '../widgets/bazi_views.dart';
import '../widgets/common.dart';
import '../widgets/life_graph_chart.dart';
import 'karmic_detail_screen.dart';
import 'profile_form.dart';

/// Free calculators for anyone: name and business numerology, BaZi, the
/// Napoleon life graph and Khmer traditional age. Nothing here is saved.
class CalculateScreen extends StatelessWidget {
  const CalculateScreen({super.key});

  static final _options = <_CalcOption>[
    _CalcOption(
      title: 'Name Numerology',
      subtitle: 'Destiny, Soul Urge & Personality of any name',
      icon: Icons.badge_outlined,
      colors: const [Color(0xFF3DB3AE), Color(0xFF237F7D)],
      builder: () => const _NameCalc(),
    ),
    _CalcOption(
      title: 'Business',
      subtitle: 'Name number, launch date & fit with the owner',
      icon: Icons.storefront_outlined,
      colors: const [Color(0xFFE2B56A), Color(0xFFB4823A)],
      builder: () => const _BusinessCalc(),
    ),
    _CalcOption(
      title: 'BaZi',
      subtitle: 'Four Pillars for anyone',
      icon: Icons.grid_view_rounded,
      colors: const [Color(0xFFF09A55), Color(0xFFD06A2A)],
      builder: () => const _BaziCalc(),
    ),
    _CalcOption(
      title: 'Napoleon',
      subtitle: 'Life graph: highs, lows & zero years',
      icon: Icons.show_chart,
      colors: const [Color(0xFF9A82E0), Color(0xFF6A51BF)],
      builder: () => const _NapoleonCalc(),
    ),
    _CalcOption(
      title: 'Khmer Age',
      subtitle: 'Age by Khmer year, animal & Sak',
      icon: Icons.cake_outlined,
      colors: const [Color(0xFFD688B4), Color(0xFFAE5A8A)],
      builder: () => const _KhmerAgeCalc(),
    ),
  ];

  void _open(BuildContext context, _CalcOption o) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          behavior: HitTestBehavior.translucent,
          child: DetailScaffold(title: o.title, body: o.builder()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hero = _options.first;
    final rest = _options.skip(1).toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            const SizedBox(height: 8),
            const Text(
              'Calculate',
              style: TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 30,
                color: NimitColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Run a reading for anyone: family, friends, a business.',
              style: NimitText.body,
            ),
            const SizedBox(height: 20),
            _OptionCard(
              option: hero,
              wide: true,
              onTap: () => _open(context, hero),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.98,
              children: [
                for (final o in rest)
                  _OptionCard(option: o, onTap: () => _open(context, o)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalcOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final Widget Function() builder;

  const _CalcOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.builder,
  });
}

class _OptionCard extends StatelessWidget {
  final _CalcOption option;
  final bool wide;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final iconBox = Container(
      width: wide ? 58 : 50,
      height: wide ? 58 : 50,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Icon(option.icon, color: Colors.white, size: wide ? 30 : 26),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          option.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: wide ? 20 : 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          option.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 12.5,
            height: 1.3,
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: option.colors,
        ),
        boxShadow: [
          BoxShadow(
            color: option.colors.last.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Decorative ring
              Positioned(
                right: -26,
                top: -26,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                      width: 14,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: wide
                    ? Row(
                        children: [
                          iconBox,
                          const SizedBox(width: 16),
                          Expanded(child: texts),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [iconBox, const Spacer(), texts],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- shared

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool optional;

  /// Pick a coming date (from today, up to five years ahead) instead of a
  /// birth date.
  final bool future;
  final IconData icon;

  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
    this.future = false,
    this.icon = Icons.cake_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? (future ? today : DateTime(now.year - 25)),
          firstDate: future ? today : DateTime(1900),
          lastDate: DateTime(now.year + (future ? 5 : 1), 12, 31),
          helpText: tr(label),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: tr(label),
          prefixIcon: Icon(icon),
          suffixIcon: optional && value != null
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => onChanged(null),
                )
              : null,
        ),
        child: Text(
          value == null
              ? (optional ? 'Optional' : 'Select date')
              : DateFormat('MMMM d, yyyy').format(value!),
          style: TextStyle(
            color: value == null ? NimitColors.inkMuted : NimitColors.ink,
          ),
        ),
      ),
    );
  }
}

class _UseMine extends StatelessWidget {
  final VoidCallback onTap;
  const _UseMine({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(
          Icons.person_outline,
          size: 16,
          color: NimitColors.goldDeep,
        ),
        label: const Text(
          'Use my details',
          style: TextStyle(color: NimitColors.goldDeep, fontSize: 13),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Hint(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        children: [
          TintCircle(icon: icon, size: 56),
          const SizedBox(height: 12),
          Text(text, style: NimitText.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- name

class _NameCalc extends StatefulWidget {
  const _NameCalc();

  @override
  State<_NameCalc> createState() => _NameCalcState();
}

class _NameCalcState extends State<_NameCalc> {
  final _name = TextEditingController();
  DateTime? _birth;

  /// The name and birth date last checked; results show only for these, so
  /// nothing is worked out while the user is still typing.
  String? _checkedName;
  DateTime? _checkedBirth;

  bool get _canCheck => _name.text.trim().length >= 2 && _hasLetters;

  void _check() {
    FocusScope.of(context).unfocus();
    setState(() {
      _checkedName = _name.text.trim();
      _checkedBirth = _birth;
    });
  }

  void _clearResults() {
    if (_checkedName != null) {
      _checkedName = null;
      _checkedBirth = null;
    }
  }

  Future<void> _createProfile() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    NumerologyProfile? added;
    await ProfileForm.showSheet(
      context,
      title: 'New Profile',
      initialName: _name.text.trim(),
      initialBirth: _birth,
      submitLabel: 'Add and switch',
      onSubmit: (p) async {
        await state.saveProfile(p);
        added = p;
      },
    );
    if (added != null) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Now viewing ${added!.fullName}'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _hasLetters => RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(_name.text);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _UseMine(
          onTap: () {
            final p = AppScope.read(context).active!;
            setState(() {
              _name.text = p.fullName;
              _birth = p.birthDate;
              _clearResults();
            });
          },
        ),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          inputFormatters: latinNameInput,
          decoration: InputDecoration(
            labelText: tr('Full name'),
            helperText: tr('Latin letters only'),
            prefixIcon: Icon(Icons.badge_outlined),
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _canCheck ? _check() : null,
          onChanged: (_) => setState(_clearResults),
        ),
        const SizedBox(height: 12),
        _DateField(
          label: 'Date of birth',
          value: _birth,
          optional: true,
          onChanged: (d) => setState(() {
            _birth = d;
            _clearResults();
          }),
        ),
        const SizedBox(height: 16),
        GoldButton(
          label: 'Check name',
          icon: Icons.calculate_outlined,
          onPressed: _canCheck ? _check : null,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _canCheck ? _createProfile : null,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Create profile'),
        ),
        if (_checkedName == null)
          const _Hint(
            Icons.abc,
            'Enter a name and tap Check name to see its Destiny, Soul Urge and Personality numbers. Add a birth date for the Life Path too.',
          )
        else
          ..._results(_checkedName!, _checkedBirth),
      ],
    );
  }

  List<Widget> _results(String name, DateTime? birth) {
    final destiny = NumerologyCalculator.calculateDestiny(name);
    final soul = NumerologyCalculator.calculateSoulUrge(name);
    final personality = NumerologyCalculator.calculatePersonality(name);
    final lifePath = birth == null
        ? null
        : NumerologyCalculator.calculateLifePath(birth);
    final lessons = NumerologyCalculator.detectKarmicLessons(name);
    final debts = birth == null
        ? NumerologyCalculator.detectNameKarmicDebts(name)
        : NumerologyCalculator.detectKarmicDebts(birth, name, lifePath!);
    final letters = destiny.letterBreakdown;

    String? text(int n, String Function(NumberMeaning) pick) {
      final m = NumerologyInterpretations.numberMeanings[n];
      return m == null ? null : pick(m);
    }

    return [
      const SizedBox(height: 16),
      NimitCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            if (lifePath != null) _Big('Life Path', lifePath.number),
            _Big('Destiny', destiny.number),
            _Big('Soul Urge', soul.number),
            _Big('Personality', personality.number),
          ],
        ),
      ),
      const SectionTitle('Letter Values'),
      NimitCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final l in letters)
                  Container(
                    width: 34,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: l.isVowel
                          ? NimitColors.goldWash
                          : NimitColors.cream,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: l.isVowel
                            ? NimitColors.goldSoft
                            : NimitColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l.letter,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: NimitColors.ink,
                          ),
                        ),
                        Text(
                          '${l.value}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: NimitColors.goldDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Highlighted letters are vowels (Soul Urge). The others are consonants (Personality). All letters together make the Destiny number.',
              style: NimitText.caption,
            ),
          ],
        ),
      ),
      const SectionTitle('Meanings'),
      if (lifePath != null)
        _MeaningCard(
          'Life Path',
          lifePath.number,
          text(lifePath.number, (m) => m.lifePathDescription),
        ),
      _MeaningCard(
        'Destiny',
        destiny.number,
        text(destiny.number, (m) => m.destinyDescription),
      ),
      _MeaningCard(
        'Soul Urge',
        soul.number,
        text(soul.number, (m) => m.soulUrgeDescription),
      ),
      _MeaningCard(
        'Personality',
        personality.number,
        text(personality.number, (m) => m.personalityDescription),
      ),
      if (lessons.isNotEmpty) ...[
        const SectionTitle('Missing Numbers (Karmic Lessons)'),
        NimitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KarmicNumberRow(numbers: lessons, sourceFor: (_) => name.trim()),
              const SizedBox(height: 10),
              const Text(
                'These numbers do not appear in the name. They point to qualities this person is here to learn. Tap a number to learn more.',
                style: NimitText.caption,
              ),
            ],
          ),
        ),
      ],
      const SectionTitle('Karmic Debts'),
      NimitCard(
        child: debts.isEmpty
            ? Text(
                birth == null
                    ? 'No 13, 14, 16 or 19 in the Destiny, Soul Urge or Personality totals. Add a birth date to check the birth day and Life Path too.'
                    : 'No 13, 14, 16 or 19 in the birth day, Life Path, Destiny, Soul Urge or Personality totals.',
                style: NimitText.body,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KarmicDebtList(debts: debts),
                  const SizedBox(height: 6),
                  const Text(
                    '13, 14, 16 or 19 appearing while a number is reduced. Tap one to learn more.',
                    style: NimitText.caption,
                  ),
                ],
              ),
      ),
    ];
  }
}

class _Big extends StatelessWidget {
  final String label;
  final int value;
  const _Big(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontFamily: kSerif,
            fontFamilyFallback: kSerifFallback,
            fontSize: 30,
            color: NimitColors.goldDeep,
          ),
        ),
        Text(label, style: NimitText.caption),
      ],
    );
  }
}

class _MeaningCard extends StatelessWidget {
  final String label;
  final int number;
  final String? text;
  const _MeaningCard(this.label, this.number, this.text);

  @override
  Widget build(BuildContext context) {
    final m = NumerologyInterpretations.numberMeanings[number];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NimitCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TintCircle(text: '$number', color: NimitColors.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: NimitText.caption),
                  if (m != null) Text(m.archetype, style: NimitText.section),
                  const SizedBox(height: 4),
                  Text(text ?? '', style: NimitText.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- BaZi

class _BaziCalc extends StatefulWidget {
  const _BaziCalc();

  @override
  State<_BaziCalc> createState() => _BaziCalcState();
}

class _BaziCalcState extends State<_BaziCalc> {
  DateTime? _birth;
  int? _hour;
  bool? _male;
  int _tab = 0;

  static String _hourLabel(int h) {
    final branch = Branch(((h + 1) ~/ 2) % 12);
    final start = (branch.index * 2 + 23) % 24;
    final end = (start + 2) % 24;
    String f(int x) => '${x.toString().padLeft(2, '0')}:00';
    return '${f(start)}–${f(end)} · ${branch.char} ${branch.animal}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _UseMine(
          onTap: () => setState(() {
            final me = AppScope.read(context).active!;
            _birth = me.birthDate;
            _male = me.isMale;
            final h = me.birthHour;
            // Snap to the dropdown's two-hour block value.
            _hour = h == null ? null : ((h + 1) ~/ 2 % 12) * 2;
          }),
        ),
        _DateField(
          label: 'Date of birth',
          value: _birth,
          onChanged: (d) => setState(() => _birth = d),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int?>(
          key: ValueKey(_hour),
          initialValue: _hour,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: tr('Birth hour'),
            prefixIcon: Icon(Icons.schedule),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Unknown')),
            for (int i = 0; i < 12; i++)
              DropdownMenuItem(value: i * 2, child: Text(_hourLabel(i * 2))),
          ],
          onChanged: (v) => setState(() => _hour = v),
        ),
        if (_birth == null)
          const _Hint(
            Icons.grid_view_rounded,
            'Pick a birth date to see the Four Pillars. Add the birth hour for the Hour pillar.',
          )
        else
          ..._results(),
      ],
    );
  }

  List<Widget> _results() {
    final base = BaziService.chartFor(_birth!);
    final chart = BaziChart(
      hour: _hour == null
          ? null
          : BaziService.hourPillar(_hour!, base.day.stem),
      day: base.day,
      month: base.month,
      year: base.year,
    );
    return [
      const SizedBox(height: 18),
      SegmentTabs(
        labels: baziTabs,
        selected: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
      SwipeTabs(
        selected: _tab,
        count: baziTabs.length,
        onChanged: (i) => setState(() => _tab = i),
        child: BaziTabContent(
          tab: _tab,
          chart: chart,
          birth: _birth!,
          hourNote: chart.hour == null
              ? 'Add the birth hour to see the Hour pillar.'
              : 'Hour pillar from the ${_hourLabel(_hour!)} hour.',
          male: _male,
          onGender: (m) => setState(() => _male = m),
        ),
      ),
    ];
  }
}

// ---------------------------------------------------------------- Napoleon

class _NapoleonCalc extends StatefulWidget {
  const _NapoleonCalc();

  @override
  State<_NapoleonCalc> createState() => _NapoleonCalcState();
}

class _NapoleonCalcState extends State<_NapoleonCalc> {
  DateTime? _birth;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _UseMine(
          onTap: () =>
              setState(() => _birth = AppScope.read(context).active!.birthDate),
        ),
        _DateField(
          label: 'Date of birth',
          value: _birth,
          onChanged: (d) => setState(() => _birth = d),
        ),
        if (_birth == null)
          const _Hint(
            Icons.show_chart,
            'Pick a birth date to see the life graph: which 12-year periods rise, fall, or touch 0.',
          )
        else
          ..._results(LifeGraphService.graphFor(_birth!)),
      ],
    );
  }

  List<Widget> _results(LifeGraph g) {
    final year = DateTime.now().year;
    final current = g.periodForYear(year);
    final zeros = g.zeroPeriods;

    return [
      const SizedBox(height: 16),
      NimitCard(
        color: NimitColors.goldWash,
        child: Column(
          children: [
            const Text('Day & month × birth year', style: NimitText.caption),
            const SizedBox(height: 4),
            Text(
              g.formula,
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 22,
                color: NimitColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Each digit is one 12-year period of life, from birth',
              style: NimitText.caption,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      NimitCard(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
        child: SizedBox(
          height: 220,
          child: LifeGraphChart(graph: g, currentYear: year),
        ),
      ),
      const SizedBox(height: 14),
      if (current != null)
        NimitCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TintCircle(
                text: '${current.level}',
                color: current.level == 0 ? NimitColors.fire : NimitColors.gold,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Now: ${current.startYear}–${current.endYear} · ${LifeGraphService.levelLabel(current.level)}',
                      style: NimitText.section,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LifeGraphService.levelMeaning(current.level),
                      style: NimitText.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      if (zeros.isNotEmpty) ...[
        const SizedBox(height: 10),
        NimitCard(
          color: const Color(0xFFFBEDEA),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: NimitColors.fire),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Down to 0 in ${zeros.map((p) => '${p.startYear}–${p.endYear} (age ${p.startAge}–${p.endAge})').join(', ')}. '
                  'Take extra care in these years.',
                  style: NimitText.body.copyWith(color: NimitColors.ink),
                ),
              ),
            ],
          ),
        ),
      ],
      const SectionTitle('Period by Period'),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, p) in g.periods.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _PeriodRow(
                period: p,
                trend: g.trendAt(i),
                isCurrent: p == current,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Peak: ${g.peak.startYear}–${g.peak.endYear} (level ${g.peak.level}).',
        textAlign: TextAlign.center,
        style: NimitText.caption,
      ),
    ];
  }
}

class _PeriodRow extends StatelessWidget {
  final LifePeriod period;
  final Trend trend;
  final bool isCurrent;

  const _PeriodRow({
    required this.period,
    required this.trend,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (trend) {
      Trend.up => (Icons.trending_up, NimitColors.jade),
      Trend.down => (Icons.trending_down, NimitColors.fire),
      Trend.flat => (Icons.trending_flat, NimitColors.inkMuted),
      Trend.start => (Icons.child_friendly_outlined, NimitColors.gold),
    };
    return Container(
      color: isCurrent ? NimitColors.goldWash : null,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${period.startYear}–${period.endYear}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: NimitColors.ink,
                  ),
                ),
                Text(
                  'Age ${period.startAge}–${period.endAge}',
                  style: NimitText.caption,
                ),
              ],
            ),
          ),
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              LifeGraphService.levelLabel(period.level) +
                  (isCurrent ? ' · now' : ''),
              style: NimitText.body.copyWith(height: 1.2),
            ),
          ),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: period.level == 0
                  ? NimitColors.fire
                  : NimitColors.gold.withValues(
                      alpha: 0.15 + period.level * 0.08,
                    ),
            ),
            child: Text(
              '${period.level}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: period.level == 0 || period.level >= 6
                    ? Colors.white
                    : NimitColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Khmer age

class _KhmerAgeCalc extends StatefulWidget {
  const _KhmerAgeCalc();

  @override
  State<_KhmerAgeCalc> createState() => _KhmerAgeCalcState();
}

class _KhmerAgeCalcState extends State<_KhmerAgeCalc> {
  DateTime? _birth;
  DateTime? _asOf;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _UseMine(
          onTap: () =>
              setState(() => _birth = AppScope.read(context).active!.birthDate),
        ),
        _DateField(
          label: 'Date of birth',
          value: _birth,
          onChanged: (d) => setState(() => _birth = d),
        ),
        const SizedBox(height: 12),
        _DateField(
          label: 'Age on (leave empty for today)',
          value: _asOf,
          optional: true,
          onChanged: (d) => setState(() => _asOf = d),
        ),
        if (_birth == null)
          const _Hint(
            Icons.cake_outlined,
            'Pick a birth date to count age the Khmer way: the birth year counts as 1, and a year is added at every Khmer New Year.',
          )
        else
          ..._results(KhmerYearService.calculate(_birth!, asOf: _asOf)),
      ],
    );
  }

  List<Widget> _results(KhmerAgeResult r) {
    final dateFmt = DateFormat('MMM d, yyyy');
    final isToday = _asOf == null;
    return [
      const SizedBox(height: 16),
      NimitCard(
        color: NimitColors.goldWash,
        child: Column(
          children: [
            const Text('Khmer age', style: NimitText.caption),
            const SizedBox(height: 2),
            Text(
              '${r.khmerAge} years',
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 30,
                color: NimitColors.ink,
              ),
            ),
            Text(
              'Counted by Khmer year',
              style: NimitText.section.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            Text(
              'International age: ${r.internationalAge} '
              '${isToday ? 'today' : 'on ${dateFmt.format(r.asOf)}'}',
              style: NimitText.body,
            ),
          ],
        ),
      ),
      const SectionTitle('Born in'),
      NimitCard(
        child: Row(
          children: [
            TintCircle(
              text: '${r.birthYear.sak}',
              color: NimitColors.amber,
              size: 48,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.birthYear.animal} year',
                    style: NimitText.section.copyWith(fontSize: 17),
                  ),
                  Text(
                    '${r.birthYear.sakName} (Sak ${r.birthYear.sak})',
                    style: NimitText.body,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chula Sakarat ${r.birthYear.chulaSakarat} · '
                    'Buddhist Era ${r.buddhistEraFor(r.birthDate)}',
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SectionTitle('Current Khmer Year'),
      NimitCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.currentYear.displayName, style: NimitText.section),
            Text(
              'Began at Khmer New Year ${r.currentYear.startYear} · '
              'Chula Sakarat ${r.currentYear.chulaSakarat}',
              style: NimitText.body,
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(
                  Icons.celebration_outlined,
                  color: NimitColors.gold,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Turns ${r.khmerAge + 1} at Khmer New Year, '
                    '${DateFormat('MMMM d, yyyy').format(r.nextNewYear)} '
                    '(${r.daysToNextNewYear} days).',
                    style: NimitText.body,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      if (r.nearNewYearBoundary) ...[
        const SizedBox(height: 10),
        NimitCard(
          color: const Color(0xFFFBEDEA),
          child: Text(
            'Born close to Khmer New Year (13–16 April). The exact switch time changes each year. '
            'If born before it, the birth year is the ${KhmerYear(r.birthDate.year - 1).displayName}.',
            style: NimitText.body.copyWith(color: NimitColors.ink),
          ),
        ),
      ],
      const SizedBox(height: 12),
      const Text(
        'The Khmer year starts at Khmer New Year (taken as 14 April). '
        'Buddhist Era changes at Visak Bochea, around May.',
        style: NimitText.caption,
        textAlign: TextAlign.center,
      ),
    ];
  }
}

// ---------------------------------------------------------------- business

/// Opens the business calculator on its own, with the active profile filled
/// in as the owner so the fit and suggested numbers show at once.
void openBusinessCalculator(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: const DetailScaffold(
          title: 'Business',
          body: _BusinessCalc(fillOwner: true),
        ),
      ),
    ),
  );
}

class _BusinessCalc extends StatefulWidget {
  /// Start with the active profile as the owner.
  final bool fillOwner;
  const _BusinessCalc({this.fillOwner = false});

  @override
  State<_BusinessCalc> createState() => _BusinessCalcState();
}

class _BusinessCalcState extends State<_BusinessCalc> {
  final _business = TextEditingController();
  final _owner = TextEditingController();
  DateTime? _ownerBirth;
  DateTime? _launch;
  int _tab = 0;

  /// How far ahead the best launch dates are searched.
  static const _launchWindowDays = 60;

  @override
  void initState() {
    super.initState();
    if (widget.fillOwner) {
      final p = AppScope.read(context).active;
      if (p != null) {
        _owner.text = p.fullName;
        _ownerBirth = p.birthDate;
      }
    }
  }

  @override
  void dispose() {
    _business.dispose();
    _owner.dispose();
    super.dispose();
  }

  static bool _hasLetters(String s) => RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(s);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        UnderlineTabs(
          labels: const ['Business name', 'Launch date'],
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 18),
        if (_tab == 0) ...[
          TextField(
            controller: _business,
            textCapitalization: TextCapitalization.words,
            inputFormatters: latinNameInput,
            decoration: InputDecoration(
              labelText: tr('Business name'),
              helperText: tr('Latin letters only'),
              prefixIcon: Icon(Icons.storefront_outlined),
            ),
            onChanged: (_) => setState(() {}),
          ),
          ..._ownerFields('Owner (optional)'),
          if (!_hasLetters(_business.text))
            const _Hint(
              Icons.storefront_outlined,
              'Type a business name to see its number. Add the owner to check how well the name suits them and which numbers suit them best.',
            )
          else
            ..._results(),
        ] else
          ..._launchSection(),
      ],
    );
  }

  /// The owner's name and birth date, shared by both tabs.
  List<Widget> _ownerFields(String title) => [
    SectionTitle(
      title,
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      trailing: _UseMine(
        onTap: () {
          final p = AppScope.read(context).active!;
          setState(() {
            _owner.text = p.fullName;
            _ownerBirth = p.birthDate;
          });
        },
      ),
    ),
    TextField(
      controller: _owner,
      textCapitalization: TextCapitalization.words,
      inputFormatters: latinNameInput,
      decoration: InputDecoration(
        labelText: tr("Owner's full name"),
        helperText: tr('Latin letters only'),
        prefixIcon: Icon(Icons.person_outline),
      ),
      onChanged: (_) => setState(() {}),
    ),
    const SizedBox(height: 12),
    _DateField(
      label: "Owner's date of birth",
      value: _ownerBirth,
      optional: true,
      onChanged: (d) => setState(() => _ownerBirth = d),
    ),
  ];

  /// Every business number 1-9 ranked for the owner, or null until the
  /// owner's name and birth date are in.
  List<BusinessNumberSuggestion>? _ownerSuggestions() {
    if (!_hasLetters(_owner.text) || _ownerBirth == null) return null;
    final name = _owner.text.trim();
    return NumerologyCalculator.suggestBusinessNumbers(
      lifePath: NumerologyCalculator.calculateLifePath(_ownerBirth!).number,
      destiny: NumerologyCalculator.calculateDestiny(name).number,
      soulUrge: NumerologyCalculator.calculateSoulUrge(name).number,
    );
  }

  /// A date's number: all its digits added and reduced, like a Life Path.
  static int _dateNumber(DateTime d) =>
      NumerologyCalculator.calculateLifePath(d).number;

  static Color _fitColor(BusinessFit fit) => switch (fit) {
    BusinessFit.excellent => NimitColors.jade,
    BusinessFit.favorable => NimitColors.teal,
    BusinessFit.neutral => NimitColors.amber,
    BusinessFit.strained => NimitColors.fire,
  };

  List<Widget> _launchSection() {
    final suggestions = _ownerSuggestions();
    final widgets = <Widget>[
      const Text(
        'A launch or opening date carries its own number: every digit of the date added together. Choose a day whose number suits the owner.',
        style: NimitText.caption,
      ),
      const SizedBox(height: 12),
      _DateField(
        label: 'Planned launch date',
        value: _launch,
        optional: true,
        future: true,
        icon: Icons.rocket_launch_outlined,
        onChanged: (d) => setState(() => _launch = d),
      ),
      ..._ownerFields('Owner'),
    ];

    if (suggestions == null) {
      widgets.add(
        const _Hint(
          Icons.rocket_launch_outlined,
          "Add the owner's name and birth date to find launch dates that suit them.",
        ),
      );
      return widgets;
    }

    BusinessNumberSuggestion fitOf(int n) => suggestions.firstWhere(
      (s) => s.number == NumerologyCalculator.toSingleDigitBase(n),
    );

    if (_launch != null) {
      final n = _dateNumber(_launch!);
      final fit = fitOf(n);
      final color = _fitColor(fit.fit);
      final meaning = NumerologyInterpretations.meaningOf(n);
      final nameNumber = _hasLetters(_business.text)
          ? NumerologyCalculator.calculateDestiny(_business.text.trim()).number
          : null;
      widgets.addAll([
        const SizedBox(height: 12),
        NimitCard(
          color: Color.alphaBlend(
            color.withValues(alpha: 0.08),
            NimitColors.card,
          ),
          child: Column(
            children: [
              const Text('Launch date number', style: NimitText.caption),
              Text(
                '$n',
                style: TextStyle(
                  fontFamily: kSerif,
                  fontFamilyFallback: kSerifFallback,
                  fontSize: 48,
                  color: color,
                ),
              ),
              Text(meaning.archetype, style: NimitText.title),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TagChip(fit.fit.label, color: color),
                  const SizedBox(width: 8),
                  Text(
                    '${fit.affinityScore}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                fit.ventureStyle,
                textAlign: TextAlign.center,
                style: NimitText.body,
              ),
              if (nameNumber != null) ...[
                const SizedBox(height: 10),
                Text(
                  'With the business name $nameNumber: '
                  '${NumerologyCalculator.harmonyBetween(nameNumber, n)}% harmony',
                  textAlign: TextAlign.center,
                  style: NimitText.caption,
                ),
              ],
              if (!fit.isRecommended) ...[
                const SizedBox(height: 10),
                const Text(
                  'This day is not one of the owner\'s best numbers. Pick one of the dates below if you can.',
                  textAlign: TextAlign.center,
                  style: NimitText.caption,
                ),
              ],
            ],
          ),
        ),
      ]);
    }

    // The coming days that land on one of the owner's top 3 numbers.
    final top = suggestions.take(3).map((s) => s.number).toSet();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates =
        [
              for (var i = 0; i < _launchWindowDays; i++)
                DateTime(today.year, today.month, today.day + i),
            ]
            .where(
              (d) => top.contains(
                NumerologyCalculator.toSingleDigitBase(_dateNumber(d)),
              ),
            )
            .take(8)
            .toList();

    widgets.addAll([
      const SectionTitle('Best launch dates'),
      Text(
        "Days in the next $_launchWindowDays days that carry one of the owner's "
        'top 3 numbers (${top.join(', ')}). Tap one to check it.',
        style: NimitText.caption,
      ),
      const SizedBox(height: 12),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            for (final (i, d) in dates.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _LaunchDateRow(
                date: d,
                number: _dateNumber(d),
                fit: fitOf(_dateNumber(d)),
                color: _fitColor(fitOf(_dateNumber(d)).fit),
                selected: d == _launch,
                onTap: () => setState(() => _launch = d),
              ),
            ],
          ],
        ),
      ),
    ]);
    return widgets;
  }

  List<Widget> _results() {
    final name = NumerologyCalculator.calculateDestiny(_business.text.trim());
    final base = NumerologyCalculator.toSingleDigitBase(name.number);
    final meaning = NumerologyInterpretations.meaningOf(name.number);
    final hasOwner = _hasLetters(_owner.text) && _ownerBirth != null;

    final widgets = <Widget>[
      const SizedBox(height: 18),
      NimitCard(
        color: NimitColors.goldWash,
        child: Column(
          children: [
            const Text('Business name number', style: NimitText.caption),
            Text(
              '${name.number}',
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 48,
                color: NimitColors.goldDeep,
              ),
            ),
            Text(meaning.archetype, style: NimitText.title),
            const SizedBox(height: 8),
            Text(
              meaning.businessDescription,
              textAlign: TextAlign.center,
              style: NimitText.body,
            ),
          ],
        ),
      ),
      const SectionTitle('Best suited for'),
      NimitCard(
        child: Text(
          NumerologyInterpretations.businessVentureStyles[base] ?? '',
          style: NimitText.body,
        ),
      ),
      const SectionTitle('Letter Values'),
      NimitCard(
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final l in name.letterBreakdown)
              Container(
                width: 32,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: NimitColors.cream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: NimitColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      l.letter,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: NimitColors.ink,
                      ),
                    ),
                    Text(
                      '${l.value}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: NimitColors.goldDeep,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];

    if (!hasOwner) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.only(top: 14),
          child: Text(
            "Add the owner's name and birth date to see how well this name suits them.",
            style: NimitText.caption,
            textAlign: TextAlign.center,
          ),
        ),
      );
      return widgets;
    }

    final lifePath = NumerologyCalculator.calculateLifePath(
      _ownerBirth!,
    ).number;
    final destiny = NumerologyCalculator.calculateDestiny(
      _owner.text.trim(),
    ).number;
    final soul = NumerologyCalculator.calculateSoulUrge(
      _owner.text.trim(),
    ).number;
    final suggestions = NumerologyCalculator.suggestBusinessNumbers(
      lifePath: lifePath,
      destiny: destiny,
      soulUrge: soul,
    );
    final fit = suggestions.firstWhere((s) => s.number == base);
    final best = suggestions.where((s) => s.isRecommended).take(3).toList();
    final fitColor = switch (fit.fit) {
      BusinessFit.excellent => NimitColors.jade,
      BusinessFit.favorable => NimitColors.teal,
      BusinessFit.neutral => NimitColors.amber,
      BusinessFit.strained => NimitColors.fire,
    };

    widgets.addAll([
      const SectionTitle('Fit With the Owner'),
      NimitCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${fit.affinityScore}%',
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontSize: 34,
                    color: fitColor,
                  ),
                ),
                const SizedBox(width: 12),
                TagChip(fit.fit.label, color: fitColor),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: fit.affinityScore / 100,
                minHeight: 8,
                color: fitColor,
                backgroundColor: NimitColors.creamDeep,
              ),
            ),
            const SizedBox(height: 12),
            for (final f in fit.factors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Owner's ${f.label} ${f.personalNumber}",
                        style: NimitText.body,
                      ),
                    ),
                    Text(
                      '${f.harmony}% harmony',
                      style: NimitText.caption.copyWith(
                        color: NimitColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SectionTitle("Best Numbers for This Owner"),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            for (final (i, s) in best.indexed) ...[
              if (i > 0) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TintCircle(
                      text: '${s.number}',
                      color: s.number == base
                          ? NimitColors.jade
                          : NimitColors.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.fit.label} · ${s.affinityScore}%'
                            '${s.number == base ? ' · this name' : ''}',
                            style: NimitText.section.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(s.ventureStyle, style: NimitText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Use a recommended number in the ${NumerologyInterpretations.businessNumberApplications.map((a) => a.toLowerCase()).join(', ')}.',
        style: NimitText.caption,
        textAlign: TextAlign.center,
      ),
    ]);
    return widgets;
  }
}

/// One suggested launch day: its number, date and how well it suits the owner.
class _LaunchDateRow extends StatelessWidget {
  final DateTime date;
  final int number;
  final BusinessNumberSuggestion fit;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _LaunchDateRow({
    required this.date,
    required this.number,
    required this.fit,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            TintCircle(text: '$number', color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMMM d, yyyy').format(date),
                    style: NimitText.section.copyWith(fontSize: 14.5),
                  ),
                  const SizedBox(height: 2),
                  Text(fit.fit.label, style: NimitText.caption),
                ],
              ),
            ),
            Text(
              '${fit.affinityScore}%',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              selected ? Icons.check_circle : Icons.chevron_right,
              color: selected ? color : NimitColors.inkMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
