import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/iching_reading.dart';
import '../services/iching_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import '../widgets/versioned_future.dart';

class DivinationScreen extends StatefulWidget {
  const DivinationScreen({super.key});

  @override
  State<DivinationScreen> createState() => _DivinationScreenState();
}

class _DivinationScreenState extends State<DivinationScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    // Today's reading is stable for the day and the person.
    final seed = Object.hash(now.year, now.month, now.day, state.active!.id);
    final today = IChingService.cast(random: math.Random(seed));

    return DetailScaffold(
      title: 'I Ching',
      tabs: const ["Today's Reading", 'Ask a Question', 'Past'],
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      body: switch (_tab) {
        0 => _CastView(cast: today),
        1 => const _AskTab(),
        _ => const _PastTab(),
      },
    );
  }
}

/// Draws a hexagram, bottom line first. Changing lines get a small dot.
class HexagramGlyph extends StatelessWidget {
  final List<bool> yang;
  final List<int> changing;
  final double width;
  final Color color;

  const HexagramGlyph({
    super.key,
    required this.yang,
    this.changing = const [],
    this.width = 72,
    this.color = NimitColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    final h = width * 0.11;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 5; i >= 0; i--)
          Padding(
            padding: EdgeInsets.symmetric(vertical: h * 0.35),
            child: SizedBox(
              width: width + 16,
              child: Row(
                children: [
                  SizedBox(
                    width: width,
                    height: h,
                    child: yang[i]
                        ? Container(color: color)
                        : Row(
                            children: [
                              Expanded(child: Container(color: color)),
                              SizedBox(width: width * 0.2),
                              Expanded(child: Container(color: color)),
                            ],
                          ),
                  ),
                  const SizedBox(width: 8),
                  if (changing.contains(i + 1))
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: NimitColors.fire,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CastView extends StatelessWidget {
  final IChingCast cast;
  const _CastView({required this.cast});

  @override
  Widget build(BuildContext context) {
    final hex = cast.primary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        if (cast.question != null && cast.question!.isNotEmpty) ...[
          Text(
            '“${cast.question}”',
            textAlign: TextAlign.center,
            style: NimitText.body.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
        ],
        Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: HexagramGlyph(
              yang: cast.primaryYang,
              changing: cast.changingLines,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${cast.upper.image} over ${cast.lower.image}',
          textAlign: TextAlign.center,
          style: NimitText.caption,
        ),
        const SizedBox(height: 4),
        Text(
          hex.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: kSerif,
            fontFamilyFallback: kSerifFallback,
            fontSize: 24,
            color: NimitColors.ink,
          ),
        ),
        Text(
          '(${hex.number}. ${hex.pinyin})',
          textAlign: TextAlign.center,
          style: NimitText.section.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Text(
          hex.keywords,
          textAlign: TextAlign.center,
          style: NimitText.caption,
        ),
        const SizedBox(height: 18),
        NimitCard(
          color: NimitColors.card.withValues(alpha: 0.92),
          child: Text(
            hex.message,
            textAlign: TextAlign.center,
            style: NimitText.body,
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: GoldButton(
            label: 'Get Deeper Insight',
            expand: false,
            onPressed: () => showInsightSheet(context, cast),
          ),
        ),
      ],
    );
  }
}

void showInsightSheet(BuildContext context, IChingCast cast) {
  final hex = cast.primary;
  final rel = cast.relating;
  final reading = IChingReading(cast);
  final main = reading.mainLine;
  final nuclear = reading.nuclear;
  final question = cast.question?.trim() ?? '';
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: HexagramGlyph(
                yang: cast.primaryYang,
                changing: cast.changingLines,
                width: 48,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${hex.number}. ${hex.name}',
            style: NimitText.title,
            textAlign: TextAlign.center,
          ),
          Text(
            hex.keywords,
            style: NimitText.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            'Cast on ${DateFormat.yMMMd().format(cast.castAt)}',
            style: NimitText.caption,
            textAlign: TextAlign.center,
          ),

          // ---- The answer ------------------------------------------------
          const SectionTitle('The Answer'),
          NimitCard(
            color: NimitColors.goldWash,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question.isNotEmpty) ...[
                  Text(
                    'You asked: “$question”',
                    style: NimitText.body.copyWith(fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 10),
                ],
                if (reading.outcomeLeads && rel != null)
                  Text(rel.message, style: NimitText.body)
                else
                  Text(hex.message, style: NimitText.body),
                if (reading.changing.length == 3 && rel != null) ...[
                  const SizedBox(height: 8),
                  Text(rel.message, style: NimitText.body),
                ],
                if (main != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Line ${main.position} · ${main.place.title}',
                    style: NimitText.section,
                  ),
                  const SizedBox(height: 2),
                  Text(main.change, style: NimitText.body),
                ],
                const SizedBox(height: 10),
                Text(reading.focus, style: NimitText.caption),
              ],
            ),
          ),

          // ---- Changing lines --------------------------------------------
          const SectionTitle('Changing Lines'),
          if (!cast.hasChanges)
            const NimitCard(
              child: Text(
                'No lines are changing. The situation is stable, and the reading speaks directly to the present.',
                style: NimitText.body,
              ),
            )
          else
            for (final l in reading.changing.reversed) ...[
              _ChangingLineCard(
                line: l,
                partnerNote: reading.partnerNote(l),
                isMain: l.position == main?.position,
              ),
              const SizedBox(height: 10),
            ],

          // ---- Where it is heading ---------------------------------------
          if (rel != null) ...[
            const SectionTitle('Where It Is Heading'),
            NimitCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HexagramGlyph(yang: cast.relatingYang, width: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rel.number}. ${rel.name}',
                          style: NimitText.section,
                        ),
                        const SizedBox(height: 2),
                        Text(rel.keywords, style: NimitText.caption),
                        const SizedBox(height: 6),
                        Text(rel.message, style: NimitText.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ---- Additional details ----------------------------------------
          const SectionTitle('Your Six Lines'),
          NimitCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              children: [
                for (final l in reading.lines.reversed) _LineRow(line: l),
              ],
            ),
          ),
          const SectionTitle(
            'The Two Trigrams',
            padding: EdgeInsets.fromLTRB(0, 22, 0, 8),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TrigramCard('Upper · outer world', cast.upper),
                const SizedBox(width: 10),
                _TrigramCard('Lower · inner world', cast.lower),
              ],
            ),
          ),
          const SectionTitle('Hidden Influence'),
          NimitCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HexagramGlyph(
                  yang: () {
                    final y = cast.primaryYang;
                    return [y[1], y[2], y[3], y[2], y[3], y[4]];
                  }(),
                  width: 40,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${nuclear.number}. ${nuclear.name}',
                        style: NimitText.section,
                      ),
                      const SizedBox(height: 2),
                      Text(nuclear.keywords, style: NimitText.caption),
                      const SizedBox(height: 6),
                      const Text(
                        'The inner lines of your hexagram form a second one. It shows the quieter force at work beneath the surface.',
                        style: NimitText.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ChangingLineCard extends StatelessWidget {
  final LineReading line;
  final String partnerNote;
  final bool isMain;

  const _ChangingLineCard({
    required this.line,
    required this.partnerNote,
    required this.isMain,
  });

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: NimitColors.fire,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Line ${line.position} · ${line.place.title}',
                  style: NimitText.section,
                ),
              ),
              if (isMain)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: NimitColors.goldWash,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Main line',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.goldDeep,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(line.kind, style: NimitText.caption),
          const SizedBox(height: 8),
          Text(line.change, style: NimitText.body),
          const SizedBox(height: 6),
          Text(line.place.meaning, style: NimitText.body),
          const SizedBox(height: 6),
          Text(line.placeNote, style: NimitText.caption),
          const SizedBox(height: 2),
          Text(partnerNote, style: NimitText.caption),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  final LineReading line;
  const _LineRow({required this.line});

