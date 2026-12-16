import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../../training_programs/domain/session_plan.dart';
import '../../training_programs/presentation/program_providers.dart';
import '../domain/session_clock.dart';
import 'session_providers.dart';
import 'timer_widgets.dart';

/// Stopwatch for a cardio block (walk, run, bike…): counts up, optionally
/// toward a goal, or guides prescribed intervals step by step.
class CardioTimerScreen extends ConsumerStatefulWidget {
  const CardioTimerScreen({
    super.key,
    required this.scheduledId,
    required this.block,
  });

  final String scheduledId;

  /// Index of the cardio block within the session plan.
  final int block;

  @override
  ConsumerState<CardioTimerScreen> createState() => _CardioTimerScreenState();
}

class _CardioTimerScreenState extends ConsumerState<CardioTimerScreen> {
  CardioModality? _modality;
  bool _goalChosen = false;
  int? _goalMinutes;
  bool _busy = false;

  /// Last interval step and goal state seen, to cue transitions once.
  int? _lastStep;
  bool? _goalWasReached;
  String? _alertKey;

  SessionActions get _actions => ref.read(sessionActionsProvider);

  static const _goalPresets = [10, 15, 20, 30, 45, 60];

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.saveFailed('$e'))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  int _elapsed(WorkoutSession? s, DateTime now) => s == null
      ? 0
      : elapsedSeconds(
          startedAt: s.startedAt,
          now: now,
          pausedAt: s.pausedAt,
          pausedTotalSeconds: s.pausedTotalSeconds,
        );

  /// Cues the athlete in-app and keeps one notification scheduled for the
  /// next boundary (end of the step or of the goal).
  void _track(WorkoutSession? session, int elapsed, IntervalPlan? intervals,
      int? goal) {
    final l10n = context.l10n;
    final running = session != null && session.pausedAt == null;

    final position = intervals?.at(elapsed);
    final step = running ? (position?.index ?? -1) : null;
    if (step != null && _lastStep != null && step != _lastStep) timerCue();
    if (step != null) _lastStep = step;

    final reached = goal != null && elapsed >= goal * 60;
    if (running && intervals == null && reached && _goalWasReached == false) {
      timerCue();
    }
    _goalWasReached = reached;

    String key = 'none';
    (int, String, String)? alert;
    if (running && intervals != null && position != null) {
      final next = position.index + 1 < intervals.steps.length
          ? intervals.steps[position.index + 1]
          : null;
      key = 'step-${position.index}';
      alert = (
        position.remainingSeconds,
        next == null ? l10n.intervalsDone : l10n.intervalKind(next.kind),
        next?.round == null
            ? l10n.cardio
            : l10n.intervalRound(next!.round!, intervals.rounds),
      );
    } else if (running && intervals == null && goal != null && !reached) {
      key = 'goal-$goal-${session.pausedTotalSeconds}';
      alert = (
        goal * 60 - elapsed,
        l10n.cardioGoalReached,
        l10n.cardioGoalAlert(goal),
      );
    }
    if (key == _alertKey) return;
    _alertKey = key;
    if (alert == null) {
      unawaited(_actions.cancelCardioAlert());
    } else {
      unawaited(_actions.scheduleCardioAlert(
        DateTime.now().add(Duration(seconds: alert.$1)),
        alert.$2,
        alert.$3,
      ));
    }
  }

  Future<void> _finish(WorkoutSession session, CardioModality modality) async {
    final l10n = context.l10n;
    final result = await showModalBottomSheet<(double?, int?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FinishSheet(),
    );
    if (result == null || !mounted) return;
    final seconds = _elapsed(session, DateTime.now().toUtc());
    if (seconds < 1) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cardioTooShort)));
      return;
    }
    await _run(() async {
      await _actions.cancelCardioAlert();
      await _actions.repo.finishCardio(
        session.id,
        modality: modality,
        distanceMeters: result.$1 == null ? null : result.$1! * 1000,
        rpe: result.$2,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cardioSaved(formatClock(seconds)))));
      context.pop();
    });
  }

  Future<void> _discard(WorkoutSession session) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.liveDiscard),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.liveDiscard)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      await _actions.discard(session.id, isCardio: true);
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = ref.watch(
        openSessionProvider((widget.scheduledId, SessionType.conditioning)));
    final session = open.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cardio),
        actions: [
          if (session != null)
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(
                    onTap: () => _discard(session),
                    child: Text(l10n.liveDiscard)),
              ],
            ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(sessionPlanProvider(widget.scheduledId)),
        data: (plan) {
          final cardio = plan?.cardio.elementAtOrNull(widget.block);
          if (plan == null || cardio == null) {
            return EmptyState(
              icon: Icons.link_off,
              title: l10n.sessionPlanMissing,
              message: l10n.sessionPlanMissingHint,
            );
          }
          return _body(plan, cardio, session, open.isLoading);
        },
      ),
    );
  }

  Widget _body(SessionPlan plan, PlannedCardio cardio, WorkoutSession? session,
      bool loading) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final modality = _modality ?? cardio.modality;
    final intervals = IntervalPlan.tryBuild(
      warmupMinutes: cardio.warmupMinutes,
      repeats: cardio.repeats,
      workSeconds: cardio.workSeconds,
      recoverySeconds: cardio.recoverySeconds,
      cooldownMinutes: cardio.cooldownMinutes,
    );
    final goal = _goalChosen ? _goalMinutes : cardio.targetMinutes;
    final goals = {
      ..._goalPresets,
      if (cardio.targetMinutes != null) cardio.targetMinutes!,
    }.toList()
      ..sort();
    final paused = session?.pausedAt != null;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(ForgeTokens.space4),
            children: [
              Text(cardio.description, style: theme.textTheme.titleMedium),
              const SizedBox(height: ForgeTokens.space4),
              SectionCard(
                label: l10n.cardioActivity,
                child: Wrap(
                  spacing: ForgeTokens.space2,
                  runSpacing: ForgeTokens.space2,
                  children: [
                    for (final m in CardioModality.values)
                      ChoiceChip(
                        key: Key('modality-${m.name}'),
                        label: Text(l10n.cardioModality(m)),
                        selected: m == modality,
                        onSelected: (_) => setState(() => _modality = m),
                      ),
                  ],
                ),
              ),
              if (intervals == null) ...[
                const SizedBox(height: ForgeTokens.space2),
                SectionCard(
                  label: l10n.cardioGoal,
                  child: Wrap(
                    spacing: ForgeTokens.space2,
                    runSpacing: ForgeTokens.space2,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.cardioGoalFree),
                        selected: goal == null,
                        onSelected: (_) => setState(() {
                          _goalChosen = true;
                          _goalMinutes = null;
                        }),
                      ),
                      for (final g in goals)
                        ChoiceChip(
                          key: Key('goal-$g'),
                          label: Text('$g ${l10n.unitMinutes}'),
                          selected: goal == g,
                          onSelected: (_) => setState(() {
                            _goalChosen = true;
                            _goalMinutes = g;
                          }),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: ForgeTokens.space2),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(ForgeTokens.space5),
                  child: TickerBuilder(builder: (context, now) {
                    final elapsed = _elapsed(session, now);
                    _track(session, elapsed, intervals, goal);
                    return intervals == null
                        ? _GoalClock(
                            elapsed: elapsed, goal: goal, paused: paused)
                        : _IntervalClock(
                            elapsed: elapsed,
                            plan: intervals,
                            started: session != null,
                            paused: paused,
                          );
                  }),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(ForgeTokens.space4),
            child: session == null
                ? SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('cardio-start'),
                      onPressed: _busy || loading
                          ? null
                          : () => _run(() => _actions.repo.startCardio(
                                widget.scheduledId,
                                name: plan.type == SessionType.conditioning
                                    ? plan.name
                                    : '${l10n.cardio} · ${plan.name}',
                              )),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.cardioStart),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('cardio-pause'),
                          onPressed: _busy
                              ? null
                              : () => _run(() => paused
                                  ? _actions.repo.resume(session.id)
                                  : _actions.repo.pause(session.id)),
                          icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                          label: Text(
                              paused ? l10n.actionResume : l10n.actionPause),
                        ),
                      ),
                      const SizedBox(width: ForgeTokens.space3),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('cardio-finish'),
                          onPressed:
                              _busy ? null : () => _finish(session, modality),
                          icon: const Icon(Icons.flag),
                          label: Text(l10n.cardioFinish),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _GoalClock extends StatelessWidget {
  const _GoalClock({
    required this.elapsed,
    required this.goal,
    required this.paused,
  });

  final int elapsed;
  final int? goal;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goalSeconds = goal == null ? null : goal! * 60;
    final reached = goalSeconds != null && elapsed >= goalSeconds;
    return Column(
      children: [
        if (paused)
          Text(l10n.timerPaused,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: ForgeColors.of(context).warning)),
        ClockText(formatClock(elapsed),
            key: const Key('cardio-clock'), size: 72),
        if (goalSeconds != null) ...[
          const SizedBox(height: ForgeTokens.space3),
          LinearProgressIndicator(
            value: (elapsed / goalSeconds).clamp(0, 1).toDouble(),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: ForgeTokens.space2),
          Text(
            reached
                ? l10n.cardioGoalReached
                : l10n.cardioRemaining(formatClock(goalSeconds - elapsed)),
            style: theme.textTheme.titleMedium?.copyWith(
              color: reached ? theme.colorScheme.primary : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

class _IntervalClock extends StatelessWidget {
  const _IntervalClock({
    required this.elapsed,
    required this.plan,
    required this.started,
    required this.paused,
  });

  final int elapsed;
  final IntervalPlan plan;
  final bool started;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final position = plan.at(elapsed);
    final total = plan.totalSeconds;

    if (position == null) {
      return Column(
        children: [
          ClockText(formatClock(elapsed),
              key: const Key('cardio-clock'), size: 72),
          const SizedBox(height: ForgeTokens.space2),
          Text(l10n.intervalsDone,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: scheme.primary)),
        ],
      );
    }

    final step = position.step;
    final next = position.index + 1 < plan.steps.length
        ? plan.steps[position.index + 1]
        : null;
    final color = switch (step.kind) {
      IntervalKind.work => scheme.primary,
      IntervalKind.recovery => ForgeColors.of(context).warning,
      _ => scheme.onSurface,
    };
    return Column(
      children: [
        Text(
          paused
              ? '${l10n.intervalKind(step.kind)} · ${l10n.timerPaused}'
              : l10n.intervalKind(step.kind),
          style: theme.textTheme.headlineSmall?.copyWith(color: color),
        ),
        if (step.round != null)
          Text(l10n.intervalRound(step.round!, plan.rounds),
              style: theme.textTheme.bodyMedium),
        ClockText(formatClock(position.remainingSeconds),
            key: const Key('cardio-clock'), size: 72, color: color),
        if (next != null)
          Text(
            l10n.intervalNext(
                '${l10n.intervalKind(next.kind)} ${formatClock(next.seconds)}'),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: ForgeTokens.space3),
        LinearProgressIndicator(
          value: started ? (elapsed / total).clamp(0, 1).toDouble() : 0,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: ForgeTokens.space2),
        Text(
          '${formatClock(elapsed)} / ${formatClock(total)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Optional distance and perceived effort before saving the block.
class _FinishSheet extends StatefulWidget {
  const _FinishSheet();

  @override
  State<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<_FinishSheet> {
  final _distance = TextEditingController();
  int? _rpe;

  @override
  void dispose() {
    _distance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ForgeTokens.space4,
        ForgeTokens.space4,
        ForgeTokens.space4,
        ForgeTokens.space4 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.cardioFinish, style: theme.textTheme.titleLarge),
          const SizedBox(height: ForgeTokens.space4),
          TextField(
            key: const Key('cardio-distance'),
            controller: _distance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.cardioDistance),
          ),
          const SizedBox(height: ForgeTokens.space4),
          Text(l10n.cardioRpe, style: theme.textTheme.labelLarge),
          const SizedBox(height: ForgeTokens.space2),
          Wrap(
            spacing: ForgeTokens.space1,
            runSpacing: ForgeTokens.space1,
            children: [
              for (var r = 1; r <= 10; r++)
                ChoiceChip(
                  label: Text('$r'),
                  selected: _rpe == r,
                  onSelected: (on) => setState(() => _rpe = on ? r : null),
                ),
            ],
          ),
          const SizedBox(height: ForgeTokens.space5),
          FilledButton(
            key: const Key('cardio-save'),
            onPressed: () {
              final km = double.tryParse(
                  _distance.text.trim().replaceAll(',', '.'));
              Navigator.pop(
                  context, (km != null && km > 0 ? km : null, _rpe));
            },
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
  }
}
