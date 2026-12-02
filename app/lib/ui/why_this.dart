// "Why this?" notes: a small fold-out under a rule, saying in plain words
// why the app does it and where the rule comes from.
//
// Each note has two lines in the language files:
//   why.<topic>.text    the plain-language reason
//   why.<topic>.source  short citations, matching docs/evidence/sources.md
//
// Full references for every source are in docs/evidence/sources.md.

import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

class WhyThis extends StatelessWidget {
  const WhyThis(this.topic, {super.key});

  /// For example "bp_method" for why.bp_method.text and why.bp_method.source.
  final String topic;

  @override
  Widget build(BuildContext context) {
    final s = Lang.of(context);
    final theme = Theme.of(context);
    return Theme(
      // Remove the divider lines Flutter draws around an open ExpansionTile.
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: Key('why.$topic'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        dense: true,
        leading: Icon(Icons.help_outline, size: 20, color: theme.colorScheme.primary),
        title: Text(
          s.t('why.title'),
          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
        ),
        children: [
          Text(s.t('why.$topic.text')),
          const SizedBox(height: 6),
          Text(
            s.t('why.source', {'sources': s.t('why.$topic.source')}),
            style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
