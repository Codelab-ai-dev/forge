import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/section_card.dart';

final exercisesProvider = StreamProvider<List<Exercise>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.exercises)
        ..where((e) => e.archivedAt.isNull())
        ..orderBy([(e) => OrderingTerm.asc(e.name)]))
      .watch();
});

final mobilityExercisesProvider = StreamProvider<List<MobilityExercise>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.mobilityExercises)
        ..where((e) => e.archivedAt.isNull())
        ..orderBy([(e) => OrderingTerm.asc(e.name)]))
      .watch();
});

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String _query = '';

  bool _matches(String name) =>
      _query.isEmpty || name.toLowerCase().contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.libraryTitle),
          bottom: TabBar(tabs: [
            Tab(text: l10n.libraryStrength),
            Tab(text: l10n.libraryMobility),
          ]),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.search,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            Expanded(
              child: TabBarView(children: [
                AsyncView(
                  value: ref.watch(exercisesProvider),
                  data: (list) {
                    final items = list.where((e) => _matches(e.name)).toList();
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final e = items[i];
                        return ListTile(
                          title: Text(e.name),
                          subtitle: Text(e.primaryMuscles
                              .map(l10n.muscleGroup)
                              .join(', ')),
                          trailing: Text(l10n.bodyRegion(e.bodyRegion),
                              style: Theme.of(context).textTheme.labelSmall),
                          onTap: () =>
                              context.go('/profile/library/exercise/${e.id}'),
                        );
                      },
                    );
                  },
                ),
                AsyncView(
                  value: ref.watch(mobilityExercisesProvider),
                  data: (list) {
                    final items = list.where((e) => _matches(e.name)).toList();
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final e = items[i];
                        return ListTile(
                          title: Text(e.name),
                          subtitle: Text('${e.zone} · ${e.initialDosage}'),
                          onTap: () =>
                              context.go('/profile/library/mobility/${e.id}'),
                        );
                      },
                    );
                  },
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final exercise = ref
        .watch(exercisesProvider)
        .value
        ?.where((e) => e.id == id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(exercise?.name ?? '')),
      body: exercise == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              children: [
                SectionCard(
                  label: l10n.libraryDetails,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Line(l10n.primaryMuscles,
                          exercise.primaryMuscles.map(l10n.muscleGroup).join(', ')),
                      if (exercise.secondaryMuscles.isNotEmpty)
                        _Line(l10n.secondaryMuscles,
                            exercise.secondaryMuscles.map(l10n.muscleGroup).join(', ')),
                      _Line(l10n.loadRecording, l10n.loadType(exercise.loadType)),
                      if (exercise.isUnilateral)
                        _Line(l10n.unilateral, l10n.unilateralHint),
                      _Line(
                        l10n.oneRepMaxEstimate,
                        exercise.allowsOneRepMaxEstimate
                            ? l10n.oneRepMaxAllowed
                            : l10n.oneRepMaxNotAllowed,
                      ),
                    ],
                  ),
                ),
                if (exercise.instructions != null) ...[
                  const SizedBox(height: ForgeTokens.space3),
                  SectionCard(
                    label: l10n.instructions,
                    child: Text(exercise.instructions!,
                        style: theme.textTheme.bodyLarge),
                  ),
                ],
              ],
            ),
    );
  }
}

class MobilityDetailScreen extends ConsumerWidget {
  const MobilityDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final e = ref
        .watch(mobilityExercisesProvider)
        .value
        ?.where((e) => e.id == id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(e?.name ?? '')),
      body: e == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(ForgeTokens.space4),
              children: [
                for (final (label, text) in [
                  (l10n.libraryDetails,
                      '${e.description}\n\n${l10n.zone}: ${e.zone} · ${l10n.level}: ${l10n.mobilityLevel(e.level)}'),
                  (l10n.instructions, e.instructions),
                  (l10n.initialDosage, e.initialDosage),
                  (l10n.commonErrors, e.commonErrors),
                  (l10n.variants, e.variants),
                  if (e.sourceReference != null)
                    (l10n.reference, e.sourceReference!),
                ]) ...[
                  SectionCard(
                    label: label,
                    child: Text(text,
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                  const SizedBox(height: ForgeTokens.space3),
                ],
              ],
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: ForgeTokens.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
