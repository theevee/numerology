import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../../models/numerology_models.dart';
import '../services/karmic_content.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Opens the detail page for a karmic lesson (1–9) or debt (13/14/16/19).
void openKarmicDetail(BuildContext context, int number, {String? source}) {
  if (KarmicContent.of(number) == null) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => KarmicDetailScreen(number: number, source: source),
    ),
  );
}

class KarmicDetailScreen extends StatelessWidget {
  final int number;

  /// Where the number came from, e.g. "Born on Day 13" or a person's name.
  final String? source;

  const KarmicDetailScreen({super.key, required this.number, this.source});

  @override
  Widget build(BuildContext context) {
    final d = KarmicContent.of(number)!;
    final color = d.isDebt ? NimitColors.rose : NimitColors.amber;
    final reduced = d.isDebt ? number ~/ 10 + number % 10 : null;

    return DetailScaffold(
      title: d.isDebt ? 'Karmic Debt' : 'Karmic Lesson',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          NimitCard(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.12),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Text(
                    d.isDebt ? '$number/$reduced' : '$number',
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontFamilyFallback: kSerifFallback,
                      fontSize: d.isDebt ? 26 : 38,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  d.isDebt ? 'Karmic Debt $number' : 'Missing Number $number',
                  style: NimitText.caption,
                ),
                const SizedBox(height: 2),
                Text(
                  d.theme,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontSize: 22,
                    color: NimitColors.ink,
                  ),
                ),
                if (source != null) ...[
                  const SizedBox(height: 8),
                  TagChip(source!, color: color),
                ],
                const SizedBox(height: 14),
                Text(
                  d.summary,
                  style: NimitText.body,
                  textAlign: TextAlign.center,
                ),
                if (!d.isDebt) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Letters that carry $number: ${d.letters}',
                    style: NimitText.caption,
                  ),
                ],
              ],
            ),
          ),
          const SectionTitle('What you are here to learn'),
          _ListCard(d.learn, Icons.school_outlined, color),
          const SectionTitle('How it shows up'),
          _ListCard(d.signs, Icons.visibility_outlined, NimitColors.violet),
          const SectionTitle('Daily practices'),
          _ListCard(d.practices, Icons.self_improvement, NimitColors.jade),
          const SectionTitle('Affirmation'),
          NimitCard(
            color: NimitColors.goldWash,
            child: Text(
              '“${d.affirmation}”',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: kSerif,
                fontFamilyFallback: kSerifFallback,
                fontSize: 17,
                height: 1.4,
                fontStyle: FontStyle.italic,
                color: NimitColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final List<String> items;
  final IconData icon;
  final Color color;
  const _ListCard(this.items, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item, style: NimitText.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A row of tappable number circles for karmic lessons or debts.
class KarmicNumberRow extends StatelessWidget {
  final List<int> numbers;
  final Color color;
  final String? Function(int)? sourceFor;
  const KarmicNumberRow({
    super.key,
    required this.numbers,
    this.color = NimitColors.amber,
    this.sourceFor,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final n in numbers)
          Material(
            color: color.withValues(alpha: 0.1),
            shape: StadiumBorder(
              side: BorderSide(color: color.withValues(alpha: 0.5)),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () =>
                  openKarmicDetail(context, n, source: sourceFor?.call(n)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$n',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      KarmicContent.of(n)?.theme.split(' & ').first ?? '',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: NimitColors.ink,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: color),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tappable rows, one per karmic debt, each showing where it was found.
class KarmicDebtList extends StatelessWidget {
  final List<KarmicDebt> debts;
  const KarmicDebtList({super.key, required this.debts});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final d in debts)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => openKarmicDetail(context, d.number, source: d.source),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  TintCircle(
                    text: '${d.number}',
                    color: NimitColors.rose,
                    size: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          KarmicContent.of(d.number)?.theme ?? d.title,
                          style: NimitText.section.copyWith(fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(d.source, style: NimitText.caption),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
