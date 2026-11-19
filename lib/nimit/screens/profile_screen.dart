import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import 'profile_form.dart';
import 'profile_switcher.dart';

const _onDark = Color(0xFFEDE4D6);
const _onDarkMuted = Color(0xFF9AA0A6);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      backgroundColor: NimitColors.night,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/profile_bg.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.3),
            ),
          ),
          // Dark scrim so the light menu text stays readable on the photo.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    NimitColors.nightDeep.withValues(alpha: 0.82),
                    NimitColors.nightDeep.withValues(alpha: 0.6),
                    NimitColors.nightDeep.withValues(alpha: 0.15),
                    NimitColors.nightDeep.withValues(alpha: 0.55),
                  ],
                  stops: const [0, 0.5, 0.75, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _MenuTile(
                  icon: Icons.translate,
                  label: 'Language',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppState.languages[state.language]!,
                        style: const TextStyle(color: _onDarkMuted),
                      ),
                      const Icon(Icons.chevron_right, color: _onDarkMuted),
                    ],
                  ),
                  onTap: () => _chooseLanguage(context),
                ),
                _MenuTile(
                  icon: Icons.person_outline,
                  label: 'My Profile',
                  onTap: () => _editProfile(context),
                ),
                // Daily reminders are hidden until notifications are scheduled.
                _MenuTile(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => _showSettings(context),
                ),
                _MenuTile(
                  icon: Icons.help_outline,
                  label: 'Help & Support',
                  onTap: () => _showHelp(context),
                ),
                _MenuTile(
                  icon: Icons.logout,
                  label: 'Log Out',
                  onTap: () => _confirmLogOut(context),
                ),
                const SizedBox(height: 60),
                const Center(child: NimitLogo(height: 130)),
                const SizedBox(height: 24),
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text(
                    'Profiles',
                    style: TextStyle(
                      color: _onDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const ProfileSwitcher(inline: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _chooseLanguage(BuildContext context) {
    final state = AppScope.read(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Language', style: NimitText.title),
            const SizedBox(height: 8),
            for (final entry in AppState.languages.entries)
              ListTile(
                leading: Icon(
                  entry.key == state.language
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: NimitColors.gold,
                ),
                title: Text(entry.value),
                subtitle: Text(entry.key == 'en' ? 'English' : 'Khmer'),
                onTap: () {
                  state.setLanguage(entry.key);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _editProfile(BuildContext context) {
    final state = AppScope.read(context);
    ProfileForm.showSheet(
      context,
      title: 'My Profile',
      initial: state.active,
      submitLabel: 'Save changes',
      onSubmit: (p) => state.saveProfile(p),
    );
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will return to the welcome screen. Your profiles, readings and journal stay saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await AppScope.read(context).signOut();
    }
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Settings', style: NimitText.title),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.history, color: NimitColors.gold),
              title: const Text('Clear reading history'),
              subtitle: const Text('Saved readings are kept'),
              onTap: () async {
                final all = await NimitStore.readings();
                for (final r in all.where((r) => !r.saved)) {
                  await NimitStore.deleteReading(r.id);
                }
                if (!ctx.mounted) return;
                AppScope.read(ctx).touchData();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reading history cleared')),
                );
              },
            ),
            const ListTile(
              leading: Icon(Icons.lock_outline, color: NimitColors.gold),
              title: Text('Privacy'),
              subtitle: Text('All data is stored only on this device'),
            ),
            const ListTile(
              leading: Icon(Icons.info_outline, color: NimitColors.gold),
              title: Text('Version'),
              subtitle: Text('Nimit 1.1.0'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: const [
            Text('How Nimit works', style: NimitText.title),
            SizedBox(height: 16),
            _HelpItem(
              'Numerology',
              'Pythagorean numerology from your full birth name and birth date: Life Path, Destiny, Soul Urge, Personality and your personal cycles.',
            ),
            _HelpItem(
              'Astrology',
              'Planet positions are calculated for your birth time in your birth time zone. Without a birth time, noon is used, so your Moon sign may be off near a sign boundary. The rising sign is not shown.',
            ),
            _HelpItem(
              'BaZi',
              'Year, Month and Day pillars come from the Chinese solar calendar. The Hour pillar comes from your birth time, or is left open without one.',
            ),
            _HelpItem(
              'I Ching',
              'I Ching readings use the traditional three-coin method. Changing lines point to a second hexagram that shows where things are heading.',
            ),
            _HelpItem(
              'Compatibility',
              'Compares Life Path numbers using the classic numerology harmony groups.',
            ),
            _HelpItem(
              'Daily Guidance',
              'Based on your Personal Day number, which changes every day.',
            ),
            _HelpItem(
              'Khmer Calendar',
              'Lunar dates follow the traditional Chhankitek rules. Sacred days are 8 and 15 Kert, 8 Roch and the last day of each lunar month.',
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String title;
  final String body;
  const _HelpItem(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: NimitText.section),
          const SizedBox(height: 4),
          Text(body, style: NimitText.body),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _MenuTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(icon, color: _onDark, size: 22),
      title: Text(label, style: const TextStyle(color: _onDark, fontSize: 15)),
      trailing: trailing,
    );
  }
}
