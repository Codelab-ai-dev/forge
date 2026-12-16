import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../domain/periodization.dart';
import 'program_providers.dart';

class ProgramsScreen extends ConsumerWidget {
  const ProgramsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.programsTitle)),
      body: AsyncView(
        value: ref.watch(programsProvider),
        data: (programs) => programs.isEmpty
            ? EmptyState(
                icon: Icons.view_timeline_outlined,
                title: l10n.programsEmpty,
                message: l10n.programsEmptyHint,
              )
            : ListView.separated(
                padding: const EdgeInsets.all(ForgeTokens.space4),
                itemCount: programs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: ForgeTokens.space2),
                itemBuilder: (context, i) {
                  final p = programs[i];
                  return Card(
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text([
                        l10n.weeksCount(p.durationWeeks),
                        if (p.startDate != null)
                          l10n.startsOn(context.shortDate(p.startDate!)),
                      ].join(' · ')),
                      trailing: StatusPill(
                        label: l10n.programStatus(p.status),
                        color: p.status == ProgramStatus.active
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      onTap: () => context.go('/profile/programs/${p.id}'),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ProgramDetail {
  const _ProgramDetail(this.program, this.phases, this.weeks);
  final TrainingProgram program;
  final List<TrainingPhase> phases;
  final List<WeekRule> weeks;
}

final _programDetailProvider =
    FutureProvider.family<_ProgramDetail?, String>((ref, id) async {
  final db = ref.watch(appDatabaseProvider);
  final repo = ref.watch(programRepositoryProvider);
  final program = await (db.select(db.trainingPrograms)
        ..where((p) => p.id.equals(id)))
      .getSingleOrNull();
  if (program == null) return null;
  return _ProgramDetail(
      program, await repo.phases(id), await repo.weekRules(id));
});

class ProgramDetailScreen extends ConsumerWidget {
  const ProgramDetailScreen({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.programTitle)),
      body: AsyncView(
        value: ref.watch(_programDetailProvider(programId)),
        data: (d) {
          if (d == null) {
            return EmptyState(
              icon: Icons.search_off,
              title: l10n.notFound,
              message: '',
            );
          }
          final p = d.program;
          return ListView(
            padding: const EdgeInsets.all(ForgeTokens.space4),
            children: [
              Text(p.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: ForgeTokens.space2),
              Wrap(
                spacing: ForgeTokens.space2,
                children: [
                  StatusPill(
                    label: l10n.programStatus(p.status),
                    color: theme.colorScheme.primary,
                  ),
                  if (p.startDate != null)
                    Text(l10n.startsOn(context.shortDate(p.startDate!))),
                ],
              ),
              if (p.description != null) ...[
                const SizedBox(height: ForgeTokens.space3),
                Text(p.description!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: ForgeTokens.space4),
              for (final phase in d.phases) ...[
                SectionCard(
                  label: l10n.phaseLabel(phase.phaseNumber, phase.name),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.weeksRange(phase.startWeek, phase.endWeek),
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: ForgeTokens.space2),
                      for (final g in phase.goals)
                        Text('· $g', style: theme.textTheme.bodyMedium),
                      const Divider(height: ForgeTokens.space5),
                      for (final w in d.weeks.where((w) =>
                          w.weekNumber >= phase.startWeek &&
                          w.weekNumber <= phase.endWeek))
                        _WeekRow(rule: w),
                    ],
                  ),
                ),
                const SizedBox(height: ForgeTokens.space3),
              ],
              Text(l10n.prescriptionDisclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
            ],
          );
        },
      ),
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.rule});

  final WeekRule rule;

  static String _r(int a, int b) => a == b ? '$a' : '$a–$b';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ForgeTokens.space1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text('S${rule.weekNumber}',
                style: theme.textTheme.titleSmall),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_r(rule.mainSetsMin, rule.mainSetsMax)} × '
                  '${_r(rule.mainRepsMin, rule.mainRepsMax)} · '
                  '${l10n.rir} ${_r(rule.rirMin, rule.rirMax)}'
                  '${rule.cardioTargetMinutes == null ? '' : ' · ${l10n.cardio} ${rule.cardioTargetMinutes} ${l10n.unitMinutes}'}',
                  style: theme.textTheme.bodyMedium,
                ),
                if (rule.isDeload)
                  Text(l10n.deloadWeek,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
