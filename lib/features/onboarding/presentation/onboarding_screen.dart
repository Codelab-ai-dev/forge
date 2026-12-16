import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/seed/athletic_prep_program.dart';
import '../../../core/utils/local_date.dart';
import '../../athlete_profile/presentation/profile_form.dart';
import '../../training_programs/domain/schedule.dart';
import '../data/onboarding_service.dart';

final onboardingServiceProvider = Provider(
  (ref) => OnboardingService(
    ref.watch(appDatabaseProvider),
    ref.watch(athleteRepositoryProvider),
    ref.watch(programRepositoryProvider),
  ),
);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<ProfileFormState>();
  final _program = buildAthleticPrepProgram();
  int _step = 0;
  bool _withProgram = true;
  bool _saving = false;
  late LocalDate _start = _nextMonday();

  static LocalDate _nextMonday() {
    final today = LocalDate.today();
    return today.weekday == DateTime.monday
        ? today
        : today.addDays(8 - today.weekday);
  }

  Future<void> _pickStart() async {
    final today = LocalDate.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start.toLocalDateTime(),
      firstDate: today.addDays(-28).toLocalDateTime(),
      lastDate: today.addDays(365).toLocalDateTime(),
      helpText: context.l10n.onboardingStartDate,
    );
    if (picked != null) setState(() => _start = LocalDate.fromDateTime(picked));
  }

  void _next() {
    if (_step == 1 && _formKey.currentState?.validateAndBuild() == null) {
      return;
    }
    setState(() => _step++);
  }

  Future<void> _finish() async {
    final form = _formKey.currentState!;
    final profile = form.validateAndBuild();
    if (profile == null) {
      setState(() => _step = 1);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(onboardingServiceProvider).complete(
            profile: profile,
            initialWeightKg: form.weightKg,
            program: _withProgram ? _program : null,
            start: _withProgram ? _start : null,
          );
      // The router redirects to the dashboard once the athlete exists.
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
    final steps = [
      _WelcomeStep(),
      _ProfileStep(formKey: _formKey, experienceNotes: l10n.defaultExperienceNotes),
      _programStep(context),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_step + 1) / steps.length),
            Expanded(child: IndexedStack(index: _step, children: steps)),
            Padding(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed:
                          _saving ? null : () => setState(() => _step--),
                      child: Text(l10n.actionBack),
                    ),
                  const Spacer(),
                  if (_step < steps.length - 1)
                    FilledButton(
                      key: const Key('onboarding-next'),
                      onPressed: _next,
                      child: Text(_step == 0
                          ? l10n.onboardingStart
                          : l10n.actionContinue),
                    )
                  else
                    FilledButton(
                      key: const Key('onboarding-finish'),
                      onPressed: _saving ? null : _finish,
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.onboardingFinish),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _programStep(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final firstWeek = const ScheduleGenerator()
        .generate(
          start: _start,
          durationWeeks: 1,
          templates: [
            for (final t in _program.templates)
              TemplateSlot(templateId: t.name, weekday: t.weekday),
          ],
        )
        .first;

    return ListView(
      padding: const EdgeInsets.all(ForgeTokens.space4),
      children: [
        Text(l10n.onboardingProgramTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: ForgeTokens.space2),
        Text(l10n.onboardingProgramBody,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: ForgeTokens.space5),
        Card(
          child: RadioGroup<bool>(
            groupValue: _withProgram,
            onChanged: (v) => setState(() => _withProgram = v ?? true),
            child: Column(
              children: [
                RadioListTile<bool>(
                  value: true,
                  title: Text(_program.name),
                  subtitle: Text(l10n.programSummary(
                    _program.durationWeeks,
                    _program.phases.length,
                    _program.templates.length,
                  )),
                ),
                RadioListTile<bool>(
                  value: false,
                  title: Text(l10n.onboardingNoProgram),
                  subtitle: Text(l10n.onboardingNoProgramHint),
                ),
              ],
            ),
          ),
        ),
        if (_withProgram) ...[
          const SizedBox(height: ForgeTokens.space4),
          Text(_program.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: ForgeTokens.space5),
          ListTile(
            key: const Key('onboarding-start-date'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(l10n.onboardingStartDate),
            subtitle: Text(context.longDate(_start)),
            trailing: const Icon(Icons.edit_calendar),
            onTap: _pickStart,
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.flag_outlined),
            title: Text(l10n.onboardingFirstSession),
            subtitle: Text(
                '${firstWeek.templateId} · ${context.shortDate(firstWeek.date)}'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.sports_score),
            title: Text(l10n.onboardingEndsOn),
            subtitle: Text(context.longDate(
                _start.addDays(_program.durationWeeks * 7 - 1))),
          ),
        ],
      ],
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(ForgeTokens.space5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FORGE',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
                color: theme.colorScheme.primary,
              )),
          const SizedBox(height: ForgeTokens.space2),
          Text(l10n.appTagline, style: theme.textTheme.titleLarge),
          const SizedBox(height: ForgeTokens.space6),
          Text(l10n.onboardingWelcomeBody, style: theme.textTheme.bodyLarge),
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

class _ProfileStep extends StatelessWidget {
  const _ProfileStep({required this.formKey, required this.experienceNotes});

  final GlobalKey<ProfileFormState> formKey;
  final String experienceNotes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(ForgeTokens.space4),
      children: [
        Text(l10n.onboardingProfileTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: ForgeTokens.space2),
        Text(l10n.onboardingProfileBody,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: ForgeTokens.space5),
        ProfileForm(
          key: formKey,
          initial: ProfileDefaults.initial(experienceNotes),
          initialWeightKg: ProfileDefaults.initialWeightKg,
        ),
      ],
    );
  }
}
