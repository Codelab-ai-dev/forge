import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/forge_tokens.dart';

/// Rebuilds every half second with the current instant.
class TickerBuilder extends StatefulWidget {
  const TickerBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<TickerBuilder> createState() => _TickerBuilderState();
}

class _TickerBuilderState extends State<TickerBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(milliseconds: 500), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, DateTime.now().toUtc());
}

/// Vibration and sound when a timer reaches a boundary while the app is open.
/// With the screen off, the scheduled notification takes over.
Future<void> timerCue() async {
  await HapticFeedback.vibrate();
  await SystemSound.play(SystemSoundType.alert);
}

/// Large monospaced clock text.
class ClockText extends StatelessWidget {
  const ClockText(this.text, {super.key, this.size = 64, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
    );
  }
}

/// − value + control. Tapping the value opens a dialog to type it.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.step,
    required this.onChanged,
    this.decimals = 0,
    this.min = 0,
  });

  final String label;
  final num value;
  final num step;
  final int decimals;
  final num min;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = context.number(value, decimals: decimals);
    return Column(
      children: [
        Text(label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: ForgeTokens.space1),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              tooltip: '− ${context.number(step, decimals: decimals)}',
              onPressed:
                  value - step >= min ? () => onChanged(value - step) : null,
              icon: const Icon(Icons.remove),
            ),
            Semantics(
              button: true,
              label: '$label: $text',
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
                onTap: () => _edit(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      minWidth: 72, minHeight: ForgeTokens.minTouchTarget),
                  child: Center(
                    child: Text(
                      text,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: '+ ${context.number(step, decimals: decimals)}',
              onPressed: () => onChanged(value + step),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context) async {
    final controller = TextEditingController(
        text: context.number(value, decimals: decimals));
    final l10n = context.l10n;
    final result = await showDialog<num>(
      context: context,
      builder: (context) {
        void submit() {
          final parsed =
              num.tryParse(controller.text.trim().replaceAll(',', '.'));
          if (parsed != null && parsed >= min) Navigator.pop(context, parsed);
        }

        return AlertDialog(
          title: Text(label),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType:
                TextInputType.numberWithOptions(decimal: decimals > 0),
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.actionCancel)),
            FilledButton(onPressed: submit, child: Text(l10n.actionSave)),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null) onChanged(result);
  }
}
