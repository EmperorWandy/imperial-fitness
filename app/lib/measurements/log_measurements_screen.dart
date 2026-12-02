// The "Log measurements" screen.
//
// It is generated from measurement_fields.json: one step per field, in the
// file's order, which is the order of measurement-protocol.md. Each step
// shows the "how to take it" text from the language files.
//
// Flow:
//   1. "Before you start": preparation checklist, sex, age, unit, callipers
//   2. One step per field (skinfolds only if the user has callipers). The
//      blood pressure step takes three readings at once, top and bottom
//      numbers together, and saves the average of readings 2 and 3.
//   3. A note about anything that could affect today's readings
//   4. Save on the phone, then open the results screen

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../heart/blood_pressure.dart';
import '../heart/bp_store.dart';
import '../heart/bp_widgets.dart';
import '../l10n/strings.dart';
import '../ui/common.dart';
import 'field_def.dart';
import 'indicators.dart';
import 'readings.dart';
import 'results_screen.dart';
import 'session.dart';
import 'store.dart';

class LogMeasurementsScreen extends StatefulWidget {
  const LogMeasurementsScreen({
    super.key,
    required this.fields,
    required this.store,
    required this.bpStore,
    this.previous,
    this.now,
  });

  final List<FieldDef> fields;
  final MeasurementStore store;

  /// Blood pressure checks are also saved here, so the "see a doctor" rule
  /// can compare with checks from the "Check blood pressure" screen.
  final BpStore bpStore;

  /// Last saved session, used to skip first-visit fields and prefill choices.
  final MeasurementSession? previous;

  /// Lets tests fix the date. Defaults to the current time.
  final DateTime Function()? now;

  @override
  State<LogMeasurementsScreen> createState() => _LogMeasurementsScreenState();
}

class _LogMeasurementsScreenState extends State<LogMeasurementsScreen> {
  // -1 = "Before you start", 0..steps-1 = a field, steps.length = note page.
  int _page = -1;
  List<FieldDef> _steps = const [];
  String? _error;

  // Choices from the first page.
  Sex _sex = Sex.male;
  final _ageCtrl = TextEditingController();
  String _unit = 'cm';
  bool _hasCallipers = false;

  final _noteCtrl = TextEditingController();

  /// Three text boxes (first, second, third reading) for every value key.
  final Map<String, List<TextEditingController>> _boxes = {};

  /// The blood pressure step's boxes (three readings, top and bottom).
  final _bp = BpEntry();

