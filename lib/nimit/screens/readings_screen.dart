import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/ad_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/versioned_future.dart';
import 'astrology_screen.dart';
import 'bazi_screen.dart';
import 'compatibility_screen.dart';
import 'daily_guidance_screen.dart';
import 'divination_screen.dart';
import 'numerology_screen.dart';

class ReadingsScreen extends StatefulWidget {
  final int initialTab;
  const ReadingsScreen({super.key, this.initialTab = 0});

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _tab == 2
          ? FloatingActionButton(
              backgroundColor: NimitColors.gold,
              foregroundColor: Colors.white,
              tooltip: tr('New journal entry'),
              onPressed: () => JournalEditor.open(context),
              child: const Icon(Icons.edit_outlined),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(
              height: 52,
              child: Center(child: Text('My Readings', style: NimitText.title)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SegmentTabs(
                labels: const ['Saved', 'History', 'Journal'],
                selected: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: SwipeTabs(
                selected: _tab,
                count: 3,
                onChanged: (i) => setState(() => _tab = i),
                child: _tab == 2
                    ? const _JournalList()
                    : _ReadingList(savedOnly: _tab == 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(ReadingKind k) => switch (k) {
  ReadingKind.numerology => Icons.tag,
  ReadingKind.astrology => Icons.public,
  ReadingKind.bazi => Icons.grid_view_rounded,
  ReadingKind.divination => Icons.blur_circular,
  ReadingKind.compatibility => Icons.favorite_border,
  ReadingKind.guidance => Icons.explore_outlined,
};

Color _colorFor(ReadingKind k) => switch (k) {
  ReadingKind.numerology => NimitColors.teal,
  ReadingKind.astrology => NimitColors.violet,
  ReadingKind.bazi => NimitColors.amber,
  ReadingKind.divination => NimitColors.peach,
  ReadingKind.compatibility => NimitColors.rose,
  ReadingKind.guidance => NimitColors.jade,
};

class _ReadingList extends StatelessWidget {
  final bool savedOnly;
  const _ReadingList({required this.savedOnly});

  void _open(BuildContext context, Reading r) {
    if (r.kind == ReadingKind.divination) {
      final cast = decodeCast(r);
      if (cast != null) {
        showInsightSheet(context, cast);
        return;
      }
    }
    final screen = switch (r.kind) {
      ReadingKind.numerology => const NumerologyScreen(),
      ReadingKind.astrology => const AstrologyScreen(),
      ReadingKind.bazi => const BaziScreen(),
      ReadingKind.divination => const DivinationScreen(),
      ReadingKind.compatibility => const CompatibilityScreen(),
      ReadingKind.guidance => const DailyGuidanceScreen(),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    AdService.instance.maybeShowInterstitial();
  }

  Future<void> _options(BuildContext context, Reading r) async {
    final state = AppScope.read(context);
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                r.saved ? Icons.bookmark_remove : Icons.bookmark_add,
                color: NimitColors.gold,
              ),
              title: Text(r.saved ? 'Remove from saved' : 'Save reading'),
              onTap: () async {
                await NimitStore.setSaved(r.id, !r.saved);
                state.touchData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: NimitColors.fire,
              ),
              title: const Text('Delete'),
              onTap: () async {
                await NimitStore.deleteReading(r.id);
                state.touchData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final version = AppScope.of(context).dataVersion;
    return VersionedFutureBuilder<List<Reading>>(
      version: '$savedOnly-$version',
      load: () => NimitStore.readings(savedOnly: savedOnly),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: NimitColors.gold),
          );
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return EmptyState(
            icon: savedOnly ? Icons.bookmark_border : Icons.history,
            title: savedOnly ? 'Nothing saved yet' : 'No history yet',
            message: savedOnly
                ? 'Tap the bookmark on any reading to keep it here.'
                : 'Readings you open will appear here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = items[i];
            return NimitCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              onTap: () => _open(context, r),
              child: GestureDetector(
                onLongPress: () => _options(context, r),
                child: Row(
                  children: [
                    TintCircle(
                      icon: _iconFor(r.kind),
                      color: _colorFor(r.kind),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.kind.label,
                            style: NimitText.caption.copyWith(
                              color: _colorFor(r.kind),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            r.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: NimitColors.ink,
                            ),
                          ),
                          Text(
                            DateFormat('MMM d, yyyy').format(r.createdAt),
                            style: NimitText.caption,
                          ),
                        ],
                      ),
                    ),
                    if (r.saved)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.bookmark,
                          size: 18,
                          color: NimitColors.gold,
                        ),
                      ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: NimitColors.goldDeep,
                        side: const BorderSide(color: NimitColors.goldSoft),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _open(context, r),
                      child: const Text('View'),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.more_vert,
                        size: 18,
                        color: NimitColors.inkMuted,
                      ),
                      onPressed: () => _options(context, r),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

const _moods = ['😊', '😌', '🤔', '😔', '✨'];

class _JournalList extends StatelessWidget {
  const _JournalList();

  @override
  Widget build(BuildContext context) {
    final version = AppScope.of(context).dataVersion;
    return VersionedFutureBuilder<List<JournalEntry>>(
      version: 'journal-$version',
      load: () => NimitStore.journal(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: NimitColors.gold),
          );
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return EmptyState(
            icon: Icons.edit_note,
            title: 'Your journal is empty',
            message:
                'Write down your reflections, dreams and the signs you notice.',
            action: GoldButton(
              label: 'Write first entry',
              expand: false,
              onPressed: () => JournalEditor.open(context),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = items[i];
            return NimitCard(
              onTap: () => JournalEditor.open(context, entry: e),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Text(
                        DateFormat('d').format(e.createdAt),
                        style: const TextStyle(
                          fontFamily: kSerif,
                          fontFamilyFallback: kSerifFallback,
                          fontSize: 24,
                          color: NimitColors.goldDeep,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(e.createdAt).toUpperCase(),
                        style: NimitText.caption.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (e.refTitle != null) ...[
                          _RefLabel(e.refTitle!),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          e.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: NimitText.body.copyWith(
                            color: NimitColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('EEEE · h:mm a').format(e.createdAt),
                          style: NimitText.caption,
                        ),
                      ],
                    ),
                  ),
                  if (e.mood != null)
                    Text(e.mood!, style: const TextStyle(fontSize: 20)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class JournalEditor extends StatefulWidget {
  final JournalEntry? entry;
  final String? prompt;

  /// The reading a new entry reflects on, saved with it.
  final String? refTitle;
  const JournalEditor({super.key, this.entry, this.prompt, this.refTitle});

  /// Opens the editor. Resolves to true when an entry was saved.
  static Future<bool> open(
    BuildContext context, {
    JournalEntry? entry,
    String? prompt,
    String? refTitle,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) =>
            JournalEditor(entry: entry, prompt: prompt, refTitle: refTitle),
      ),
    );
    return saved ?? false;
  }

  @override
  State<JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<JournalEditor> {
  late final _body = TextEditingController(text: widget.entry?.body ?? '');
  late String? _mood = widget.entry?.mood;
  late final String? _refTitle = widget.entry?.refTitle ?? widget.refTitle;
  late final String? _prompt = widget.entry?.prompt ?? widget.prompt;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _body.text.trim();
    if (text.isEmpty) return;
    await NimitStore.saveJournal(
      id: widget.entry?.id,
      body: text,
      mood: _mood,
      refTitle: _refTitle,
      prompt: _prompt,
    );
    if (!mounted) return;
    AppScope.read(context).touchData();
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final id = widget.entry?.id;
    if (id == null) return;
    await NimitStore.deleteJournal(id);
    if (!mounted) return;
    AppScope.read(context).touchData();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.entry == null ? 'New Entry' : 'Edit Entry'),
        actions: [
          if (widget.entry != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          TextButton(
            onPressed: _body.text.trim().isEmpty ? null : _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: NimitColors.goldDeep,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                DateFormat(
                  'EEEE, MMMM d',
                ).format(widget.entry?.createdAt ?? DateTime.now()),
                style: NimitText.caption,
              ),
              if (_prompt != null || _refTitle != null) ...[
                const SizedBox(height: 10),
                NimitCard(
                  color: NimitColors.goldWash,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_refTitle != null) _RefLabel(_refTitle),
                      if (_refTitle != null && _prompt != null)
                        const SizedBox(height: 6),
                      if (_prompt != null) Text(_prompt, style: NimitText.body),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Mood  ', style: NimitText.caption),
                  for (final m in _moods)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _mood = _mood == m ? null : m),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _mood == m ? NimitColors.goldWash : null,
                          border: Border.all(
                            color: _mood == m
                                ? NimitColors.gold
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(m, style: const TextStyle(fontSize: 20)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TextField(
                  controller: _body,
                  autofocus: widget.entry == null,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: NimitColors.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: tr('What did you notice today?'),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small gold label naming the reading a journal entry reflects on.
class _RefLabel extends StatelessWidget {
  final String text;
  const _RefLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.auto_awesome, size: 13, color: NimitColors.goldDeep),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: NimitColors.goldDeep,
            ),
          ),
        ),
      ],
    );
  }
}
