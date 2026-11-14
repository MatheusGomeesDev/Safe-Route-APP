class AppConstants {
  // Para emulador Android use: 'http://10.0.2.2:8080'
  // Para Web / Desktop / Dispositivo físico na mesma rede Wi-Fi use o IP da máquina ou localhost:
  static const String baseUrl = 'http://127.0.0.1:8080/api';

  // Chaves de SharedPreferences
  static const String keyToken = 'user_jwt_token';
  static const String keyIdUsuario = 'user_id';
  static const String keyNomeUsuario = 'user_name';
  static const String keyEmailUsuario = 'user_email';
  static const String keyPerfilUsuario = 'user_profile'; // TRIL, RESG, ADMN
  static const String keyIdiomaApp = 'app_locale'; // pt, en, es
  static const String keyTemaEscuro = 'app_dark_mode';

  // Enums / Status de Atividade
  static const String statusAtividadePrep = 'PREP';
  static const String statusAtividadeIncd = 'INCD';
  static const String statusAtividadeFina = 'FINA';

  // Enums / Status de Ocorrência
  static const String statusOcorrenciaAber = 'ABER';
  static const String statusOcorrenciaBusc = 'BUSC';
  static const String statusOcorrenciaLoca = 'LOCA';
  static const String statusOcorrenciaEnce = 'ENCE';

  // Enums / Status de Setor
  static const String statusSetorNaov = 'NAOV';
  static const String statusSetorBusc = 'BUSC';
  static const String statusSetorVeri = 'VERI';

  // Grid de Setores de Busca (ver core/utils/grid_math.dart)
  static const double gridZoomMinimo = 15.0;

  // Perfis
  static const String perfilTrilheiro = 'TRIL';
  static const String perfilResgate = 'RESG';
  static const String perfilAdmin = 'ADMN';
}
