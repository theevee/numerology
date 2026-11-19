import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/iching_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'readings_screen.dart';
import '../widgets/versioned_future.dart';
import '../widgets/save_reading.dart';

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
      actions: _tab == 0
          ? [
              SaveReadingButton(
                kind: ReadingKind.divination,
                title: "Today: ${today.primary.number}. ${today.primary.name}",
                summary: today.primary.keywords,
                payload: today.encode(),
              ),
            ]
          : null,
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
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (ctx, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(
            '${hex.number}. ${hex.name}',
            style: NimitText.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const SectionTitle(
            'The Two Trigrams',
            padding: EdgeInsets.only(bottom: 8),
          ),
          Row(
            children: [
              _TrigramCard('Upper · outer world', cast.upper),
              const SizedBox(width: 10),
              _TrigramCard('Lower · inner world', cast.lower),
            ],
          ),
          const SectionTitle('Changing Lines'),
          NimitCard(
            child: Text(
              cast.hasChanges
                  ? 'Line${cast.changingLines.length > 1 ? 's' : ''} ${cast.changingLines.join(', ')} '
                        '${cast.changingLines.length > 1 ? 'are' : 'is'} changing (counted from the bottom). '
                        'These are the parts of the situation that are in motion. Pay special attention to them.'
                  : 'No lines are changing. The situation is stable, and the reading speaks directly to the present.',
              style: NimitText.body,
            ),
          ),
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
          const SectionTitle('Reflect'),
          _ReflectCard(cast: cast),
        ],
      ),
    ),
  );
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

/// The Reflect prompt for a reading, with a button that writes a journal
/// entry linked to it.
class _ReflectCard extends StatefulWidget {
  final IChingCast cast;
  const _ReflectCard({required this.cast});

  @override
  State<_ReflectCard> createState() => _ReflectCardState();
}

class _ReflectCardState extends State<_ReflectCard> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final hex = widget.cast.primary;
    final rel = widget.cast.relating;
    final prompt =
        'Where in your life do you feel “${hex.keywords.split(',').first.trim().toLowerCase()}” right now? '
        'Write down one small action that honours this reading.';
    final question = widget.cast.question?.trim() ?? '';
    return NimitCard(
      color: NimitColors.goldWash,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(prompt, style: NimitText.body),
          const SizedBox(height: 14),
          if (_saved) ...[
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 18, color: NimitColors.jade),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Reflection saved to your Journal',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.jade,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          GoldButton(
            label: _saved ? 'Write Another' : 'Write a Reflection',
            icon: Icons.edit_note,
            onPressed: () async {
              final saved = await JournalEditor.open(
                context,
                refTitle:
                    'I Ching · ${hex.number}. ${hex.name}'
                    '${rel == null ? '' : ' → ${rel.number}. ${rel.name}'}',
                prompt: question.isEmpty
                    ? prompt
                    : 'You asked: “$question”\n\n$prompt',
              );
              if (saved && mounted) setState(() => _saved = true);
            },
          ),
        ],
      ),
    );
  }
}
