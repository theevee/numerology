import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import '../app_state.dart';
import '../services/nimit_store.dart';
import '../theme.dart';

/// Logs a reading to history when shown and lets the user bookmark it.
class SaveReadingButton extends StatefulWidget {
  final ReadingKind kind;
  final String title;
  final String summary;
  final String? payload;

  const SaveReadingButton({
    super.key,
    required this.kind,
    required this.title,
    required this.summary,
    this.payload,
  });

  @override
  State<SaveReadingButton> createState() => _SaveReadingButtonState();
}

class _SaveReadingButtonState extends State<SaveReadingButton> {
  int? _id;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _log();
  }

  @override
  void didUpdateWidget(covariant SaveReadingButton old) {
    super.didUpdateWidget(old);
    if (old.title != widget.title ||
        old.summary != widget.summary ||
        old.kind != widget.kind) {
      _log();
    }
  }

  Future<void> _log() async {
    try {
      final id = await NimitStore.logReading(
        kind: widget.kind,
        title: widget.title,
        summary: widget.summary,
        payload: widget.payload,
      );
      final saved = await NimitStore.isSaved(id);
      if (!mounted) return;
      setState(() {
        _id = id;
        _saved = saved;
      });
      AppScope.read(context).touchData();
    } catch (e) {
      debugPrint('Could not log reading: $e');
    }
  }

  Future<void> _toggle() async {
    final id = _id;
    if (id == null) return;
    await NimitStore.setSaved(id, !_saved);
    if (!mounted) return;
    setState(() => _saved = !_saved);
    AppScope.read(context).touchData();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _saved ? 'Saved to your readings' : 'Removed from saved',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tr(_saved ? 'Unsave reading' : 'Save reading'),
      onPressed: _id == null ? null : _toggle,
      icon: Icon(
        _saved ? Icons.bookmark : Icons.bookmark_border,
        color: _saved ? NimitColors.gold : NimitColors.inkSoft,
      ),
    );
  }
}
