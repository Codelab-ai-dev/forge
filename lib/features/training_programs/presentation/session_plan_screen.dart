import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../../workout_session/domain/session_clock.dart';
import '../../workout_session/presentation/session_providers.dart';
import '../domain/periodization.dart';
import '../domain/session_plan.dart';
import 'program_providers.dart';

/// What a scheduled session prescribes this week, with the reasons the
/// periodization engine gives for each value, and the entry point to train it.
class SessionPlanScreen extends ConsumerWidget {
  const SessionPlanScreen({super.key, required this.scheduledId});

  final String scheduledId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plan = ref.watch(sessionPlanProvider(scheduledId));
    final trainable = plan.value?.type == SessionType.strength &&
        plan.value!.exercises.any((e) => !e.isMobility);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sessionPlanTitle)),
      bottomNavigationBar:
          trainable ? _StartBar(scheduledId: scheduledId) : null,
      body: AsyncView(
        value: plan,
        data: (plan) {
          if (plan == null) {
            return EmptyState(
              icon: Icons.link_off,
              title: l10n.sessionPlanMissing,
              message: l10n.sessionPlanMissingHint,
            );
          }
          return _PlanView(plan: plan, scheduledId: scheduledId);
        },
      ),
    );
  }
}

class _PlanView extends StatelessWidget {
  const _PlanView({required this.plan, required this.scheduledId});

  final SessionPlan plan;
  final String scheduledId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final week = plan.week;

    return ListView(
      padding: const EdgeInsets.all(ForgeTokens.space4),
      children: [
        Text(plan.name, style: theme.textTheme.headlineMedium),
        Text(
          [
            l10n.weekNumber(plan.weekNumber),
            if (plan.focus != null) plan.focus!,
            if (plan.estimatedMinutes != null)
              '≈${plan.estimatedMinutes} ${l10n.unitMinutes}',
          ].join(' · '),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (week != null && week.isDeload) ...[
          const SizedBox(height: ForgeTokens.space3),
          StatusPill(
              label: l10n.deloadWeek, color: theme.colorScheme.primary),
        ],
        if (week?.notes != null) ...[
          const SizedBox(height: ForgeTokens.space2),
          Text(week!.notes!, style: theme.textTheme.bodySmall),
        ],
        if (plan.notes != null) ...[
          const SizedBox(height: ForgeTokens.space2),
          Text(plan.notes!, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: ForgeTokens.space4),
        for (final e in plan.exercises) ...[
          _ExerciseTile(exercise: e),
          const SizedBox(height: ForgeTokens.space2),
        ],
        if (plan.cardio.isNotEmpty) ...[
          const SizedBox(height: ForgeTokens.space2),
          SectionCard(
            label: l10n.cardio,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, c) in plan.cardio.indexed) ...[
                  Text(c.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: ForgeTokens.space2),
                  _CardioButton(scheduledId: scheduledId, block: i),
                  const SizedBox(height: ForgeTokens.space3),
                ],
                _CardioLogged(scheduledId: scheduledId),
                Text(l10n.cardioTolerance,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
        const SizedBox(height: ForgeTokens.space4),
        Text(
          l10n.prescriptionDisclaimer,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise});

  final PlannedExercise exercise;

  String _range(int? a, int? b) {
    if (a == null && b == null) return '';
    if (a == null || b == null || a == b) return '${a ?? b}';
    return '$a–$b';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = exercise.prescription;

    final volume = StringBuffer('${p.sets} × ');
    if (p.durationSeconds != null) {
      volume.write('${p.durationSeconds} s');
    } else if (p.distanceMeters != null) {
      volume.write('${p.distanceMeters} m');
    } else {
      volume.write(_range(p.repsMin, p.repsMax));
    }
    if (p.perSide) volume.write(' ${l10n.perSide}');

    final details = [
      if (p.rirMin != null) '${l10n.rir} ${_range(p.rirMin, p.rirMax)}',
      if (p.restSeconds != null) l10n.restSeconds(_mmss(p.restSeconds!)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(ForgeTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(exercise.name, style: theme.textTheme.titleMedium),
                ),
                if (!exercise.isMobility)
                  Text(l10n.role(exercise.role),
                      style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: ForgeTokens.space2),
            Text(volume.toString(),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(color: theme.colorScheme.primary)),
            if (details.isNotEmpty)
              Text(details.join(' · '), style: theme.textTheme.bodyMedium),
            if (p.optionalExtraSets > 0)
              Text(l10n.optionalExtraSets(p.optionalExtraSets),
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: ForgeColors.of(context).warning)),
            for (final n in p.notes)
              if (n != PrescriptionNote.extraSetsIfTolerated &&
                  n != PrescriptionNote.deloadWeek)
                Text('· ${_noteText(l10n, n)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
            if (exercise.notes != null)
              Padding(
                padding: const EdgeInsets.only(top: ForgeTokens.space1),
                child: Text(exercise.notes!, style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }

  static String _mmss(int seconds) {
    final m = seconds ~/ 60, s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String _noteText(AppLocalizations l10n, PrescriptionNote n) =>
      switch (n) {
        PrescriptionNote.weekRuleApplied => l10n.noteWeekRuleApplied,
        PrescriptionNote.setsCappedByWeek => l10n.noteSetsCapped,
        PrescriptionNote.templateRepsKept => l10n.noteTemplateReps,
        PrescriptionNote.extraSetsIfTolerated => '',
        PrescriptionNote.deloadWeek => l10n.deloadWeek,
      };
}

/// Starts the strength session, or resumes the one left open.
class _StartBar extends ConsumerWidget {
  const _StartBar({required this.scheduledId});

  final String scheduledId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final open = ref
        .watch(openSessionProvider((scheduledId, SessionType.strength)))
        .value;
    final status = ref.watch(scheduledWorkoutProvider(scheduledId)).value?.status;
    if (open == null &&
        (status == ScheduledStatus.completed ||
            status == ScheduledStatus.partial)) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ForgeTokens.space4),
        child: FilledButton.icon(
          key: const Key('live-start'),
          onPressed: () async {
            try {
              final id = await ref
                  .read(workoutSessionRepositoryProvider)
                  .startStrength(scheduledId);
              if (context.mounted) await context.push('/train/live/$id');
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.saveFailed('$e'))));
              }
            }
          },
          icon: Icon(open == null ? Icons.play_arrow : Icons.timer),
          label: Text(open == null ? l10n.liveStart : l10n.liveResume),
        ),
      ),
    );
  }
}

class _CardioButton extends ConsumerWidget {
  const _CardioButton({required this.scheduledId, required this.block});

  final String scheduledId;
  final int block;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final open = ref
        .watch(openSessionProvider((scheduledId, SessionType.conditioning)))
        .value;
    return Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.tonalIcon(
        key: Key('cardio-open-$block'),
        onPressed: () =>
            context.push('/train/session/$scheduledId/cardio/$block'),
        icon: Icon(open == null ? Icons.timer_outlined : Icons.timer),
        label: Text(open == null ? l10n.cardioStart : l10n.cardioResume),
      ),
    );
  }
}

class _CardioLogged extends ConsumerWidget {
  const _CardioLogged({required this.scheduledId});

  final String scheduledId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final logged = ref.watch(cardioLoggedProvider(scheduledId)).value ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in logged)
          Padding(
            padding: const EdgeInsets.only(bottom: ForgeTokens.space2),
            child: Row(
              children: [
                Icon(Icons.check_circle,
                    size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: ForgeTokens.space2),
                Expanded(
                  child: Text(l10n.cardioLogged(
                      formatClock(c.durationSeconds),
                      l10n.cardioModality(c.modality))),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
