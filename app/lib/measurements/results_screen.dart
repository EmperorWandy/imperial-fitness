// Shows the indicators worked out from a saved session.
//
// Order follows indicators.md "Display rules": waist and waist-to-height
// first, then waist-to-hip, body fat (labelled "Estimate" when it came from
// the tape), lean mass, BMI (always with a note), blood pressure, left/right
// balance and arm length. Every category has a plain sentence on what it
// means and what to do next.

import 'package:material_ui/material_ui.dart';

import '../heart/blood_pressure.dart';
import '../heart/bp_widgets.dart';
import '../l10n/strings.dart';
import '../ui/common.dart';
import 'field_def.dart';
import 'indicators.dart';
import 'results.dart';
import 'session.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.session,
    required this.fields,
    this.bpCheck,
    this.bpAdvice = DoctorAdvice.none,
  });

  final MeasurementSession session;
  final List<FieldDef> fields;

  /// The three-reading blood pressure check taken in this session, if any.
  final BpCheck? bpCheck;

  /// Doctor message for that check, worked out from earlier checks.
  final DoctorAdvice bpAdvice;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final MeasurementResults r = buildResults(widget.session, widget.fields);

  /// Body fat goal for the target weight line. Default values are a starting
  /// guess for the owner to confirm.
  late int _targetBf = widget.session.sex == Sex.male ? 18 : 25;

  bool get _inches => widget.session.showsInches;

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    final cards = <Widget>[];

    String level(RiskLevel l) => s.t('res.level.${l.name}');

    // 1. Waist.
    if (r.waistCm != null) {
      cards.add(_ResultCard(
        title: s.t('res.waist.title'),
        value: formatLength(r.waistCm!, inches: _inches),
        chip: level(r.waistRiskLevel!),
        colour: riskColour(r.waistRiskLevel!),
        lines: [s.t('res.waist.${r.waistRiskLevel!.name}')],
        highlight: true,
      ));
    }
    // 2. Waist-to-height.
    if (r.whtr != null) {
      cards.add(_ResultCard(
        title: s.t('res.whtr.title'),
        value: r.whtr!.toStringAsFixed(2),
        chip: level(r.whtrRisk!),
        colour: riskColour(r.whtrRisk!),
        lines: [s.t('res.whtr.${r.whtrRisk!.name}')],
        highlight: true,
      ));
    }
    // 3. Waist-to-hip.
    if (r.whr != null) {
      cards.add(_ResultCard(
        title: s.t('res.whr.title'),
        value: r.whr!.toStringAsFixed(2),
        chip: level(r.whrRisk!),
        colour: riskColour(r.whrRisk!),
        lines: [s.t('res.whr.${r.whrRisk!.name}')],
      ));
    }
    // 4. Body fat.
    if (r.bodyFatPercent != null) {
      cards.add(_ResultCard(
        title: s.t('res.bf.title'),
        value: '${r.bodyFatPercent!.toStringAsFixed(1)}%',
        chip: r.bodyFatIsEstimate ? s.t('res.bf.estimate_label') : null,
        colour: theme.colorScheme.outline,
        lines: [
          s.t(r.bodyFatIsEstimate ? 'res.bf.estimate_note' : 'res.bf.skinfold_note'),
          if (r.fatKg != null)
            s.t('res.bf.mass', {
              'fat': r.fatKg!.toStringAsFixed(1),
              'lean': r.leanKg!.toStringAsFixed(1),
            }),
        ],
      ));
    }
    // 5. FFMI and target weight.
    if (r.ffmi != null) {
      cards.add(_ResultCard(
        title: s.t('res.ffmi.title'),
        value: r.ffmi!.toStringAsFixed(1),
        lines: [s.t('res.ffmi.note', {'norm': r.ffmiNorm!.toStringAsFixed(1)})],
      ));
    }
    if (r.leanKg != null) {
      cards.add(_ResultCard(
        title: s.t('res.target.title'),
        value: '${targetWeightKg(r.leanKg!, _targetBf.toDouble()).toStringAsFixed(1)} kg',
        lines: [
          s.t('res.target.line', {
            'target': _targetBf,
            'weight': targetWeightKg(r.leanKg!, _targetBf.toDouble()).toStringAsFixed(1),
          }),
        ],
        extra: Row(children: [
          Text(s.t('res.target.pick')),
          const SizedBox(width: 12),
          DropdownButton<int>(
            value: _targetBf,
            items: [
              for (var p = 8; p <= 35; p++) DropdownMenuItem(value: p, child: Text('$p%')),
            ],
            onChanged: (v) => setState(() => _targetBf = v ?? _targetBf),
          ),
        ]),
      ));
    }
    // 6. BMI, never on its own.
    if (r.bmi != null) {
      cards.add(_ResultCard(
        title: s.t('res.bmi.title'),
        value: r.bmi!.toStringAsFixed(1),
        chip: level(r.bmiRisk!),
        colour: riskColour(r.bmiRisk!),
        lines: [s.t('res.bmi.${r.bmiCategory}'), s.t('res.bmi.note')],
      ));
    }
    // 7. Blood pressure: the full card when three readings were taken,
    // otherwise (older sessions) just the level.
    if (widget.bpCheck != null) {
      cards.add(BpResultCard(check: widget.bpCheck!, advice: widget.bpAdvice));
    } else if (r.bpLevel != null) {
      cards.add(_ResultCard(
        title: s.t('res.bp.title'),
        value: '${r.systolic}/${r.diastolic} mmHg',
        chip: s.t('bp.level.${r.bpLevel!.name}'),
        colour: riskColour(bpRiskColourLevel(r.bpLevel!)),
        lines: [s.t('bp.msg.${r.bpLevel!.name}')],
      ));
    }
    // 8. Left/right balance.
    if (r.sidesChecked > 0) {
      final flagged = r.sideFlags.isNotEmpty;
      cards.add(_ResultCard(
        title: s.t('res.sides.title'),
        chip: level(flagged ? RiskLevel.increased : RiskLevel.healthy),
        colour: riskColour(flagged ? RiskLevel.increased : RiskLevel.healthy),
        lines: flagged
            ? [
                for (final f in r.sideFlags)
                  s.t('res.sides.flag', {
                    'site': s.t('meas.field.${f.fieldId}.label'),
                    'diff': formatLength(f.differenceCm, inches: _inches),
                  }),
                s.t('res.sides.flag_note'),
              ]
            : [s.t('res.sides.ok')],
      ));
    }
    // 9. Ape index.
    if (r.apeIndexCm != null) {
      final a = r.apeIndexCm!;
      cards.add(_ResultCard(
        title: s.t('res.ape.title'),
        value: '${a >= 0 ? '+' : '-'}${formatLength(a.abs(), inches: _inches)}',
        lines: [s.t(a > 2 ? 'res.ape.long' : (a < -2 ? 'res.ape.short' : 'res.ape.even'))],
      ));
    }

    final next = widget.session.measuredAt.add(const Duration(days: 28));
    return Scaffold(
      appBar: AppBar(title: Text(s.t('res.title')), actions: const [LanguageButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.t('res.saved_on', {'date': formatDate(widget.session.measuredAt)}),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          ...cards,
          const SizedBox(height: 8),
          Text(s.t('res.next_date', {'date': formatDate(next)})),
          const SizedBox(height: 12),
          Text(s.t('common.not_medical'), style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.t('common.done')),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.title,
    this.value,
    this.chip,
    this.colour,
    this.lines = const [],
    this.extra,
    this.highlight = false,
  });

  final String title;
  final String? value;
  final String? chip;
  final Color? colour;
  final List<String> lines;
  final Widget? extra;

  /// Waist and waist-to-height get a stronger card so they stand out.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: highlight ? 2 : 0,
      // A neutral background so the coloured risk label is what stands out.
      color: highlight ? theme.colorScheme.surfaceContainerHighest : null,
      shape: highlight
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
            )
          : null,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              if (chip != null) RiskChip(label: chip!, colour: colour ?? theme.colorScheme.outline),
            ]),
            if (value != null) ...[
              const SizedBox(height: 4),
              Text(value!, style: theme.textTheme.headlineMedium),
            ],
            for (final line in lines)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(line)),
            if (extra != null) Padding(padding: const EdgeInsets.only(top: 6), child: extra!),
          ],
        ),
      ),
    );
  }
}
