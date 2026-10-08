import 'package:flutter/material.dart';
import '../core/storage/local_storage_service.dart';

/// Idiomas suportados pelo app (RF — internacionalização PT/EN/ES).
/// `null` em [locale] significa "seguir o idioma do dispositivo".
class LocaleProvider extends ChangeNotifier {
  static const supportedLocales = [Locale('pt'), Locale('en'), Locale('es')];

  Locale? _locale;

  LocaleProvider() {
    final salvo = LocalStorageService.getIdioma();
    if (salvo != null && salvo.isNotEmpty) {
      _locale = Locale(salvo);
    }
  }

  Locale? get locale => _locale;

  Future<void> definirIdioma(Locale? novoLocale) async {
    _locale = novoLocale;
    notifyListeners();

    if (novoLocale == null) {
      await LocalStorageService.salvarIdioma('');
    } else {
      await LocalStorageService.salvarIdioma(novoLocale.languageCode);
    }
  }
}
