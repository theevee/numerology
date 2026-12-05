import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../../models/numerology_models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Name + birth date form shared by onboarding, profile editing and adding a
/// compatibility partner.
class ProfileForm extends StatefulWidget {
  final NumerologyProfile? initial;
  final String? reuseId;

  /// Prefills a new profile (used when [initial] is null).
  final String? initialName;
  final DateTime? initialBirth;
  final String submitLabel;
  final Future<void> Function(NumerologyProfile) onSubmit;

  const ProfileForm({
    super.key,
    this.initial,
    this.reuseId,
    this.initialName,
    this.initialBirth,
    required this.submitLabel,
    required this.onSubmit,
  });

  static Future<void> showSheet(
    BuildContext context, {
    required String title,
    NumerologyProfile? initial,
    String? initialName,
    DateTime? initialBirth,
    required String submitLabel,
    required Future<void> Function(NumerologyProfile) onSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 28,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: NimitText.title, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ProfileForm(
              initial: initial,
              initialName: initialName,
              initialBirth: initialBirth,
              submitLabel: submitLabel,
              onSubmit: (p) async {
                await onSubmit(p);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.fullName ?? widget.initialName ?? '',
  );
  late DateTime? _birth = widget.initial?.birthDate ?? widget.initialBirth;
  late int? _minutes = widget.initial?.birthMinutes;
  late bool? _male = widget.initial?.isMale;

  /// New profiles start in the phone's time zone; existing ones without a
  /// stored zone use the default (UTC+7).
  late int _offset = _nearestZone(
    widget.initial?.utcOffset ?? DateTime.now().timeZoneOffset.inMinutes,
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().length >= 2 &&
      RegExp(r'[A-Za-z]').hasMatch(_name.text) &&
      _birth != null &&
      _male != null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: tr('Date of birth'),
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _pickTime() async {
    final m = _minutes ?? 12 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      helpText: tr('Time of birth'),
    );
    if (picked != null) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _submit() async {
    if (!_valid || _busy) return;
    setState(() => _busy = true);
    final profile = NumerologyProfile(
      id:
          widget.initial?.id ??
          widget.reuseId ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: _name.text.trim(),
      birthDate: DateTime(_birth!.year, _birth!.month, _birth!.day),
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
      birthMinutes: _minutes,
      isMale: _male,
      utcOffsetMinutes: _offset,
    );
    try {
      await widget.onSubmit(profile);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          inputFormatters: latinNameInput,
          decoration: InputDecoration(
            labelText: tr('Full birth name (Latin)'),
            prefixIcon: Icon(Icons.person_outline),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: tr('Date of birth'),
              prefixIcon: Icon(Icons.cake_outlined),
            ),
            child: Text(
              _birth == null
                  ? 'Select date'
                  : DateFormat('MMMM d, yyyy').format(_birth!),
              style: TextStyle(
                color: _birth == null ? NimitColors.inkMuted : NimitColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        InputDecorator(
          decoration: InputDecoration(
            labelText: tr('Gender'),
            prefixIcon: Icon(Icons.wc),
            contentPadding: EdgeInsets.fromLTRB(12, 10, 12, 10),
          ),
          child: Row(
            children: [
              for (final (label, value) in const [
                ('Male', true),
                ('Female', false),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _male == value,
                    onSelected: (_) => setState(() => _male = value),
                    selectedColor: NimitColors.goldWash,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: _pickTime,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: tr('Time of birth (optional)'),
              prefixIcon: const Icon(Icons.schedule),
              suffixIcon: _minutes == null
                  ? null
                  : IconButton(
                      tooltip: tr('Clear time'),
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => setState(() => _minutes = null),
                    ),
            ),
            child: Text(
              _minutes == null
                  ? 'Unknown'
                  : MaterialLocalizations.of(context).formatTimeOfDay(
                      TimeOfDay(hour: _minutes! ~/ 60, minute: _minutes! % 60),
                    ),
              style: TextStyle(
                color: _minutes == null
                    ? NimitColors.inkMuted
                    : NimitColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          initialValue: _offset,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: tr('Birth time zone'),
            prefixIcon: Icon(Icons.public),
          ),
          items: [
            for (final (minutes, places) in _zones)
              DropdownMenuItem(
                value: minutes,
                child: Text(
                  '${NumerologyProfile.formatUtcOffset(minutes)} · $places',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => setState(() => _offset = v ?? _offset),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Text(
            'Where you were born. Birth time adds your BaZi Hour pillar, and with the time zone gives a more exact Astrology chart. Leave the time as Unknown if you are not sure.',
            style: NimitText.caption,
          ),
        ),
        const SizedBox(height: 24),
        GoldButton(
          label: _busy ? 'Saving…' : widget.submitLabel,
          onPressed: _valid && !_busy ? _submit : null,
        ),
      ],
    );
  }
}

/// Time zones offered for the birth place: offset in minutes and examples.
const _zones = <(int, String)>[
  (-600, 'Hawaii'),
  (-540, 'Alaska'),
  (-480, 'Los Angeles, Vancouver'),
  (-420, 'Denver, Phoenix'),
  (-360, 'Chicago, Mexico City'),
  (-300, 'New York, Toronto'),
  (-240, 'Santiago, Caracas'),
  (-180, 'São Paulo, Buenos Aires'),
  (0, 'London, Lisbon, Accra'),
  (60, 'Paris, Berlin, Lagos'),
  (120, 'Cairo, Athens, Johannesburg'),
  (180, 'Moscow, Istanbul, Riyadh'),
  (240, 'Dubai'),
  (270, 'Kabul'),
  (300, 'Karachi, Tashkent'),
  (330, 'India, Sri Lanka'),
  (345, 'Nepal'),
  (360, 'Dhaka'),
  (390, 'Myanmar'),
  (420, 'Cambodia, Thailand, Vietnam, Laos'),
  (480, 'China, Singapore, Philippines, Perth'),
  (540, 'Japan, Korea'),
  (570, 'Adelaide'),
  (600, 'Sydney, Melbourne, Guam'),
  (720, 'New Zealand, Fiji'),
];

int _nearestZone(int minutes) {
  var best = _zones.first.$1;
  for (final (m, _) in _zones) {
    if ((m - minutes).abs() < (best - minutes).abs()) best = m;
  }
  return best;
}
