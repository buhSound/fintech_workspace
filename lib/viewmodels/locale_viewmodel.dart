import 'dart:ui';
import 'package:flutter/foundation.dart';

class LocaleViewModel extends ChangeNotifier{
  Locale _locale;
  LocaleViewModel() : _locale = _resolveInitialLocale();

  static Locale _resolveInitialLocale(){
    final deviceLang = PlatformDispatcher.instance.locale.languageCode;
    return deviceLang == 'en' ? const Locale('en') : const Locale('es');
  }

  Locale get locale => _locale;
  bool get isSpanish => locale.languageCode == 'es';

  void setLocale(Locale newLocale)
  {
    if (_locale.languageCode == newLocale.languageCode) return;
    _locale = newLocale;
    notifyListeners();
  }

  void toggleLocale(){
    _locale = isSpanish ? const Locale('en') : const Locale('es');
    notifyListeners();
  }
}