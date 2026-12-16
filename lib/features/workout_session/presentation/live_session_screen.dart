import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/weight_units.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';
import '../data/workout_session_repository.dart';
import '../domain/session_clock.dart';
import 'session_providers.dart';
import 'timer_widgets.dart';

/// Strength session in progress: log each set and rest between them.
class LiveSessionScreen extends ConsumerStatefulWidget {
  const LiveSessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends ConsumerState<LiveSessionScreen> {
  /// Exercise the athlete expanded; null follows the first unfinished one.
  String? _openId;

  SessionActions get _actions => ref.read(sessionActionsProvider);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.saveFailed('$e'))));
    }
  }

  Future<void> _finish(LiveSession live) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.liveFinishTitle),
        content:
            Text(l10n.liveFinishBody(live.completedSets, live.targetSets)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel)),
          FilledButton(
              key: const Key('live-finish-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.liveFinish)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      final status = await _actions.finishStrength(widget.sessionId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(status == WorkoutSessionStatus.completed
              ? l10n.liveCompleted
              : l10n.livePartial)));
      context.pop();
    });
  }

  Future<void> _discard() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.liveDiscard),
        content: Text(l10n.liveDiscardBody),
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
      await _actions.discard(widget.sessionId, isCardio: false);
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(liveSessionProvider(widget.sessionId));
    final live = value.value;

    return Scaffold(
      appBar: AppBar(
        title: live == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(live.session.nameSnapshot),
                  TickerBuilder(
                    builder: (context, now) => Text(
                      formatClock(elapsedSeconds(
                        startedAt: live.session.startedAt,
                        now: now,
                        pausedAt: live.session.pausedAt,
                        pausedTotalSeconds: live.session.pausedTotalSeconds,
                      )),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('open-converter'),
            tooltip: l10n.converterTitle,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const WeightConverterSheet(),
            ),
            icon: const Icon(Icons.swap_horiz),
          ),
          if (live != null && live.session.endedAt == null) ...[
            TextButton(
              key: const Key('live-finish'),
              onPressed: () => _finish(live),
              child: Text(l10n.liveFinish),
            ),
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(onTap: _discard, child: Text(l10n.liveDiscard)),
              ],
            ),
          ],
        ],
      ),
      body: AsyncView(
        value: value,
        data: (live) {
          if (live == null) {
            return EmptyState(
              icon: Icons.link_off,
              title: l10n.notFound,
              message: l10n.sessionPlanMissingHint,
            );
          }
          if (live.exercises.isEmpty) {
            return EmptyState(
              icon: Icons.fitness_center,
              title: l10n.noDataYet,
              message: l10n.liveEmpty,
            );
          }
          final current = live.exercises.where((e) => !e.isDone).firstOrNull;
          final openId = _openId ?? current?.row.id;
          final resting = live.session.restEndsAt != null ||
              live.session.restPausedRemainingSeconds != null;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(ForgeTokens.space4),
                  children: [
                    for (final (i, e) in live.exercises.indexed) ...[
                      _ExerciseCard(
                        key: ValueKey(e.row.id),
                        index: i,
                        exercise: e,
                        expanded: e.row.id == openId,
                        onToggle: () => setState(() => _openId =
                            e.row.id == openId ? '' : e.row.id),
                        onLog: (values) => _run(() async {
                          final next = _nextAfter(live, e);
                          final lastPlanned = e.sets
                                  .where((s) => s.status == SetStatus.planned)
                                  .length ==
                              1;
                          await _actions.completeSet(
                            e,
                            weight: values.weight,
                            unit: values.unit,
                            reps: values.reps,
                            durationSeconds: values.seconds,
                            distanceMeters: values.meters,
                            alertTitle: l10n.restOver,
                            alertBody: l10n.restAlertBody(next.row.nameSnapshot),
                          );
                          // Follow the session once this exercise is done.
                          if (lastPlanned && mounted) {
                            setState(() => _openId = null);
                          }
                        }),
                        onUndo: (set) => _run(
                            () => _actions.repo.undoSet(set.id)),
                      ),
                      const SizedBox(height: ForgeTokens.space2),
                    ],
                  ],
                ),
              ),
              if (resting)
                _RestPanel(
                  session: live.session,
                  nextName: (current ?? live.exercises.last).row.nameSnapshot,
                  actions: _actions,
                )
              else
                _ManualRestBar(
                  seconds: (current ?? live.exercises.last).restSeconds,
                  onStart: (seconds) => _run(() => _actions.startRest(
                        widget.sessionId,
                        seconds,
                        alertTitle: l10n.restOver,
                        alertBody: l10n.restAlertBody(
                            (current ?? live.exercises.last).row.nameSnapshot),
                      )),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Exercise the athlete returns to after resting from a set of [e].
  static LiveExercise _nextAfter(LiveSession live, LiveExercise e) {
    final remaining = e.sets.where((s) => s.status == SetStatus.planned);
    if (remaining.length > 1 || e.nextPlanned == null) return e;
    return live.exercises
            .skipWhile((x) => x.row.id != e.row.id)
            .skip(1)
            .where((x) => !x.isDone)
            .firstOrNull ??
        e;
  }
}