  @override
  void initState() {
    super.initState();
    final p = widget.previous;
    if (p != null) {
      _sex = p.sex;
      _unit = p.unitDisplay;
      _ageCtrl.text = '${p.ageYears}';
    }
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _noteCtrl.dispose();
    _bp.dispose();
    for (final list in _boxes.values) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  bool get _inches => _unit == 'in';

  List<TextEditingController> _boxesFor(String key) =>
      _boxes.putIfAbsent(key, () => List.generate(3, (_) => TextEditingController()));

  static double? _parse(String text) {
    final cleaned = text.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    final v = double.tryParse(cleaned);
    return (v == null || v <= 0) ? double.nan : v;
  }

  /// Readings typed for one key, converted to the storage unit.
  /// Returns null if any box holds something that is not a number.
  List<double>? _readings(FieldDef f, String key) {
    final boxes = _boxesFor(key);
    final count = f.takesTwoReadings ? 3 : 1;
    final out = <double>[];
    for (var i = 0; i < count; i++) {
      final v = _parse(boxes[i].text);
      if (v == null) continue;
      if (v.isNaN) return null;
      out.add(toStorage(v, isLength: f.isLength, inches: _inches));
    }
    return out;
  }

  /// Is a third tape reading needed for this key?
  bool _thirdNeeded(FieldDef f, String key) {
    if (!f.isLength) return false;
    final b = _boxesFor(key);
    final a = _parse(b[0].text), c = _parse(b[1].text);
    if (a == null || c == null || a.isNaN || c.isNaN) return false;
    return needsThirdReading(
      toStorage(a, isLength: true, inches: _inches),
      toStorage(c, isLength: true, inches: _inches),
    );
  }

  /// Checks the current step. Returns an error key, or null if it is fine.
  String? _validate(FieldDef f) {
    if (f.id == bpSystolicId) {
      if (_bp.isEmpty && f.optional) return null;
      return _bp.validate();
    }
    for (final key in f.valueKeys) {
      final r = _readings(f, key);
      if (r == null) return 'meas.not_number';
      if (r.isEmpty) {
        if (f.optional) continue;
        return 'meas.required';
      }
      if (f.takesTwoReadings && r.length < 2) return 'meas.required';
      if (_thirdNeeded(f, key) && r.length < 3) return 'meas.retake';
    }
    return null;
  }

  void _start() {
    final age = int.tryParse(_ageCtrl.text.trim());
    if (age == null || age < 16 || age > 99) {
      setState(() => _error = 'meas.intro.age_error');
      return;
    }
    setState(() {
      _error = null;
      _steps = stepsFor(
        widget.fields,
        FlowOptions(sex: _sex, hasCallipers: _hasCallipers, previous: widget.previous),
      );
      _page = 0;
    });
  }

  void _next({bool skipping = false}) {
    if (_page >= 0 && _page < _steps.length) {
      final f = _steps[_page];
      if (skipping) {
        if (f.id == bpSystolicId) _bp.clear();
        for (final key in f.valueKeys) {
          for (final c in _boxesFor(key)) {
            c.clear();
          }
        }
      } else {
        final err = _validate(f);
        if (err != null) {
          setState(() => _error = err);
          return;
        }
      }
    }
    setState(() {
      _error = null;
      _page++;
    });
  }

  void _back() {
    setState(() {
      _error = null;
      if (_page > -1) _page--;
    });
  }

  Future<void> _save() async {
    final session = MeasurementSession(
      measuredAt: (widget.now ?? DateTime.now)(),
      unitDisplay: _unit,
      sex: _sex,
      ageYears: int.parse(_ageCtrl.text.trim()),
      conditionsNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    BpCheck? bpCheck;
    for (final f in _steps) {
      if (f.id == bpSystolicId) {
        if (_bp.isEmpty) continue;
        bpCheck = BpCheck(measuredAt: session.measuredAt, readings: _bp.readings());
        session.values[bpSystolicId] = bpCheck.systolic;
        session.values[bpDiastolicId] = bpCheck.diastolic;
        continue;
      }
      for (final key in f.valueKeys) {
        final v = finalValue(_readings(f, key) ?? const []);
        if (v != null) session.values[key] = v;
      }
    }
    carryForwardFirstAssessment(widget.fields, session, widget.previous);
    await widget.store.save(session);
    var advice = DoctorAdvice.none;
    if (bpCheck != null) {
      advice = doctorAdvice(bpCheck, await widget.bpStore.all());
      await widget.bpStore.save(bpCheck);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ResultsScreen(
        session: session,
        fields: widget.fields,
        bpCheck: bpCheck,
        bpAdvice: advice,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final Widget body;
    if (_page < 0) {
      body = _intro(s);
    } else if (_page < _steps.length) {
      body = _fieldStep(s, _steps[_page]);
    } else {
      body = _notePage(s);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('meas.title')),
        actions: const [LanguageButton()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_page >= 0)
              LinearProgressIndicator(value: (_page + 1) / (_steps.length + 1)),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(_page),
                padding: const EdgeInsets.all(16),
                child: body,
              ),
            ),
            _bottomBar(s),
          ],
        ),
      ),
    );
  }

  // --- Page 1: before you start --------------------------------------------

  Widget _intro(AppStrings s) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('meas.intro.title'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (var i = 1; i <= 6; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(s.t('meas.intro.prep$i'))),
              ],
            ),
          ),
        const Divider(height: 32),
        Text(s.t('meas.intro.sex'), style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<Sex>(
          segments: [
            ButtonSegment(value: Sex.male, label: Text(s.t('meas.intro.male'))),
            ButtonSegment(value: Sex.female, label: Text(s.t('meas.intro.female'))),
          ],
          selected: {_sex},
          onSelectionChanged: (v) => setState(() => _sex = v.first),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('age'),
          controller: _ageCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: s.t('meas.intro.age')),
        ),
        const SizedBox(height: 16),
        Text(s.t('meas.intro.unit'), style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'cm', label: Text(s.t('meas.intro.cm'))),
            ButtonSegment(value: 'in', label: Text(s.t('meas.intro.in'))),
          ],
          selected: {_unit},
          onSelectionChanged: (v) => setState(() => _unit = v.first),
        ),
        const SizedBox(height: 16),
        Text(s.t('meas.intro.callipers'), style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(s.t('common.yes'))),
            ButtonSegment(value: false, label: Text(s.t('common.no'))),
          ],
          selected: {_hasCallipers},
          onSelectionChanged: (v) => setState(() => _hasCallipers = v.first),
        ),
        if (!_hasCallipers)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(s.t('meas.intro.callipers_hint'), style: theme.textTheme.bodySmall),
          ),
        if (_error != null) _errorText(s),
      ],
    );
  }

  // --- One step per measurement field --------------------------------------

  Widget _fieldStep(AppStrings s, FieldDef f) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${s.t('meas.step_of', {'n': _page + 1, 'total': _steps.length})}  ·  '
          '${s.t('meas.group.${f.group}')}',
          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 6),
        Text(s.t('meas.field.${f.id}.label'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.secondaryContainer,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.straighten),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('meas.how_title'), style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(s.t('meas.field.${f.id}.how'), key: const Key('how')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (f.optional)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(s.t('meas.optional'), style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 16),
        if (f.id == bpSystolicId) ...[
          const BpPrepList(),
          const SizedBox(height: 8),
          BpReadingsInput(entry: _bp, onChanged: () => setState(() => _error = null)),
        ] else
          for (final key in f.valueKeys) _sideInputs(s, f, key),
        if (_error != null) _errorText(s),
      ],
    );
  }

  String _unitText(FieldDef f) => f.isLength ? _unit : f.unit;

  Widget _sideInputs(AppStrings s, FieldDef f, String key) {
    final theme = Theme.of(context);
    final boxes = _boxesFor(key);
    String? sideLabel;
    if (f.sides == Sides.leftRight) {
      sideLabel = s.t(key.endsWith('.left') ? 'meas.left' : 'meas.right');
    } else if (f.sides == Sides.right) {
      sideLabel = s.t('meas.right_only');
    }

    Widget box(int i, String labelKey) => Expanded(
          child: TextField(
            key: Key('$key.$i'),
            controller: boxes[i],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: f.takesTwoReadings ? s.t(labelKey) : s.t('meas.field.${f.id}.label'),
              suffixText: _unitText(f),
            ),
          ),
        );

    final third = _thirdNeeded(f, key);
    final readings = _readings(f, key);
    final value = (readings != null && readings.length >= 2) ? finalValue(readings) : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sideLabel != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(sideLabel, style: theme.textTheme.titleMedium),
            ),
          Row(children: [
            box(0, 'meas.reading1'),
            if (f.takesTwoReadings) ...[const SizedBox(width: 12), box(1, 'meas.reading2')],
          ]),
          if (third) ...[
            const SizedBox(height: 8),
            Text(s.t('meas.retake'), style: TextStyle(color: riskColour(RiskLevel.increased))),
            const SizedBox(height: 8),
            Row(children: [box(2, 'meas.reading3'), const Spacer()]),
          ],
          if (value != null && (!third || readings!.length == 3))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                s.t('meas.average', {
                  'value': f.isLength
                      ? formatLength(value, inches: _inches)
                      : '${value.toStringAsFixed(1)} ${f.unit}',
                }),
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  // --- Last page: conditions note ------------------------------------------

  Widget _notePage(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('meas.note.title'), style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        TextField(
          key: const Key('note'),
          controller: _noteCtrl,
          maxLines: 4,
          decoration: InputDecoration(hintText: s.t('meas.note.hint')),
        ),
      ],
    );
  }

  Widget _errorText(AppStrings s) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          s.t(_error!),
          key: const Key('error'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );

  Widget _bottomBar(AppStrings s) {
    final onField = _page >= 0 && _page < _steps.length;
    final canSkip = onField && _steps[_page].optional;
    final onNote = _page == _steps.length && _page >= 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          if (_page >= 0) TextButton(onPressed: _back, child: Text(s.t('common.back'))),
          const SizedBox(width: 8),
          // Buttons sit on the right and shrink (text wraps) on narrow phones.
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canSkip)
                  TextButton(
                    key: const Key('skip'),
                    onPressed: () => _next(skipping: true),
                    child: Text(s.t('common.skip')),
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: FilledButton(
                    key: const Key('next'),
                    onPressed: _page < 0 ? _start : (onNote ? _save : _next),
                    child: Text(
                      s.t(_page < 0
                          ? 'meas.intro.start'
                          : (onNote ? 'meas.note.save' : 'common.next')),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
