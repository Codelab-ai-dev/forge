import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/status_colors.dart';
import 'program_providers.dart';

/// Training tab: the program calendar, one week at a time.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  int? _week;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navTrain)),
      body: AsyncView(
        value: ref.watch(activeProgramProvider),
        data: (state) {
          if (state == null) {
            return EmptyState(
              icon: Icons.calendar_month_outlined,
              title: l10n.dashboardNoProgram,
              message: l10n.trainNoProgramHint,
              action: OutlinedButton(
                onPressed: () => context.go('/profile/programs'),
                child: Text(l10n.programsTitle),
              ),
            );
          }
          final duration = state.program.durationWeeks;
          final week = (_week ?? state.progress.currentWeek ?? 1)
              .clamp(1, duration);
          final sessions = state.week(week);
          final theme = Theme.of(context);

          return ListView(
            padding: const EdgeInsets.all(ForgeTokens.space4),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.previousWeek,
                    onPressed:
                        week > 1 ? () => setState(() => _week = week - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(l10n.dashboardWeekOf(week, duration),
                            style: theme.textTheme.titleLarge),
                        if (sessions.isNotEmpty)
                          Text(
                            '${context.shortDate(sessions.first.scheduledDate)} – '
                            '${context.shortDate(sessions.last.scheduledDate)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextWeek,
                    onPressed: week < duration
                        ? () => setState(() => _week = week + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: ForgeTokens.space3),
              for (final s in sessions) ...[
                Card(
                  child: ListTile(
                    minVerticalPadding: ForgeTokens.space3,
                    leading: Icon(sessionTypeIcon(s.sessionType),
                        color: s.scheduledDate == state.today
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant),
                    title: Text(s.nameSnapshot),
                    subtitle: Text(context.shortDate(s.scheduledDate)),
                    trailing: StatusPill(
                      label: l10n.scheduledStatus(s.status),
                      color: scheduledStatusColor(context, s.status),
                    ),
                    onTap: () => context.go('/train/session/${s.id}'),
                  ),
                ),
                const SizedBox(height: ForgeTokens.space2),
              ],
            ],
          );
        },
      ),
    );
  }
}
