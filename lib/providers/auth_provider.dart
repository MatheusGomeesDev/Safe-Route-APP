import 'package:flutter/material.dart';
import '../core/database/app_database.dart';
import '../core/network/api_client.dart';
import '../core/services/sync_service.dart';
import '../core/storage/local_storage_service.dart';
import '../l10n/app_localizations.dart';
import '../models/usuario_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _carregando = false;
  String? _erro;
  UsuarioModel? _usuarioLogado;

  bool get carregando => _carregando;
  String? get erro => _erro;
  UsuarioModel? get usuarioLogado => _usuarioLogado;
  bool get estaAutenticado => LocalStorageService.estaLogado;

  Future<void> carregarSessao() async {
    if (LocalStorageService.estaLogado) {
      _usuarioLogado = UsuarioModel(
        idUsuario: LocalStorageService.getIdUsuario() ?? 0,
        nome: LocalStorageService.getNomeUsuario() ?? '',
        emailLogin: LocalStorageService.getEmailUsuario() ?? '',
        perfil: LocalStorageService.getPerfilUsuario(),
      );
      notifyListeners();
    }
  }

  Future<bool> login(String email, String senha, AppLocalizations l10n) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/auth/login',
      body: {
        'emailLogin': email.trim(),
        'senha': senha,
      },
    );

    _carregando = false;
    if (response.sucesso && response.dados != null) {
      final data = response.dados as Map<String, dynamic>;
      await LocalStorageService.salvarSessao(
        token: data['token'] ?? '',
        idUsuario: data['idUsuario'] ?? 0,
        nome: data['nome'] ?? '',
        email: data['emailLogin'] ?? '',
        perfil: data['perfil'] ?? 'TRIL',
      );

      _usuarioLogado = UsuarioModel(
        idUsuario: data['idUsuario'] ?? 0,
        nome: data['nome'] ?? '',
        emailLogin: data['emailLogin'] ?? '',
        perfil: data['perfil'],
      );

      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorLoggingIn;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String senha,
    String? cidade,
    String? estado,
    String? endereco,
    required AppLocalizations l10n,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    final response = await ApiClient.post(
      '/auth/cadastro',
      body: {
        'nome': nome.trim(),
        'emailLogin': email.trim(),
        'senha': senha,
        'cidade': cidade,
        'estado': estado,
        'endereco': endereco,
      },
    );

    _carregando = false;
    if (response.sucesso) {
      notifyListeners();
      return true;
    } else {
      _erro = response.mensagemErro ?? l10n.errorRegisteringUser;
      notifyListeners();
      return false;
    }
  }

  /// Busca os dados completos do usuário logado (cidade/estado/endereço), que o
  /// login não retorna — usado pela aba "Você".
  Future<void> carregarPerfilCompleto() async {
    final response = await ApiClient.get('/usuarios/me');
    if (response.sucesso && response.dados != null) {
      _usuarioLogado = UsuarioModel.fromJson(response.dados);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await SyncService.instance.sincronizarDadosPendentes();
    await AppDatabase.instance.limparBanco();
    await LocalStorageService.limparSessao();
    _usuarioLogado = null;
    notifyListeners();
  }
}
