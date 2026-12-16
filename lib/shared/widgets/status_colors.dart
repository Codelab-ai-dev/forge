import 'package:flutter/material.dart';

import '../../app/theme/forge_tokens.dart';
import '../models/enums.dart';

Color scheduledStatusColor(BuildContext context, ScheduledStatus status) {
  final scheme = Theme.of(context).colorScheme;
  final forge = ForgeColors.of(context);
  return switch (status) {
    ScheduledStatus.completed => scheme.primary,
    ScheduledStatus.inProgress => forge.warning,
    ScheduledStatus.partial => forge.warning,
    ScheduledStatus.skipped => scheme.error,
    ScheduledStatus.scheduled => forge.textSecondary,
  };
}

IconData sessionTypeIcon(SessionType type) => switch (type) {
      SessionType.strength => Icons.fitness_center,
      SessionType.mobility => Icons.self_improvement,
      SessionType.conditioning => Icons.directions_run,
      SessionType.soccer => Icons.sports_soccer,
      SessionType.rest => Icons.bedtime_outlined,
    };
