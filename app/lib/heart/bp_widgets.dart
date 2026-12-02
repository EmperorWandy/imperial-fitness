// Pieces shared by the "Check blood pressure" screen and the blood pressure
// step of "Log measurements":
//
// * BpEntry: the nine text boxes (top, bottom and pulse for 3 readings)
// * BpReadingsInput: draws those boxes
// * BpResultCard: the result, MAP, level, doctor message and "Why this?"

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../ui/common.dart';
import '../ui/why_this.dart';
import 'blood_pressure.dart';

/// Holds what the user typed for one blood pressure check.
class BpEntry {
  final top = List.generate(readingsPerCheck, (_) => TextEditingController());
  final bottom = List.generate(readingsPerCheck, (_) => TextEditingController());
  final pulse = List.generate(readingsPerCheck, (_) => TextEditingController());

  Iterable<TextEditingController> get _all => [...top, ...bottom, ...pulse];

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }

  void clear() {
    for (final c in _all) {
      c.clear();
    }
  }

  /// True when nothing at all has been typed (so an optional step can be
  /// left empty).
  bool get isEmpty => _all.every((c) => c.text.trim().isEmpty);

  static int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  /// Checks the boxes. Returns an error key, or null when all is fine.
  String? validate() {
    for (var i = 0; i < readingsPerCheck; i++) {
      if (_int(top[i]) == null || _int(bottom[i]) == null) return 'bp.need_three';
    }
    for (final r in readings()) {
      final pulseOk = r.pulse == null || (r.pulse! >= 30 && r.pulse! <= 220);
      final ok =
          r.systolic >= 70 &&
          r.systolic <= 260 &&
          r.diastolic >= 40 &&
          r.diastolic <= 150 &&
          r.systolic > r.diastolic &&
          pulseOk;
      if (!ok) return 'bp.check_numbers';
    }
    return null;
  }

  /// The three readings. Call [validate] first.
  List<BpReading> readings() => [
    for (var i = 0; i < readingsPerCheck; i++)
      BpReading(_int(top[i]) ?? 0, _int(bottom[i]) ?? 0, _int(pulse[i])),
  ];
}

/// Three rows of boxes: top, bottom and pulse for each reading.
class BpReadingsInput extends StatelessWidget {
  const BpReadingsInput({super.key, required this.entry, this.onChanged});

  final BpEntry entry;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);

    Widget box(TextEditingController c, String keyName, String label) => Expanded(
      child: TextField(
        key: Key(keyName),
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => onChanged?.call(),
        decoration: InputDecoration(labelText: label),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < readingsPerCheck; i++) ...[
          Text(s.t('bp.reading_n', {'n': i + 1}), style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Row(
            children: [
              box(entry.top[i], 'bp.top.$i', s.t('bp.top')),
              const SizedBox(width: 8),
              box(entry.bottom[i], 'bp.bottom.$i', s.t('bp.bottom')),
              const SizedBox(width: 8),
              box(entry.pulse[i], 'bp.pulse.$i', s.t('bp.pulse')),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Text(s.t('bp.pulse_optional'), style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// The list of "Before you start" steps for a blood pressure check.
class BpPrepList extends StatelessWidget {
  const BpPrepList({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 1; i <= 5; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(s.t('bp.prep$i'))),
              ],
            ),
          ),
        const WhyThis('bp_method'),
      ],
    );
  }
}

/// Shows one check's result and what to do next.
class BpResultCard extends StatelessWidget {
  const BpResultCard({super.key, required this.check, required this.advice});

  final BpCheck check;
  final DoctorAdvice advice;

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    final level = check.level;
    final colour = riskColour(bpRiskColourLevel(level));
    return Card(
      key: const Key('bp.result'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.t('bp.result.title'), style: theme.textTheme.titleMedium)),
                RiskChip(label: s.t('bp.level.${level.name}'), colour: colour),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s.t('bp.result.value', {'value': check.display}),
              style: theme.textTheme.headlineMedium,
            ),
            Text(s.t('bp.result.from'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(s.t('bp.result.map', {'value': check.map.round()})),
            if (check.pulse != null) Text(s.t('bp.result.pulse', {'value': check.pulse!.round()})),
            const SizedBox(height: 8),
            Text(s.t('bp.msg.${level.name}')),
            if (advice != DoctorAdvice.none)
              Container(
                key: Key('bp.advice.${advice.name}'),
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colour.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colour),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.local_hospital_outlined, color: colour),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.t('bp.advice.${advice.name}'))),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            const WhyThis('bp_levels'),
            if (advice == DoctorAdvice.recheck || advice == DoctorAdvice.seeDoctor)
              const WhyThis('bp_doctor'),
            const WhyThis('map'),
            const WhyThis('bp_small_drop'),
          ],
        ),
      ),
    );
  }
}
