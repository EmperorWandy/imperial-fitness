// The "Check blood pressure" screen.
//
// Page 1: how to prepare, then three readings, 1 minute apart.
// Page 2: the result (average of readings 2 and 3), MAP, the level and the
//         doctor message, with earlier checks underneath.
//
// Rules live in blood_pressure.dart; sources in docs/evidence/sources.md.

import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../ui/common.dart';
import 'blood_pressure.dart';
import 'bp_store.dart';
import 'bp_widgets.dart';

class BpCheckScreen extends StatefulWidget {
  const BpCheckScreen({super.key, required this.store, this.now});

  final BpStore store;

  /// Lets tests fix the date. Defaults to the current time.
  final DateTime Function()? now;

  @override
  State<BpCheckScreen> createState() => _BpCheckScreenState();
}

class _BpCheckScreenState extends State<BpCheckScreen> {
  final _entry = BpEntry();
  String? _error;

  BpCheck? _saved;
  DoctorAdvice _advice = DoctorAdvice.none;
  List<BpCheck> _earlier = const [];

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final err = _entry.validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final check = BpCheck(measuredAt: (widget.now ?? DateTime.now)(), readings: _entry.readings());
    final earlier = await widget.store.all();
    final advice = doctorAdvice(check, earlier);
    await widget.store.save(check);
    if (!mounted) return;
    setState(() {
      _saved = check;
      _advice = advice;
      _earlier = earlier.reversed.toList();
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('bp.title')), actions: const [LanguageButton()]),
      body: SafeArea(
        // A plain scroll view (not a lazy ListView) so every box exists at
        // once; the page is short.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _saved == null ? _form(s) : _result(s),
          ),
        ),
      ),
    );
  }

  List<Widget> _form(AppStrings s) {
    final theme = Theme.of(context);
    return [
      Text(s.t('bp.prep.title'), style: theme.textTheme.headlineSmall),
      const SizedBox(height: 12),
      const BpPrepList(),
      const Divider(height: 24),
      BpReadingsInput(entry: _entry, onChanged: () => setState(() => _error = null)),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            s.t(_error!),
            key: const Key('error'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      const SizedBox(height: 16),
      FilledButton(key: const Key('bp.save'), onPressed: _save, child: Text(s.t('bp.save'))),
    ];
  }

  List<Widget> _result(AppStrings s) {
    final theme = Theme.of(context);
    return [
      BpResultCard(check: _saved!, advice: _advice),
      Text(s.t('bp.history.title'), style: theme.textTheme.titleMedium),
      const SizedBox(height: 6),
      if (_earlier.isEmpty) Text(s.t('bp.history.none')),
      for (final c in _earlier.take(10))
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(s.t('bp.result.value', {'value': c.display})),
          subtitle: Text(formatDate(c.measuredAt)),
          trailing: RiskChip(
            label: s.t('bp.level.${c.level.name}'),
            colour: riskColour(bpRiskColourLevel(c.level)),
          ),
        ),
      const SizedBox(height: 12),
      Text(s.t('common.not_medical'), style: theme.textTheme.bodySmall),
      const SizedBox(height: 16),
      FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(s.t('bp.done'))),
    ];
  }
}