class _SetValues {
  const _SetValues(
      {this.weight, this.unit, this.reps, this.seconds, this.meters});

  final double? weight;
  final WeightUnit? unit;
  final int? reps;
  final int? seconds;
  final int? meters;
}

enum _Measure { reps, seconds, meters }

class _ExerciseCard extends StatefulWidget {
  const _ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.expanded,
    required this.onToggle,
    required this.onLog,
    required this.onUndo,
  });

  final int index;
  final LiveExercise exercise;
  final bool expanded;
  final VoidCallback onToggle;
  final Future<void> Function(_SetValues values) onLog;
  final void Function(WorkoutSet set) onUndo;

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  /// Values the athlete changed; null means "use the suggested value".
  num? _weight;
  num? _measure;

  /// Unit chosen on the toggle; otherwise the one last used.
  WeightUnit? _unit;
  bool _saving = false;

  LiveExercise get e => widget.exercise;

  bool get _usesWeight =>
      e.row.loadType != LoadType.bodyweight && e.row.loadType != LoadType.band;

  _Measure get _measureKind {
    final reference = e.sets.firstOrNull;
    if (reference?.distanceMeters != null) return _Measure.meters;
    if (reference?.durationSeconds != null && reference?.targetReps == null) {
      return _Measure.seconds;
    }
    return _Measure.reps;
  }

  WeightUnit get _currentUnit =>
      _unit ??
      e.completed.lastOrNull?.unit ??
      e.lastUnit ??
      e.sets.firstOrNull?.unit ??
      WeightUnit.kg;

  /// Last load used, converted to the unit on screen.
  num get _suggestedWeight {
    final last = e.completed.lastOrNull;
    final (weight, unit) = last?.weight != null
        ? (last!.weight!, last.unit)
        : (e.lastWeight, e.lastUnit ?? _currentUnit);
    if (weight == null) return 0;
    return unit == _currentUnit
        ? weight
        : convertToLoadable(weight, unit, _currentUnit);
  }

  void _switchUnit(WeightUnit unit) {
    final from = _currentUnit;
    if (unit == from) return;
    final shown = (_weight ?? _suggestedWeight).toDouble();
    setState(() {
      _unit = unit;
      _weight = convertToLoadable(shown, from, unit);
    });
  }

  num get _suggestedMeasure {
    final next = e.nextPlanned;
    final last = e.completed.lastOrNull;
    return switch (_measureKind) {
      _Measure.reps =>
        next?.targetReps ?? last?.reps ?? e.row.targetRepsMax ?? 10,
      _Measure.seconds => next?.durationSeconds ?? last?.durationSeconds ?? 30,
      _Measure.meters => next?.distanceMeters ?? last?.distanceMeters ?? 20,
    };
  }

  Future<void> _log() async {
    setState(() => _saving = true);
    final measure = (_measure ?? _suggestedMeasure).toInt();
    await widget.onLog(_SetValues(
      weight: _usesWeight ? (_weight ?? _suggestedWeight).toDouble() : null,
      unit: _usesWeight ? _currentUnit : null,
      reps: _measureKind == _Measure.reps ? measure : null,
      seconds: _measureKind == _Measure.seconds ? measure : null,
      meters: _measureKind == _Measure.meters ? measure : null,
    ));
    if (mounted) {
      setState(() {
        _saving = false;
        _weight = null;
        _measure = null;
      });
    }
  }

  String _lastText(BuildContext context, WeightUnit shown) {
    final unit = e.lastUnit ?? shown;
    final text = '${context.number(e.lastWeight!, decimals: 2)} ${unit.name}';
    if (unit == shown) return text;
    final converted = convertWeight(e.lastWeight!, unit, shown);
    return '$text (${context.number(converted, decimals: 1)} ${shown.name})';
  }

  String _range(int? a, int? b) {
    if (a == null && b == null) return '';
    if (a == null || b == null || a == b) return '${a ?? b}';
    return '$a–$b';
  }

  String _target(AppLocalizations l10n) {
    final r = e.row;
    final volume = switch (_measureKind) {
      _Measure.reps => _range(r.targetRepsMin, r.targetRepsMax),
      _Measure.seconds => '${e.sets.firstOrNull?.durationSeconds} s',
      _Measure.meters => '${e.sets.firstOrNull?.distanceMeters} m',
    };
    final perSide = e.sets.firstOrNull?.perSide ?? false;
    return [
      '${r.targetSets ?? e.sets.length} × $volume${perSide ? ' ${l10n.perSide}' : ''}',
      if (r.targetRirMin != null)
        '${l10n.rir} ${_range(r.targetRirMin, r.targetRirMax)}',
      l10n.restSeconds(formatClock(e.restSeconds)),
    ].join(' · ');
  }

  String _setText(BuildContext context, WorkoutSet s) {
    final unit = s.unit.name;
    final load = s.weight == null || !_usesWeight
        ? ''
        : '${context.number(s.weight!, decimals: 2)} $unit × ';
    if (s.status == SetStatus.completed) {
      return switch (_measureKind) {
        _Measure.reps => '$load${s.reps ?? 0}',
        _Measure.seconds => '$load${s.durationSeconds ?? 0} s',
        _Measure.meters => '$load${s.distanceMeters ?? 0} m',
      };
    }
    return switch (_measureKind) {
      _Measure.reps => '× ${s.targetReps ?? ''}',
      _Measure.seconds => '${s.durationSeconds ?? ''} s',
      _Measure.meters => '${s.distanceMeters ?? ''} m',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = e.completed.length;
    final total = e.row.targetSets ?? e.sets.length;
    final next = e.nextPlanned;
    final unit = _currentUnit;
    final other = unit == WeightUnit.kg ? WeightUnit.lb : WeightUnit.kg;
    final shownWeight = (_weight ?? _suggestedWeight).toDouble();

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ForgeTokens.radiusCard),
        side: widget.expanded
            ? BorderSide(color: scheme.primary, width: 1.5)
            : BorderSide.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onToggle,
            child: Padding(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        e.isDone ? scheme.primary : scheme.surfaceContainerHighest,
                    foregroundColor:
                        e.isDone ? scheme.onPrimary : scheme.onSurface,
                    child: e.isDone
                        ? const Icon(Icons.check, size: 18)
                        : Text('${widget.index + 1}'),
                  ),
                  const SizedBox(width: ForgeTokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.row.nameSnapshot,
                            style: theme.textTheme.titleMedium),
                        Text(_target(l10n),
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: l10n.setsProgress(done, total),
                    color: e.isDone ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (widget.expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final s in e.sets)
                    _SetRow(
                      number: s.setNumber,
                      text: _setText(context, s),
                      status: s.status,
                      isNext: s.id == next?.id,
                      onUndo: s.status == SetStatus.completed
                          ? () => widget.onUndo(s)
                          : null,
                    ),
                  const SizedBox(height: ForgeTokens.space3),
                  if (_usesWeight) ...[
                    Center(
                      child: SegmentedButton<WeightUnit>(
                        key: const Key('unit-toggle'),
                        segments: const [
                          ButtonSegment(value: WeightUnit.lb, label: Text('lb')),
                          ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                        ],
                        selected: {unit},
                        onSelectionChanged: (s) => _switchUnit(s.first),
                      ),
                    ),
                    const SizedBox(height: ForgeTokens.space3),
                  ],
                  Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: ForgeTokens.space4,
                    runSpacing: ForgeTokens.space3,
                    children: [
                      if (_usesWeight)
                        NumberStepper(
                          key: const Key('stepper-weight'),
                          label: l10n.fieldWeight(unit.name),
                          value: shownWeight,
                          step: unit == WeightUnit.kg ? 2.5 : 5,
                          decimals: 2,
                          onChanged: (v) => setState(() => _weight = v),
                        ),
                      NumberStepper(
                        key: const Key('stepper-measure'),
                        label: switch (_measureKind) {
                          _Measure.reps => l10n.fieldReps,
                          _Measure.seconds => l10n.fieldSeconds,
                          _Measure.meters => l10n.fieldMeters,
                        },
                        value: _measure ?? _suggestedMeasure,
                        step: switch (_measureKind) {
                          _Measure.reps => 1,
                          _Measure.seconds => 5,
                          _Measure.meters => 5,
                        },
                        min: 1,
                        onChanged: (v) => setState(() => _measure = v),
                      ),
                    ],
                  ),
                  if (_usesWeight) ...[
                    const SizedBox(height: ForgeTokens.space2),
                    Text(
                      '= ${context.number(convertWeight(shownWeight, unit, other), decimals: 1)} ${other.name}',
                      key: const Key('weight-equivalent'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  if (_usesWeight && e.lastWeight != null) ...[
                    const SizedBox(height: ForgeTokens.space1),
                    Text(
                      l10n.lastTime(_lastText(context, unit)),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: ForgeTokens.space4),
                  if (next != null)
                    FilledButton.icon(
                      key: const Key('log-set'),
                      onPressed: _saving ? null : _log,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.logSet(next.setNumber)),
                    )
                  else
                    OutlinedButton.icon(
                      key: const Key('log-extra-set'),
                      onPressed: _saving ? null : _log,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.logExtraSet),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.number,
    required this.text,
    required this.status,
    required this.isNext,
    this.onUndo,
  });

  final int number;
  final String text;
  final SetStatus status;
  final bool isNext;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completed = status == SetStatus.completed;
    final color = completed
        ? scheme.onSurface
        : isNext
            ? scheme.primary
            : scheme.onSurfaceVariant;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ForgeTokens.minTouchTarget),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$number',
                style: theme.textTheme.titleSmall?.copyWith(color: color)),
          ),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: color,
                fontWeight: completed ? FontWeight.w600 : null,
                decoration: status == SetStatus.skipped
                    ? TextDecoration.lineThrough
                    : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (completed) ...[
            Icon(Icons.check_circle, color: scheme.primary, size: 20),
            IconButton(
              tooltip: context.l10n.undoSet(number),
              onPressed: onUndo,
              icon: const Icon(Icons.undo, size: 20),
            ),
          ],
        ],
      ),
    );
  }
}

