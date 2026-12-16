import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/l10n.dart';
import 'section_card.dart';

/// Standard loading / error rendering for an [AsyncValue].
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) => EmptyState(
          icon: Icons.error_outline,
          title: context.l10n.errorTitle,
          message: '$error',
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
