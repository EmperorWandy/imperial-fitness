// Imperial Fitness app entry point.
//
// Features so far: logging body measurements, checking blood pressure and
// the 8-week Heart health plan. The home screen shows the last waist
// reading (the most useful number for fat loss), the last blood pressure,
// and a button for each feature.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'heart/blood_pressure.dart';
import 'heart/bp_check_screen.dart';
import 'heart/bp_store.dart';
import 'heart/heart_plan_screen.dart';
import 'l10n/strings.dart';
import 'measurements/field_def.dart';
import 'measurements/indicators.dart';
import 'measurements/log_measurements_screen.dart';
import 'measurements/session.dart';
import 'measurements/store.dart';
import 'ui/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final texts = await AppStrings.loadAll();
  final fields = await loadFieldDefs();
  // SQLite runs on the phone. The browser preview keeps data in memory.
  final MeasurementStore store =
      kIsWeb ? InMemoryMeasurementStore() : SqliteMeasurementStore();
  final BpStore bpStore = kIsWeb ? InMemoryBpStore() : SqliteBpStore();
  runApp(ImperialFitnessApp(
    language: LanguageController(texts),
    fields: fields,
    store: store,
    bpStore: bpStore,
  ));
}

class ImperialFitnessApp extends StatelessWidget {
  const ImperialFitnessApp({
    super.key,
    required this.language,
    required this.fields,
    required this.store,
    required this.bpStore,
  });

  final LanguageController language;
  final List<FieldDef> fields;
  final MeasurementStore store;
  final BpStore bpStore;

  @override
  Widget build(BuildContext context) {
    return Lang(
      controller: language,
      child: MaterialApp(
        title: 'Imperial Fitness',
        theme: buildTheme(),
        debugShowCheckedModeBanner: false,
        home: HomeScreen(fields: fields, store: store, bpStore: bpStore),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.fields,
    required this.store,
    required this.bpStore,
  });

  final List<FieldDef> fields;
  final MeasurementStore store;
  final BpStore bpStore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MeasurementSession? _latest;
  List<BpCheck> _bpChecks = const [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final latest = await widget.store.latest();
    final checks = await widget.bpStore.all();
    if (mounted) {
      setState(() {
        _latest = latest;
        _bpChecks = checks;
      });
    }
  }

  /// Doctor message for the most recent blood pressure check.
  DoctorAdvice get _lastAdvice {
    if (_bpChecks.isEmpty) return DoctorAdvice.none;
    final last = _bpChecks.last;
    return doctorAdvice(last, _bpChecks.sublist(0, _bpChecks.length - 1));
  }

  Future<void> _openBpCheck() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BpCheckScreen(store: widget.bpStore),
    ));
    _reload();
  }

  Future<void> _openPlan() async {
    // Prefer the pulse from the last blood pressure check, then the resting
    // heart rate from the last measurement session.
    final pulse = _bpChecks.isEmpty ? null : _bpChecks.last.pulse;
    final rhr = pulse ?? _latest?.value('resting_heart_rate');
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => HeartPlanScreen(
        ageYears: _latest?.ageYears,
        restingHr: rhr?.round(),
        lastAdvice: _lastAdvice,
      ),
    ));
  }

  Future<void> _openLog() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => LogMeasurementsScreen(
        fields: widget.fields,
        store: widget.store,
        bpStore: widget.bpStore,
        previous: _latest,
      ),
    ));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    final last = _latest;
    final waist = last?.value('waist');
    final whtr = waistToHeight(waistCm: waist, heightCm: last?.value('height'));

    return Scaffold(
      appBar: AppBar(title: Text(s.t('app.title')), actions: const [LanguageButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: waist == null
                  ? Text(s.t('home.no_data'))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('home.last_waist', {
                            'value': formatLength(waist, inches: last!.showsInches),
                          }),
                          style: theme.textTheme.titleLarge,
                        ),
                        if (whtr != null) ...[
                          const SizedBox(height: 6),
                          Row(children: [
                            Text(s.t('home.last_whtr', {'value': whtr.toStringAsFixed(2)})),
                            const SizedBox(width: 8),
                            RiskChip(
                              label: s.t('res.level.${waistToHeightRisk(whtr).name}'),
                              colour: riskColour(waistToHeightRisk(whtr)),
                            ),
                          ]),
                        ],
                        const SizedBox(height: 6),
                        Text(formatDate(last.measuredAt), style: theme.textTheme.bodySmall),
                      ],
                    ),
            ),
          ),
          if (_bpChecks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: Text(s.t('home.last_bp', {'value': _bpChecks.last.display})),
                subtitle: Text(formatDate(_bpChecks.last.measuredAt)),
                trailing: RiskChip(
                  label: s.t('bp.level.${_bpChecks.last.level.name}'),
                  colour: riskColour(bpRiskColourLevel(_bpChecks.last.level)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('log'),
            onPressed: _openLog,
            icon: const Icon(Icons.straighten),
            label: Text(s.t('home.log_button')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('bp'),
            onPressed: _openBpCheck,
            icon: const Icon(Icons.favorite_border),
            label: Text(s.t('home.bp_button')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('plan'),
            onPressed: _openPlan,
            icon: const Icon(Icons.directions_walk),
            label: Text(s.t('home.plan_button')),
          ),
        ],
      ),
    );
  }
}