/// Countdown between sets, recomputed from the persisted end instant.
class _RestPanel extends StatefulWidget {
  const _RestPanel({
    required this.session,
    required this.nextName,
    required this.actions,
  });

  final WorkoutSession session;
  final String nextName;
  final SessionActions actions;

  @override
  State<_RestPanel> createState() => _RestPanelState();
}

class _RestPanelState extends State<_RestPanel> {
  /// Length of the current rest, for the progress bar.
  int _total = 1;
  DateTime? _cuedFor;

  String get _id => widget.session.id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paused = widget.session.restPausedRemainingSeconds != null;

    return Material(
      color: ForgeColors.of(context).surfaceHigh,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(ForgeTokens.space4,
              ForgeTokens.space3, ForgeTokens.space4, ForgeTokens.space3),
          child: TickerBuilder(builder: (context, now) {
            final remaining = restRemainingSeconds(
                  now: now,
                  endsAt: widget.session.restEndsAt,
                  pausedRemaining: widget.session.restPausedRemainingSeconds,
                ) ??
                0;
            if (remaining > _total) _total = remaining;
            final over = remaining == 0;
            final endsAt = widget.session.restEndsAt;
            if (over && endsAt != null && _cuedFor != endsAt) {
              _cuedFor = endsAt;
              timerCue();
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            over
                                ? l10n.restOver
                                : paused
                                    ? '${l10n.restTitle} · ${l10n.timerPaused}'
                                    : l10n.restTitle,
                            style: theme.textTheme.labelLarge?.copyWith(
                                color: over ? scheme.primary : null),
                          ),
                          Text(widget.nextName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    ClockText(
                      formatClock(remaining),
                      key: const Key('rest-clock'),
                      size: 44,
                      color: over ? scheme.primary : null,
                    ),
                  ],
                ),
                const SizedBox(height: ForgeTokens.space2),
                LinearProgressIndicator(
                  value: over ? 1 : 1 - remaining / _total,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: ForgeTokens.space2),
                Row(
                  children: [
                    if (!over) ...[
                      IconButton.filledTonal(
                        tooltip: '−15 s',
                        onPressed: () => widget.actions.adjustRest(_id, -15,
                            alertTitle: l10n.restOver,
                            alertBody: l10n.restAlertBody(widget.nextName)),
                        icon: const Text('−15'),
                      ),
                      IconButton.filledTonal(
                        tooltip: paused ? l10n.actionResume : l10n.actionPause,
                        onPressed: () => widget.actions.toggleRestPause(_id,
                            alertTitle: l10n.restOver,
                            alertBody: l10n.restAlertBody(widget.nextName)),
                        icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                      ),
                      IconButton.filledTonal(
                        tooltip: '+15 s',
                        onPressed: () => widget.actions.adjustRest(_id, 15,
                            alertTitle: l10n.restOver,
                            alertBody: l10n.restAlertBody(widget.nextName)),
                        icon: const Text('+15'),
                      ),
                    ],
                    const Spacer(),
                    FilledButton(
                      key: const Key('rest-skip'),
                      onPressed: () => widget.actions.skipRest(_id),
                      child: Text(over ? l10n.actionContinue : l10n.restSkip),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// Starts a rest by hand, e.g. between exercises or after a warm-up set.
class _ManualRestBar extends StatelessWidget {
  const _ManualRestBar({required this.seconds, required this.onStart});

  final int seconds;
  final ValueChanged<int> onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const presets = [60, 90, 120, 180];
    final options = {seconds, ...presets}.toList()..sort();
    return Material(
      color: ForgeColors.of(context).surfaceHigh,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
              horizontal: ForgeTokens.space4, vertical: ForgeTokens.space2),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined),
              const SizedBox(width: ForgeTokens.space2),
              for (final s in options) ...[
                ActionChip(
                  label: Text(s == seconds
                      ? l10n.restStart(formatClock(s))
                      : formatClock(s)),
                  onPressed: () => onStart(s),
                ),
                const SizedBox(width: ForgeTokens.space2),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick kg ↔ lb conversion, e.g. for plates or a machine labelled in the
/// other unit.
class WeightConverterSheet extends StatefulWidget {
  const WeightConverterSheet({super.key});

  @override
  State<WeightConverterSheet> createState() => _WeightConverterSheetState();
}

class _WeightConverterSheetState extends State<WeightConverterSheet> {
  final _input = TextEditingController();
  WeightUnit _from = WeightUnit.lb;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final to = _from == WeightUnit.kg ? WeightUnit.lb : WeightUnit.kg;
    final value = double.tryParse(_input.text.trim().replaceAll(',', '.'));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        ForgeTokens.space4,
        ForgeTokens.space4,
        ForgeTokens.space4,
        ForgeTokens.space5 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.converterTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: ForgeTokens.space4),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('converter-input'),
                  controller: _input,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l10n.converterInput),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: ForgeTokens.space3),
              SegmentedButton<WeightUnit>(
                segments: const [
                  ButtonSegment(value: WeightUnit.lb, label: Text('lb')),
                  ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                ],
                selected: {_from},
                onSelectionChanged: (s) => setState(() => _from = s.first),
              ),
            ],
          ),
          const SizedBox(height: ForgeTokens.space5),
          Center(
            child: ClockText(
              value == null
                  ? '— ${to.name}'
                  : '${context.number(convertWeight(value, _from, to), decimals: 1)} ${to.name}',
              key: const Key('converter-result'),
              size: 44,
              color: theme.colorScheme.primary,
            ),
          ),
          if (value != null) ...[
            const SizedBox(height: ForgeTokens.space2),
            Text(
              l10n.converterLoadable(
                  '${context.number(convertToLoadable(value, _from, to), decimals: 1)} ${to.name}'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
