import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/versioned_future.dart';

/// The journal: reflections the user wrote, newest first.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: NimitColors.gold,
        foregroundColor: Colors.white,
        tooltip: tr('New journal entry'),
        onPressed: () => JournalEditor.open(context),
        child: const Icon(Icons.edit_outlined),
      ),
      body: const DetailScaffold(title: 'Journal', body: _JournalList()),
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
