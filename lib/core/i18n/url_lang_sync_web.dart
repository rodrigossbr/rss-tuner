import 'package:web/web.dart' as web;

void syncBrowserUrlLang(String langCode) {
  try {
    final current = Uri.parse(web.window.location.href);
    if (!current.queryParameters.containsKey('lang')) {
      return;
    }
    final nextParams = Map<String, String>.from(current.queryParameters)
      ..['lang'] = langCode;
    final nextUri = current.replace(queryParameters: nextParams);
    web.window.history.replaceState(null, '', nextUri.toString());
  } catch (_) {
    // Ignore history API errors in restricted contexts.
  }
}
