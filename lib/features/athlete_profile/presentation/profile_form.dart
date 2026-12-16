import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/forge_tokens.dart';
import '../../../shared/models/enums.dart';
import '../data/athlete_repository.dart';

/// Goal keys stored on the athlete; labels come from localization.
const athleteGoalKeys = ['strength', 'hypertrophy', 'performance', 'soccer'];

String goalLabel(AppLocalizations l10n, String key) => switch (key) {
      'strength' => l10n.goalStrength,
      'hypertrophy' => l10n.goalHypertrophy,
      'performance' => l10n.goalPerformance,
      'soccer' => l10n.goalSoccer,
      _ => key,
    };

/// Initial values for a new profile. Editable seeds only — nothing in the
/// business rules depends on them.
class ProfileDefaults {
  static AthleteProfileInput initial(String experienceNotes) =>
      AthleteProfileInput(
        displayName: '',
        birthYear: DateTime.now().year - 42,
        heightCm: 174,
        experienceLevel: ExperienceLevel.returning,
        experienceNotes: experienceNotes,
        gymDaysPerWeek: 4,
        cardioBaseline: CardioBaseline.low,
        goals: athleteGoalKeys,
        preferredUnit: WeightUnit.lb,
      );

  static const initialWeightKg = 84.0;
}

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.initial,
    this.initialWeightKg,
    this.showWeight = true,
  });

  final AthleteProfileInput initial;
  final double? initialWeightKg;
  final bool showWeight;

  @override
  State<ProfileForm> createState() => ProfileFormState();
}

class ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.displayName);
  late final _birthYear =
      TextEditingController(text: widget.initial.birthYear?.toString() ?? '');
  late final _height = TextEditingController(
      text: widget.initial.heightCm == null
          ? ''
          : _trim(widget.initial.heightCm!));
  late final _weight = TextEditingController(
      text: widget.initialWeightKg == null ? '' : _trim(widget.initialWeightKg!));
  late final _experienceNotes =
      TextEditingController(text: widget.initial.experienceNotes ?? '');
  late final _sport =
      TextEditingController(text: widget.initial.currentSport ?? '');
  late final _injuries =
      TextEditingController(text: widget.initial.injuryNotes ?? '');
  late ExperienceLevel _experience = widget.initial.experienceLevel;
  late CardioBaseline _cardio = widget.initial.cardioBaseline;
  late int _gymDays = widget.initial.gymDaysPerWeek;
  late WeightUnit _unit = widget.initial.preferredUnit;
  late final Set<String> _goals = {...widget.initial.goals};

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    for (final c in [
      _name,
      _birthYear,
      _height,
      _weight,
      _experienceNotes,
      _sport,
      _injuries,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parseDecimal(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  /// Validates and returns the input, or null if a field is invalid.
  AthleteProfileInput? validateAndBuild() {
    if (!_formKey.currentState!.validate()) return null;
    return AthleteProfileInput(
      displayName: _name.text,
      birthYear: int.tryParse(_birthYear.text.trim()),
      heightCm: _parseDecimal(_height.text),
      experienceLevel: _experience,
      experienceNotes: _experienceNotes.text,
      gymDaysPerWeek: _gymDays,
      cardioBaseline: _cardio,
      currentSport: _sport.text,
      injuryNotes: _injuries.text,
      goals: athleteGoalKeys.where(_goals.contains).toList(),
      preferredUnit: _unit,
    );
  }

  double? get weightKg => _parseDecimal(_weight.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final year = DateTime.now().year;
    const gap = SizedBox(height: ForgeTokens.space4);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('profile-name'),
            controller: _name,
            decoration: InputDecoration(labelText: l10n.fieldName),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.validationRequired : null,
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _birthYear,
                  decoration: InputDecoration(labelText: l10n.fieldBirthYear),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    final y = int.tryParse(v);
                    if (y == null || y < year - 100 || y > year - 10) {
                      return l10n.validationRange(year - 100, year - 10);
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: ForgeTokens.space3),
              Expanded(
                child: TextFormField(
                  controller: _height,
                  decoration: InputDecoration(labelText: l10n.fieldHeightCm),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: decimal,
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    final h = _parseDecimal(v);
                    if (h == null || h < 100 || h > 250) {
                      return l10n.validationRange(100, 250);
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          if (widget.showWeight) ...[
            gap,
            TextFormField(
              key: const Key('profile-weight'),
              controller: _weight,
              decoration: InputDecoration(
                labelText: l10n.fieldWeightKg,
                helperText: l10n.fieldWeightHelper,
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: decimal,
              validator: (v) {
                if (v == null || v.isEmpty) return null;
                final w = _parseDecimal(v);
                if (w == null || w < 30 || w > 300) {
                  return l10n.validationRange(30, 300);
                }
                return null;
              },
            ),
          ],
          gap,
          DropdownButtonFormField<ExperienceLevel>(
            initialValue: _experience,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.fieldExperience),
            items: [
              for (final e in ExperienceLevel.values)
                DropdownMenuItem(value: e, child: Text(l10n.experience(e))),
            ],
            onChanged: (v) => setState(() => _experience = v ?? _experience),
          ),
          gap,
          TextFormField(
            controller: _experienceNotes,
            decoration:
                InputDecoration(labelText: l10n.fieldExperienceNotes),
            maxLines: 2,
            minLines: 1,
          ),
          gap,
          Text(l10n.fieldGymDays, style: Theme.of(context).textTheme.bodyLarge),
          Slider(
            value: _gymDays.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$_gymDays',
            semanticFormatterCallback: (v) => l10n.daysPerWeek(v.round()),
            onChanged: (v) => setState(() => _gymDays = v.round()),
          ),
          Text(l10n.daysPerWeek(_gymDays),
              style: Theme.of(context).textTheme.bodySmall),
          gap,
          Text(l10n.fieldWeightUnit,
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: ForgeTokens.space2),
          SegmentedButton<WeightUnit>(
            key: const Key('profile-unit'),
            segments: const [
              ButtonSegment(value: WeightUnit.lb, label: Text('lb')),
              ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
            ],
            selected: {_unit},
            onSelectionChanged: (s) => setState(() => _unit = s.first),
          ),
          gap,
          DropdownButtonFormField<CardioBaseline>(
            initialValue: _cardio,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.fieldCardioBaseline),
            items: [
              for (final c in CardioBaseline.values)
                DropdownMenuItem(value: c, child: Text(l10n.cardioBaseline(c))),
            ],
            onChanged: (v) => setState(() => _cardio = v ?? _cardio),
          ),
          gap,
          TextFormField(
            controller: _sport,
            decoration: InputDecoration(
              labelText: l10n.fieldCurrentSport,
              hintText: l10n.fieldNoneHint,
            ),
          ),
          gap,
          TextFormField(
            controller: _injuries,
            decoration: InputDecoration(
              labelText: l10n.fieldInjuries,
              hintText: l10n.fieldNoneHint,
            ),
            maxLines: 3,
            minLines: 1,
          ),
          gap,
          Text(l10n.fieldGoals, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: ForgeTokens.space2),
          Wrap(
            spacing: ForgeTokens.space2,
            runSpacing: ForgeTokens.space2,
            children: [
              for (final g in athleteGoalKeys)
                FilterChip(
                  label: Text(goalLabel(l10n, g)),
                  selected: _goals.contains(g),
                  onSelected: (on) => setState(
                      () => on ? _goals.add(g) : _goals.remove(g)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
