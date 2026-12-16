import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/status_colors.dart';
import '../../training_programs/domain/program_progress.dart';
import '../../training_programs/presentation/program_providers.dart';

final _latestWeightProvider = StreamProvider<AthleteMeasurement?>((ref) async* {
  final athlete = await ref.watch(activeAthleteProvider.future);
  if (athlete == null) {
    yield null;
    return;
  }
  yield* ref.watch(athleteRepositoryProvider).watchLatestWeight(athlete.id);
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final athlete = ref.watch(activeAthleteProvider).value;
    final program = ref.watch(activeProgramProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: AsyncView(
          value: program,
          data: (state) => ListView(
            padding: const EdgeInsets.all(ForgeTokens.space4),
            children: [
              Text(
                l10n.greeting(athlete?.displayName ?? ''),
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                context.longDate(LocalDate.today()),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: ForgeTokens.space5),
              if (state == null)
                _NoProgramCard()
              else ...[
                _ProgramCard(state: state),
                const SizedBox(height: ForgeTokens.space3),
                _TodayCard(state: state),
                const SizedBox(height: ForgeTokens.space3),
                _WeekCard(state: state),
              ],
              const SizedBox(height: ForgeTokens.space3),
              const _BodyWeightCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoProgramCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      label: l10n.dashboardProgram,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dashboardNoProgram,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: ForgeTokens.space3),
          OutlinedButton(
            onPressed: () => context.go('/profile/programs'),
            child: Text(l10n.programsTitle),
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.state});

  final ActiveProgramState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = state.progress;
    final next = p.nextSession;

    final headline = switch (p.timeline) {
      ProgramTimeline.notStarted => l10n.dashboardStartsIn(p.daysUntilStart),
      ProgramTimeline.running =>
        l10n.dashboardWeekOf(p.currentWeek!, p.durationWeeks),
      ProgramTimeline.finished => l10n.dashboardProgramFinished,
    };

    return SectionCard(
      label: l10n.dashboardProgram,
      onTap: () => context.go('/profile/programs/${state.program.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.program.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: ForgeTokens.space2),
          Text(headline, style: theme.textTheme.displaySmall),
          if (p.phase != null)
            Text(
              l10n.phaseLabel(p.phase!.number, p.phase!.name),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          const SizedBox(height: ForgeTokens.space3),
          Semantics(
            label: l10n.dashboardElapsed((p.elapsedFraction * 100).round()),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: p.elapsedFraction,
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(height: ForgeTokens.space4),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${p.completedSessions}/${p.totalSessions}',
                  caption: l10n.dashboardSessionsDone,
                ),
              ),
              Expanded(
                child: MetricTile(
                  value: '${p.weeksRemaining}',
                  caption: l10n.dashboardWeeksLeft(p.weeksRemaining),
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: ForgeTokens.space3),
            Text(
              l10n.dashboardNextSession(
                  next.name, context.shortDate(next.date)),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.state});

  final ActiveProgramState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = state.on(state.today);

    if (today.isEmpty) {
      return SectionCard(
        label: l10n.dashboardToday,
        child: Row(
          children: [
            Icon(Icons.bedtime_outlined,
                color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: ForgeTokens.space3),
            Expanded(
              child: Text(l10n.dashboardRestDay,
                  style: theme.textTheme.titleMedium),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final s in today) ...[
          SectionCard(
            key: Key('today-${s.id}'),
            label: l10n.dashboardToday,
            onTap: () => context.go('/train/session/${s.id}'),
            trailing: StatusPill(
              label: l10n.scheduledStatus(s.status),
              color: scheduledStatusColor(context, s.status),
            ),
            child: _TodayDetails(scheduled: s),
          ),
          if (s != today.last) const SizedBox(height: ForgeTokens.space3),
        ],
      ],
    );
  }
}

class _TodayDetails extends ConsumerWidget {
  const _TodayDetails({required this.scheduled});

  final ScheduledWorkout scheduled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final plan = ref.watch(sessionPlanProvider(scheduled.id)).value;
    final rir = plan?.targetRir;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(sessionTypeIcon(scheduled.sessionType),
                color: theme.colorScheme.primary),
            const SizedBox(width: ForgeTokens.space2),
            Text(l10n.sessionType(scheduled.sessionType),
                style: theme.textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: ForgeTokens.space2),
        Text(scheduled.nameSnapshot, style: theme.textTheme.headlineSmall),
        if (plan?.focus != null)
          Text(plan!.focus!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        if (plan != null) ...[
          const SizedBox(height: ForgeTokens.space4),
          Row(
            children: [
              if (plan.estimatedMinutes != null)
                Expanded(
                  child: MetricTile(
                    value: '≈${plan.estimatedMinutes}',
                    caption: l10n.unitMinutes,
                  ),
                ),
              if (plan.exercises.isNotEmpty)
                Expanded(
                  child: MetricTile(
                    value: '${plan.exercises.length}',
                    caption: l10n.dashboardExercises(plan.exercises.length),
                  ),
                ),
              if (rir != null)
                Expanded(
                  child: MetricTile(
                    value: rir.$1 == rir.$2 ? '${rir.$1}' : '${rir.$1}–${rir.$2}',
                    caption: l10n.targetRir,
                    emphasize: true,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.state});

  final ActiveProgramState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final week = state.progress.currentWeek;
    if (week == null) return const SizedBox.shrink();
    final a = state.currentWeekAdherence();
    final total = state.week(week).length;

    return SectionCard(
      label: l10n.dashboardThisWeek,
      onTap: () => context.go('/train'),
      child: Row(
        children: [
          Expanded(
            child: MetricTile(
              value: '${a.completed}/$total',
              caption: l10n.dashboardSessionsDone,
            ),
          ),
          Expanded(
            child: MetricTile(
              value: a.percent == null ? '—' : '${a.percent!.round()}%',
              caption: l10n.adherence,
              emphasize: true,
            ),
          ),
          Expanded(
            child: MetricTile(
              value: '${a.skipped}',
              caption: l10n.statusSkipped,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyWeightCard extends ConsumerWidget {
  const _BodyWeightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final latest = ref.watch(_latestWeightProvider).value;
    if (latest?.weightKg == null) return const SizedBox.shrink();
    return SectionCard(
      label: l10n.bodyWeight,
      child: MetricTile(
        value: '${context.number(latest!.weightKg!, decimals: 1)} kg',
        caption: context.shortDate(latest.measuredOn),
      ),
    );
  }
}
