// Imperial Fitness app entry point.
//
// For now the app has one feature: logging body measurements. The home
// screen shows the last waist reading (the most useful number for fat
// loss) and a button to log a new set.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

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
  runApp(ImperialFitnessApp(
    language: LanguageController(texts),
    fields: fields,
    store: store,
  ));
}

class ImperialFitnessApp extends StatelessWidget {
  const ImperialFitnessApp({
    super.key,
    required this.language,
    required this.fields,
    required this.store,
  });

  final LanguageController language;
  final List<FieldDef> fields;
  final MeasurementStore store;

  @override
  Widget build(BuildContext context) {
    return Lang(
      controller: language,
      child: MaterialApp(
        title: 'Imperial Fitness',
        theme: buildTheme(),
        debugShowCheckedModeBanner: false,
        home: HomeScreen(fields: fields, store: store),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.fields, required this.store});

  final List<FieldDef> fields;
  final MeasurementStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MeasurementSession? _latest;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final latest = await widget.store.latest();
    if (mounted) setState(() => _latest = latest);
  }

  Future<void> _openLog() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => LogMeasurementsScreen(
        fields: widget.fields,
        store: widget.store,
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
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('log'),
            onPressed: _openLog,
            icon: const Icon(Icons.straighten),
            label: Text(s.t('home.log_button')),
          ),
        ],
      ),
    );
  }
}
