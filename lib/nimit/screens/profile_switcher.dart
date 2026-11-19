import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../../models/numerology_models.dart';
import '../../services/numerology_calculator.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile_form.dart';

const _avatarColors = [
  NimitColors.teal,
  NimitColors.violet,
  NimitColors.amber,
  NimitColors.rose,
  NimitColors.jade,
  NimitColors.water,
];

/// A stable colour per profile so people are easy to tell apart.
Color profileColor(NumerologyProfile p) =>
    _avatarColors[p.id.hashCode.abs() % _avatarColors.length];

String profileInitial(NumerologyProfile p) {
  final n = p.fullName.trim();
  return n.isEmpty ? '?' : n[0].toUpperCase();
}

/// Switches, adds, edits and removes profiles. Shown as a bottom sheet, or
/// [inline] inside another screen (such as More), where it stays put after a
/// switch instead of closing.
class ProfileSwitcher extends StatelessWidget {
  final bool inline;
  const ProfileSwitcher({super.key, this.inline = false});

  static Future<void> show(BuildContext context) {
    final state = AppScope.read(context);
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AppScope(state: state, child: const ProfileSwitcher()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final activeId = state.active?.id;
    // Active profile first, then the rest by name.
    final profiles = [...state.profiles]
      ..sort((a, b) {
        if (a.id == activeId) return -1;
        if (b.id == activeId) return 1;
        return a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
      });

    Widget row(NumerologyProfile p) => _ProfileRow(
      profile: p,
      active: p.id == activeId,
      canDelete: profiles.length > 1,
      inline: inline,
    );

    final addButton = GoldButton(
      label: 'Add profile',
      icon: Icons.person_add_alt_1,
      onPressed: () async {
        final navigator = Navigator.of(context);
        final messenger = ScaffoldMessenger.maybeOf(context);
        NumerologyProfile? added;
        await ProfileForm.showSheet(
          context,
          title: 'New Profile',
          submitLabel: 'Add and switch',
          onSubmit: (p) async {
            await state.saveProfile(p);
            added = p;
          },
        );
        if (added != null) {
          if (!inline) navigator.pop();
          _announce(messenger, added!);
        }
      },
    );

    if (inline) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in profiles) ...[row(p), const SizedBox(height: 8)],
          const SizedBox(height: 6),
          addButton,
        ],
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Profiles',
              style: NimitText.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a person to see their readings',
              style: NimitText.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: profiles.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => row(profiles[i]),
              ),
            ),
            const SizedBox(height: 14),
            addButton,
          ],
        ),
      ),
    );
  }
}

void _announce(ScaffoldMessengerState? messenger, NumerologyProfile p) {
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Now viewing ${p.fullName}'),
        duration: const Duration(seconds: 2),
      ),
    );
}

enum _Action { edit, delete }

class _ProfileRow extends StatelessWidget {
  final NumerologyProfile profile;
  final bool active;
  final bool canDelete;
  final bool inline;

  const _ProfileRow({
    required this.profile,
    required this.active,
    required this.canDelete,
    required this.inline,
  });

  Future<void> _switch(BuildContext context) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (!active) await state.switchProfile(profile);
    if (!inline) navigator.pop();
    if (!active) _announce(messenger, profile);
  }

  void _edit(BuildContext context) {
    final state = AppScope.read(context);
    ProfileForm.showSheet(
      context,
      title: 'Edit Profile',
      initial: profile,
      submitLabel: 'Save changes',
      onSubmit: (p) => state.saveProfile(p, makeActive: active),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final state = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${profile.fullName}?'),
        content: const Text(
          'This removes the profile from this device. Saved readings and journal entries are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: NimitColors.fire),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await state.deleteProfile(profile.id);
  }

  @override
  Widget build(BuildContext context) {
    final color = profileColor(profile);
    final lifePath = NumerologyCalculator.calculateLifePath(
      profile.birthDate,
    ).number;
    final born = DateFormat('MMM d, yyyy').format(profile.birthDate);
    final time = profile.birthTimeLabel;

    return Material(
      color: active ? NimitColors.goldWash : NimitColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: active ? NimitColors.goldSoft : NimitColors.border,
          width: active ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _switch(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Text(
                  profileInitial(profile),
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: NimitColors.ink,
                            ),
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 6),
                          const TagChip('Viewing', color: NimitColors.gold),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$born${time == null ? '' : ', $time'} · Life Path $lifePath',
                      style: NimitText.caption,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_Action>(
                tooltip: tr('Profile options'),
                icon: const Icon(Icons.more_vert, color: NimitColors.inkMuted),
                onSelected: (a) => switch (a) {
                  _Action.edit => _edit(context),
                  _Action.delete => _delete(context),
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _Action.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _Action.delete,
                    enabled: canDelete,
                    child: const ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