  @override
  Widget build(BuildContext context) {
    final color = line.isChanging ? NimitColors.fire : NimitColors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            height: 5,
            child: line.isYang
                ? Container(color: color)
                : Row(
                    children: [
                      Expanded(child: Container(color: color)),
                      const SizedBox(width: 6),
                      Expanded(child: Container(color: color)),
                    ],
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Line ${line.position} · ${line.place.title}',
                  style: NimitText.body.copyWith(
                    fontWeight: line.isChanging
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                Text(line.kind, style: NimitText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrigramCard extends StatelessWidget {
  final String label;
  final Trigram trigram;
  const _TrigramCard(this.label, this.trigram);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NimitCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              trigram.symbol,
              style: const TextStyle(fontSize: 32, color: NimitColors.ink),
            ),
            Text(trigram.image, style: NimitText.section),
            Text(trigram.name, style: NimitText.caption),
            const SizedBox(height: 4),
            Text(
              IChingReading.natureOf(trigram),
              style: NimitText.caption.copyWith(color: NimitColors.goldDeep),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: NimitText.caption.copyWith(fontSize: 10.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AskTab extends StatefulWidget {
  const _AskTab();

  @override
  State<_AskTab> createState() => _AskTabState();
}

class _AskTabState extends State<_AskTab> {
  final _question = TextEditingController();
  IChingCast? _cast;
  bool _casting = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _castCoins() async {
    FocusScope.of(context).unfocus();
    setState(() => _casting = true);
    await Future.delayed(const Duration(milliseconds: 900));
    final cast = IChingService.cast(question: _question.text.trim());
    await NimitStore.logReading(
      kind: ReadingKind.divination,
      title: '${cast.primary.number}. ${cast.primary.name}',
      summary: cast.question?.isNotEmpty == true
          ? cast.question!
          : cast.primary.keywords,
      payload: '${cast.encode()}|${cast.question ?? ''}',
      dedupeToday: false,
    );
    if (!mounted) return;
    AppScope.read(context).touchData();
    setState(() {
      _cast = cast;
      _casting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cast != null) {
      return Column(
        children: [
          Expanded(child: _CastView(cast: _cast!)),
          TextButton.icon(
            onPressed: () => setState(() {
              _cast = null;
              _question.clear();
            }),
            icon: const Icon(Icons.refresh, color: NimitColors.goldDeep),
            label: const Text(
              'Ask another question',
              style: TextStyle(color: NimitColors.goldDeep),
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const Center(child: NimitMark(size: 72)),
        const SizedBox(height: 16),
        const Text(
          'Hold your question in mind',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kSerif,
            fontFamilyFallback: kSerifFallback,
            fontSize: 22,
            color: NimitColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Open questions work best: “What should I understand about…?” rather than yes or no.',
          textAlign: TextAlign.center,
          style: NimitText.body,
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _question,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: tr('What guidance do I need about…'),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 22),
        GoldButton(
          label: _casting ? 'Casting the coins…' : 'Cast the Coins',
          icon: Icons.blur_circular,
          onPressed: _casting || _question.text.trim().isEmpty
              ? null
              : _castCoins,
        ),
      ],
    );
  }
}

class _PastTab extends StatelessWidget {
  const _PastTab();

  @override
  Widget build(BuildContext context) {
    final version = AppScope.of(context).dataVersion;
    return VersionedFutureBuilder<List<Reading>>(
      version: version,
      load: () => NimitStore.readings(kind: ReadingKind.divination),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: NimitColors.gold),
          );
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.history,
            title: 'No readings yet',
            message: 'Your I Ching readings will appear here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = items[i];
            final cast = decodeCast(r);
            return NimitCard(
              onTap: cast == null
                  ? null
                  : () => showInsightSheet(context, cast),
              child: Row(
                children: [
                  if (cast != null)
                    HexagramGlyph(yang: cast.primaryYang, width: 28)
                  else
                    const TintCircle(icon: Icons.blur_circular),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title, style: NimitText.section),
                        const SizedBox(height: 2),
                        Text(
                          r.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: NimitText.caption,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('MMM d').format(r.createdAt),
                    style: NimitText.caption,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

IChingCast? decodeCast(Reading r) {
  final payload = r.payload;
  if (payload == null || payload.length < 6) return null;
  final parts = payload.split('|');
  try {
    return IChingCast.decode(
      parts.first,
      r.createdAt,
      question: parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null,
    );
  } catch (_) {
    return null;
  }
}
