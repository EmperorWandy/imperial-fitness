// The 8-week "Heart health" plan screen.
//
// Shows who the plan is for, the user's target heart rate for every week
// (worked out from their age and resting heart rate), what each session
// looks like, the in-workout checks and when to stop. If the last blood
// pressure check says to see a doctor, a warning sits at the top.
//
// Plan data: heart_plan.dart. Written version and sources:
// docs/programmes/heart-health-8-week.md and docs/evidence/sources.md.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../measurements/indicators.dart' show RiskLevel;
import '../ui/common.dart';
import '../ui/why_this.dart';
import 'blood_pressure.dart';
import 'heart_plan.dart';
import 'heart_rate.dart';

class HeartPlanScreen extends StatefulWidget {
  const HeartPlanScreen({
    super.key,
    this.ageYears,
    this.restingHr,
    this.lastAdvice = DoctorAdvice.none,
  });

  /// Filled in from the last measurement session, when there is one.
  final int? ageYears;
  final int? restingHr;

  /// Doctor message from the most recent blood pressure check.
  final DoctorAdvice lastAdvice;

  @override
  State<HeartPlanScreen> createState() => _HeartPlanScreenState();
}

class _HeartPlanScreenState extends State<HeartPlanScreen> {
  late final _ageCtrl = TextEditingController(text: widget.ageYears?.toString() ?? '');
  late final _rhrCtrl = TextEditingController(text: widget.restingHr?.toString() ?? '');

  @override
  void dispose() {
    _ageCtrl.dispose();
    _rhrCtrl.dispose();
    super.dispose();
  }

  int? get _age => int.tryParse(_ageCtrl.text.trim());
  int? get _rhr => int.tryParse(_rhrCtrl.text.trim());

  /// True when both numbers are typed and make sense.
  bool get _numbersOk {
    final a = _age, r = _rhr;
    return a != null && a >= 16 && a <= 99 && r != null && isUsableRestingHr(r);
  }

  bool get _numbersTyped => _ageCtrl.text.trim().isNotEmpty && _rhrCtrl.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    final warningKey = switch (widget.lastAdvice) {
      DoctorAdvice.seeDoctor => 'plan.bp_warning.seeDoctor',
      DoctorAdvice.seeDoctorSoon => 'plan.bp_warning.seeDoctorSoon',
      DoctorAdvice.doctorBeforeExercise => 'plan.bp_warning.doctorBeforeExercise',
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(s.t('plan.title')), actions: const [LanguageButton()]),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (warningKey != null) _warning(s.t(warningKey)),
            Text(s.t('plan.intro')),
            const SizedBox(height: 8),
            Text(s.t('plan.who'), style: theme.textTheme.bodySmall),
            const WhyThis('plan'),
            const WhyThis('plan_dose'),
            const Divider(height: 24),

            // Your numbers.
            Text(s.t('plan.your_numbers'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _numberBox(_ageCtrl, 'plan.age', s.t('plan.age'))),
                const SizedBox(width: 12),
                Expanded(child: _numberBox(_rhrCtrl, 'plan.rhr', s.t('plan.rhr'))),
              ],
            ),
            const SizedBox(height: 6),
            Text(s.t('plan.rhr_hint'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            if (_numbersOk)
              Text(
                s.t('plan.max_hr', {'value': tanakaMaxHeartRate(_age!).round()}),
                key: const Key('plan.max_hr'),
              )
            else
              Text(
                s.t(_numbersTyped ? 'plan.bad_numbers' : 'plan.enter_numbers'),
                style: theme.textTheme.bodySmall,
              ),
            const WhyThis('hr_zone'),
            const Divider(height: 24),

            // Week 0 and weeks 1 to 8.
            Text(s.t('plan.week0')),
            const SizedBox(height: 8),
            for (final w in heartHealthPlan) _weekCard(s, w),
            const SizedBox(height: 8),

            // Every session.
            Text(s.t('plan.session.title'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(s.t('plan.session.warmup')),
            const SizedBox(height: 6),
            Text(s.t('plan.session.main')),
            const SizedBox(height: 6),
            Text(s.t('plan.session.cooldown')),
            const SizedBox(height: 6),
            Text(s.t('plan.session.music')),
            const WhyThis('moves'),
            const Divider(height: 24),

            // Checks during the workout.
            Text(s.t('plan.checks.title'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            for (final k in ['plan.checks.hr', 'plan.checks.rpe', 'plan.checks.talk'])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.t(k))),
                  ],
                ),
              ),
            const WhyThis('effort'),
            const SizedBox(height: 8),
            _warning('${s.t('plan.stop.title')}: ${s.t('plan.stop.list')}'),
            const SizedBox(height: 12),
            Text(s.t('common.not_medical'), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _numberBox(TextEditingController c, String key, String label) => TextField(
    key: Key(key),
    controller: c,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(labelText: label),
  );

  Widget _warning(String text) {
    final colour = riskColour(RiskLevel.high);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colour),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: colour),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _weekCard(AppStrings s, PlanWeek w) {
    final theme = Theme.of(context);
    final minutes = w.minMinutes == w.maxMinutes
        ? s.t('plan.week.minutes', {'minutes': w.maxMinutes})
        : s.t('plan.week.minutes_range', {'min': w.minMinutes, 'max': w.maxMinutes});
    final rpe = w.rpeLow == w.rpeHigh ? '${w.rpeLow}' : '${w.rpeLow}-${w.rpeHigh}';
    final zone = _numbersOk ? w.zoneFor(ageYears: _age!, restingHr: _rhr!) : null;
    return Card(
      key: Key('plan.week.${w.week}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('plan.week_title', {'n': w.week}),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  s.t('plan.phase.${w.phase.name}'),
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(minutes),
            Text(s.t('plan.week.hrr', {'low': w.lowPercent, 'high': w.highPercent})),
            if (zone != null)
              Text(
                s.t('plan.week.zone', {'low': zone.low, 'high': zone.high}),
                key: Key('plan.zone.${w.week}'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            Text(s.t('plan.week.rpe', {'rpe': rpe})),
          ],
        ),
      ),
    );
  }
}
