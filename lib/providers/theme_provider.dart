import 'package:flutter/material.dart';
import '../core/storage/local_storage_service.dart';

/// Preferência de tema claro/escuro do usuário, persistida localmente.
class ThemeProvider extends ChangeNotifier {
  bool _modoEscuro;

  ThemeProvider() : _modoEscuro = LocalStorageService.getTemaEscuro();

  bool get modoEscuro => _modoEscuro;

  ThemeMode get themeMode => _modoEscuro ? ThemeMode.dark : ThemeMode.light;

  Future<void> alternarModoEscuro(bool ativo) async {
    _modoEscuro = ativo;
    notifyListeners();
    await LocalStorageService.salvarTemaEscuro(ativo);
  }
}
