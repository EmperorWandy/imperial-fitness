// Tiny translation system.
//
// All screen text lives in assets/l10n/en.json (English) and
// assets/l10n/pcm.json (Nigerian Pidgin, language code "pcm"). Each line has
// a key such as "meas.field.waist.how". To change wording, edit the JSON
// file; no code change is needed. To add a language later, add another JSON
// file and list it in [supportedLanguages].
//
// We use our own loader rather than Flutter's built-in localisation because
// Flutter does not ship Pidgin, and plain JSON is easy to hand to a
// translator.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

const supportedLanguages = ['en', 'pcm'];

class AppStrings {
  AppStrings(this.language, this._text, this._fallback);

  final String language;
  final Map<String, String> _text;

  /// English, used when a key is missing from the chosen language.
  final Map<String, String> _fallback;

  /// Looks up [key] and fills in any {name} placeholders from [params].
  String t(String key, [Map<String, Object> params = const {}]) {
    var s = _text[key] ?? _fallback[key] ?? key;
    params.forEach((name, value) => s = s.replaceAll('{$name}', '$value'));
    return s;
  }

  bool has(String key) => _text.containsKey(key);

  static Map<String, String> parse(String jsonText) {
    final data = jsonDecode(jsonText) as Map<String, dynamic>;
    return data.map((k, v) => MapEntry(k, v as String));
  }

  static Future<Map<String, Map<String, String>>> loadAll() async {
    final all = <String, Map<String, String>>{};
    for (final lang in supportedLanguages) {
      all[lang] = parse(await rootBundle.loadString('assets/l10n/$lang.json'));
    }
    return all;
  }
}

/// Holds the current language and tells the screens when it changes.
class LanguageController extends ChangeNotifier {
  LanguageController(this._all, {String initial = 'en'}) : _language = initial;

  final Map<String, Map<String, String>> _all;
  String _language;

  String get language => _language;

  AppStrings get strings =>
      AppStrings(_language, _all[_language] ?? const {}, _all['en'] ?? const {});

  void setLanguage(String lang) {
    if (lang == _language || !_all.containsKey(lang)) return;
    _language = lang;
    notifyListeners();
  }
}

/// Makes the language available anywhere below it in the widget tree:
/// `Lang.of(context).t('meas.title')`.
class Lang extends InheritedNotifier<LanguageController> {
  const Lang({super.key, required LanguageController controller, required super.child})
      : super(notifier: controller);

  static AppStrings of(BuildContext context) =>
      controllerOf(context).strings;

  static LanguageController controllerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Lang>()!.notifier!;
}
