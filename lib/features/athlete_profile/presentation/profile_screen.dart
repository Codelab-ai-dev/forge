import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/widgets/section_card.dart';
import '../data/athlete_repository.dart';
import 'profile_form.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final athlete = ref.watch(activeAthleteProvider).value;
    if (athlete == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final age =
        athlete.birthYear == null ? null : DateTime.now().year - athlete.birthYear!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(ForgeTokens.space4),
        children: [
          SectionCard(
            label: l10n.profileAthlete,
            trailing: TextButton.icon(
              onPressed: () => context.go('/profile/edit'),
              icon: const Icon(Icons.edit, size: 18),
              label: Text(l10n.actionEdit),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(athlete.displayName, style: theme.textTheme.headlineSmall),
                const SizedBox(height: ForgeTokens.space3),
                Wrap(
                  spacing: ForgeTokens.space5,
                  runSpacing: ForgeTokens.space3,
                  children: [
                    if (age != null)
                      MetricTile(value: '≈$age', caption: l10n.profileAge),
                    if (athlete.heightCm != null)
                      MetricTile(
                        value: context.number(athlete.heightCm!),
                        caption: l10n.fieldHeightCm,
                      ),
                    MetricTile(
                      value: '${athlete.gymDaysPerWeek}',
                      caption: l10n.fieldGymDays,
                    ),
                  ],
                ),
                const SizedBox(height: ForgeTokens.space3),
                Text(
                  [
                    l10n.experience(athlete.experienceLevel),
                    '${l10n.fieldCardioBaseline}: ${l10n.cardioBaseline(athlete.cardioBaseline)}',
                    if (athlete.goals.isNotEmpty)
                      athlete.goals.map((g) => goalLabel(l10n, g)).join(', '),
                  ].join('\n'),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: ForgeTokens.space4),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.view_timeline_outlined),
                  title: Text(l10n.programsTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/profile/programs'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(l10n.libraryTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/profile/library'),
                ),
              ],
            ),
          ),
          const SizedBox(height: ForgeTokens.space4),
          Text(
            l10n.disclaimer,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<ProfileFormState>();
  bool _saving = false;

  Future<void> _save(Athlete athlete) async {
    final input = _formKey.currentState!.validateAndBuild();
    if (input == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(athleteRepositoryProvider).update(athlete.id, input);
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.saveFailed('$e'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final athlete = ref.watch(activeAthleteProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileEdit),
        actions: [
          if (athlete != null)
            TextButton(
              onPressed: _saving ? null : () => _save(athlete),
              child: Text(l10n.actionSave),
            ),
        ],
      ),
      body: athlete == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              children: [
                ProfileForm(
                  key: _formKey,
                  showWeight: false,
                  initial: AthleteProfileInput(
                    displayName: athlete.displayName,
                    birthYear: athlete.birthYear,
                    heightCm: athlete.heightCm,
                    experienceLevel: athlete.experienceLevel,
                    experienceNotes: athlete.experienceNotes,
                    gymDaysPerWeek: athlete.gymDaysPerWeek,
                    cardioBaseline: athlete.cardioBaseline,
                    currentSport: athlete.currentSport,
                    injuryNotes: athlete.injuryNotes,
                    goals: athlete.goals,
                    preferredUnit: athlete.preferredUnit,
                  ),
                ),
              ],
            ),
    );
  }
}
