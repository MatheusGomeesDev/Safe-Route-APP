import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class LocalStorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> salvarSessao({
    required String token,
    required int idUsuario,
    required String nome,
    required String email,
    required String perfil,
  }) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyToken, token);
    await prefs.setInt(AppConstants.keyIdUsuario, idUsuario);
    await prefs.setString(AppConstants.keyNomeUsuario, nome);
    await prefs.setString(AppConstants.keyEmailUsuario, email);
    await prefs.setString(AppConstants.keyPerfilUsuario, perfil);
  }

  static String? getToken() {
    return _prefs?.getString(AppConstants.keyToken);
  }

  static int? getIdUsuario() {
    return _prefs?.getInt(AppConstants.keyIdUsuario);
  }

  static String? getNomeUsuario() {
    return _prefs?.getString(AppConstants.keyNomeUsuario);
  }

  static String? getEmailUsuario() {
    return _prefs?.getString(AppConstants.keyEmailUsuario);
  }

  static String? getPerfilUsuario() {
    return _prefs?.getString(AppConstants.keyPerfilUsuario);
  }

  static Future<void> salvarIdioma(String codigoIdioma) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyIdiomaApp, codigoIdioma);
  }

  static String? getIdioma() {
    return _prefs?.getString(AppConstants.keyIdiomaApp);
  }

  static Future<void> salvarTemaEscuro(bool ativo) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyTemaEscuro, ativo);
  }

  static bool getTemaEscuro() {
    return _prefs?.getBool(AppConstants.keyTemaEscuro) ?? false;
  }

  static bool get estaLogado {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  static bool get isEquipeResgate {
    final perfil = getPerfilUsuario();
    return perfil == AppConstants.perfilResgate || perfil == AppConstants.perfilAdmin;
  }

  static Future<void> limparSessao() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyIdUsuario);
    await prefs.remove(AppConstants.keyNomeUsuario);
    await prefs.remove(AppConstants.keyEmailUsuario);
    await prefs.remove(AppConstants.keyPerfilUsuario);
  }
}
