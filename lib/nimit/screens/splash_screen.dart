import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../../models/numerology_models.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'profile_form.dart';

/// True for the untouched demo profile that ships with a fresh install.
bool _isDemo(NumerologyProfile p) =>
    p.id == 'default_1' && p.fullName == 'Alexander Hamilton';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final hasProfile = state.profiles.any((p) => !_isDemo(p));

    return Scaffold(
      backgroundColor: NimitColors.nightDeep,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_bg.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.2),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // Darker sky behind the logo and darker water behind the
                  // buttons, with the temple left clear in between.
                  colors: [
                    NimitColors.nightDeep.withValues(alpha: 0.6),
                    NimitColors.nightDeep.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.transparent,
                    NimitColors.nightDeep.withValues(alpha: 0.8),
                  ],
                  stops: const [0, 0.38, 0.52, 0.66, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  // Keep the logo in the open sky above the temple.
                  const SizedBox(height: 40),
                  const NimitLogo(height: 210),
                  const Spacer(),
                  const Text(
                    'Discover the signs.\nUnderstand the meaning.\nFind your guidance.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFF3E7D3),
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 36),
                  GoldButton(
                    label: 'Get Started',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OnboardingScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (hasProfile)
                    TextButton(
                      onPressed: () => _continue(context),
                      child: const Text.rich(
                        TextSpan(
                          text: 'Already have a profile?  ',
                          style: TextStyle(
                            color: Color(0xFFBFB4A3),
                            fontSize: 13,
                          ),
                          children: [
                            TextSpan(
                              text: 'Continue',
                              style: TextStyle(
                                color: NimitColors.goldSoft,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 48),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          // Language choice before sign-up, top right.
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                child: _LanguageToggle(state: state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _continue(BuildContext context) {
    final state = AppScope.read(context);
    final profiles = state.profiles.where((p) => !_isDemo(p)).toList();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 4),
                child: Text('Choose your profile', style: NimitText.title),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  'Profiles saved on this device',
                  style: NimitText.caption,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final p in profiles)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: NimitColors.goldWash,
                          child: Text(
                            p.fullName.trim().isEmpty
                                ? '?'
                                : p.fullName.trim()[0].toUpperCase(),
                            style: const TextStyle(
                              color: NimitColors.goldDeep,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        title: Text(p.fullName),
                        subtitle: Text(
                          'Born ${DateFormat('MMM d, yyyy').format(p.birthDate)}'
                          '${p.birthTimeLabel == null ? '' : ', ${p.birthTimeLabel}'}',
                        ),
                        trailing: p.id == state.active?.id
                            ? const Icon(
                                Icons.check_circle,
                                color: NimitColors.gold,
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () async {
                          Navigator.pop(ctx);
                          await state.switchProfile(p);
                          await state.completeOnboarding(p);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    // Reuse the demo slot only while it still holds the demo profile;
    // otherwise Get Started always creates a new profile.
    final isSeed = state.active == null || _isDemo(state.active!);
    return DetailScaffold(
      title: 'Your Profile',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const Center(child: NimitMark(size: 72)),
          const SizedBox(height: 16),
          const Text(
            'Tell us about you',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kSerif,
              fontFamilyFallback: kSerifFallback,
              fontSize: 24,
              color: NimitColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your full birth name and date of birth unlock your numerology, astrology and BaZi readings. Everything stays on this device.',
            textAlign: TextAlign.center,
            style: NimitText.body,
          ),
          const SizedBox(height: 28),
          ProfileForm(
            reuseId: isSeed ? 'default_1' : null,
            submitLabel: 'Begin my journey',
            onSubmit: (profile) async {
              await state.completeOnboarding(profile);
              if (context.mounted) {
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  final AppState state;
  const _LanguageToggle({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: NimitColors.nightDeep.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x55F3E7D3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in AppState.languages.entries)
            GestureDetector(
              onTap: () => state.setLanguage(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: e.key == state.language
                      ? NimitColors.gold
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  e.key == 'en' ? 'EN' : e.value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: e.key == state.language
                        ? Colors.white
                        : const Color(0xFFF3E7D3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
