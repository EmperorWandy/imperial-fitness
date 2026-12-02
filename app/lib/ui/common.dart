// Small shared pieces used by several screens.

import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../measurements/indicators.dart';

/// Brand colours, matching the logo (see assets/README.md).
const brandPurple = Color(0xFF4B2A7B); // Royal Purple
const brandGold = Color(0xFFD4A017); // Imperial Gold
const brandSeed = brandPurple;

ThemeData buildTheme() => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandSeed,
        primary: brandPurple,
        secondary: brandGold,
        onSecondary: const Color(0xFF2A1A00),
      ),
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );

/// The English / Pidgin switch shown in the top bar of every screen.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Lang.controllerOf(context);
    final t = controller.strings.t;
    return PopupMenuButton<String>(
      tooltip: t('common.language'),
      icon: const Icon(Icons.translate),
      initialValue: controller.language,
      onSelected: controller.setLanguage,
      itemBuilder: (_) => [
        for (final lang in supportedLanguages)
          PopupMenuItem(value: lang, child: Text(t('common.lang.$lang'))),
      ],
    );
  }
}

/// Formats a stored length (cm) in the unit the user picked.
String formatLength(double cm, {required bool inches}) =>
    inches ? '${(cm / 2.54).toStringAsFixed(1)} in' : '${cm.toStringAsFixed(1)} cm';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "2 Dec 2026". Kept simple so no extra date library is needed.
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Colour for each traffic-light level.
Color riskColour(RiskLevel level) {
  switch (level) {
    case RiskLevel.healthy:
      return const Color(0xFF2E7D32);
    case RiskLevel.increased:
      return const Color(0xFFB26A00);
    case RiskLevel.high:
      return const Color(0xFFC62828);
  }
}

/// A coloured label such as "Healthy" or "High risk".
class RiskChip extends StatelessWidget {
  const RiskChip({super.key, required this.label, required this.colour});

  final String label;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colour),
      ),
      child: Text(
        label,
        style: TextStyle(color: colour, fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }
}
