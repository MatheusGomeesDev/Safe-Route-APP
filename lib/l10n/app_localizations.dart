import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('pt'),
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'SafeRoute'**
  String get appTitle;

  /// No description provided for @navInicio.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navInicio;

  /// No description provided for @navMapas.
  ///
  /// In pt, this message translates to:
  /// **'Mapas'**
  String get navMapas;

  /// No description provided for @navGravar.
  ///
  /// In pt, this message translates to:
  /// **'Gravar'**
  String get navGravar;

  /// No description provided for @navGrupos.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get navGrupos;

  /// No description provided for @navVoce.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get navVoce;

  /// No description provided for @cancelButton.
  ///
  /// In pt, this message translates to:
  /// **'CANCELAR'**
  String get cancelButton;

  /// No description provided for @confirmButton.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR'**
  String get confirmButton;

  /// No description provided for @okButton.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @saveButton.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get saveButton;

  /// No description provided for @createButton.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR'**
  String get createButton;

  /// No description provided for @retryButton.
  ///
  /// In pt, this message translates to:
  /// **'Tentar Novamente'**
  String get retryButton;

  /// No description provided for @notInformed.
  ///
  /// In pt, this message translates to:
  /// **'Não informado'**
  String get notInformed;

  /// No description provided for @anonymousFallback.
  ///
  /// In pt, this message translates to:
  /// **'Anônimo'**
  String get anonymousFallback;

  /// No description provided for @loginTagline.
  ///
  /// In pt, this message translates to:
  /// **'Segurança e suporte para trilhas em áreas remotas'**
  String get loginTagline;

  /// No description provided for @emailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @emailRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o seu e-mail'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In pt, this message translates to:
  /// **'E-mail inválido'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get passwordLabel;

  /// No description provided for @passwordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe a sua senha'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter pelo menos 6 caracteres'**
  String get passwordMinLength;

  /// No description provided for @loginButton.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR'**
  String get loginButton;

  /// No description provided for @createAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR NOVA CONTA'**
  String get createAccountButton;

  /// No description provided for @createAccountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar Conta'**
  String get createAccountTitle;

  /// No description provided for @cadastroIntro.
  ///
  /// In pt, this message translates to:
  /// **'Preencha seus dados para ter mais segurança durante suas aventuras.'**
  String get cadastroIntro;

  /// No description provided for @fullNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome Completo *'**
  String get fullNameLabel;

  /// No description provided for @fullNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu nome'**
  String get fullNameRequired;

  /// No description provided for @loginEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail de Login *'**
  String get loginEmailLabel;

  /// No description provided for @passwordMinLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha * (mínimo 6 caracteres)'**
  String get passwordMinLabel;

  /// No description provided for @passwordMinCharsError.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de 6 caracteres'**
  String get passwordMinCharsError;

  /// No description provided for @cityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get cityLabel;

  /// No description provided for @stateLabel.
  ///
  /// In pt, this message translates to:
  /// **'UF'**
  String get stateLabel;

  /// No description provided for @addressLabel.
  ///
  /// In pt, this message translates to:
  /// **'Endereço Residencial (Protegido)'**
  String get addressLabel;

  /// No description provided for @addressHelper.
  ///
  /// In pt, this message translates to:
  /// **'Apenas equipes de socorro em resgate ativo têm acesso'**
  String get addressHelper;

  /// No description provided for @registerButton.
  ///
  /// In pt, this message translates to:
  /// **'CADASTRAR'**
  String get registerButton;

  /// No description provided for @accountCreatedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada com sucesso! Faça login para continuar.'**
  String get accountCreatedSuccess;

  /// No description provided for @sosConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acionar SOS?'**
  String get sosConfirmTitle;

  /// No description provided for @sosConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Suas coordenadas GPS atuais serão capturadas e enviadas imediatamente para a central de busca e salvamento.\n\nSe você estiver sem internet, o alerta será gravado como pendente e enviado na primeira reconexão.'**
  String get sosConfirmBody;

  /// No description provided for @confirmSosButton.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR SOS'**
  String get confirmSosButton;

  /// No description provided for @alertSavedLocallyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Alerta Gravado Localmente'**
  String get alertSavedLocallyTitle;

  /// No description provided for @sosSentTitle.
  ///
  /// In pt, this message translates to:
  /// **'SOS Enviado!'**
  String get sosSentTitle;

  /// No description provided for @greeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {nome}'**
  String greeting(String nome);

  /// No description provided for @readyForAdventure.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para a próxima aventura?'**
  String get readyForAdventure;

  /// No description provided for @trailInProgress.
  ///
  /// In pt, this message translates to:
  /// **'TRILHA EM ANDAMENTO'**
  String get trailInProgress;

  /// No description provided for @activityPrepared.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE PREPARADA'**
  String get activityPrepared;

  /// No description provided for @participantsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} participante} other{{count} participantes}}'**
  String participantsCount(int count);

  /// No description provided for @forecastLabel.
  ///
  /// In pt, this message translates to:
  /// **'Previsão: {time}'**
  String forecastLabel(String time);

  /// No description provided for @startTrailButton.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR TRILHA'**
  String get startTrailButton;

  /// No description provided for @viewMapButton.
  ///
  /// In pt, this message translates to:
  /// **'VER MAPA'**
  String get viewMapButton;

  /// No description provided for @noActivityInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade em andamento'**
  String get noActivityInProgress;

  /// No description provided for @prepareTrailHint.
  ///
  /// In pt, this message translates to:
  /// **'Prepare sua trilha na aba Gravar antes de sair, para garantir que os dados essenciais e contatos fiquem salvos.'**
  String get prepareTrailHint;

  /// No description provided for @prepareNewActivityButton.
  ///
  /// In pt, this message translates to:
  /// **'PREPARAR NOVA ATIVIDADE'**
  String get prepareNewActivityButton;

  /// No description provided for @quickAccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesso Rápido'**
  String get quickAccessTitle;

  /// No description provided for @emergencyContactsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contatos de Emergência'**
  String get emergencyContactsTitle;

  /// No description provided for @emergencyContactsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Até 3 contatos acionados em caso de SOS'**
  String get emergencyContactsSubtitle;

  /// No description provided for @historyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de Atividades'**
  String get historyTitle;

  /// No description provided for @noFinishedActivities.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade finalizada ainda.'**
  String get noFinishedActivities;

  /// No description provided for @historyDateStatus.
  ///
  /// In pt, this message translates to:
  /// **'Data: {date} - {status}'**
  String historyDateStatus(String date, String status);

  /// No description provided for @sosConfirmBody2.
  ///
  /// In pt, this message translates to:
  /// **'Suas coordenadas GPS atuais serão confirmadas e enviadas para a central de resgate.\n\nSem internet, o alerta fica como pendente e é sincronizado automaticamente assim que a conexão voltar.'**
  String get sosConfirmBody2;

  /// No description provided for @sosTriggeredFallback.
  ///
  /// In pt, this message translates to:
  /// **'SOS acionado.'**
  String get sosTriggeredFallback;

  /// No description provided for @finishActivityTitle.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar Atividade?'**
  String get finishActivityTitle;

  /// No description provided for @finishActivityBody.
  ///
  /// In pt, this message translates to:
  /// **'Deseja concluir a gravação do seu percurso? A atividade será finalizada.'**
  String get finishActivityBody;

  /// No description provided for @continueTrailButton.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR NA TRILHA'**
  String get continueTrailButton;

  /// No description provided for @finishButton.
  ///
  /// In pt, this message translates to:
  /// **'FINALIZAR'**
  String get finishButton;

  /// No description provided for @readyToRecordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para gravar sua trilha?'**
  String get readyToRecordTitle;

  /// No description provided for @readyToRecordBody.
  ///
  /// In pt, this message translates to:
  /// **'Prepare os dados do percurso para que eles fiquem salvos mesmo sem internet, com os contatos de emergência prontos para acionamento.'**
  String get readyToRecordBody;

  /// No description provided for @prepareTrailButton.
  ///
  /// In pt, this message translates to:
  /// **'PREPARAR TRILHA'**
  String get prepareTrailButton;

  /// No description provided for @startLabel.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR'**
  String get startLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Distância'**
  String get distanceLabel;

  /// No description provided for @timeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get timeLabel;

  /// No description provided for @addCollabPointTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Ponto Colaborativo'**
  String get addCollabPointTooltip;

  /// No description provided for @createSearchGroupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar Grupo de Busca'**
  String get createSearchGroupTitle;

  /// No description provided for @teamIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Identificação da equipe'**
  String get teamIdLabel;

  /// No description provided for @teamIdHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Equipe SAR Alpha'**
  String get teamIdHint;

  /// No description provided for @requestsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Solicitações — {team}'**
  String requestsTitle(String team);

  /// No description provided for @noPendingRequests.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma solicitação pendente.'**
  String get noPendingRequests;

  /// No description provided for @defaultUserLabel.
  ///
  /// In pt, this message translates to:
  /// **'Usuário'**
  String get defaultUserLabel;

  /// No description provided for @groupsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get groupsTitle;

  /// No description provided for @createGroupButton.
  ///
  /// In pt, this message translates to:
  /// **'Criar Grupo'**
  String get createGroupButton;

  /// No description provided for @myTeamLabel.
  ///
  /// In pt, this message translates to:
  /// **'Minha equipe: {team}'**
  String myTeamLabel(String team);

  /// No description provided for @approvedMembersCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} membro aprovado} other{{count} membros aprovados}}'**
  String approvedMembersCount(int count);

  /// No description provided for @activeOccurrencesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ocorrências Ativas'**
  String get activeOccurrencesTitle;

  /// No description provided for @noActiveOccurrences.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma ocorrência ativa no momento.'**
  String get noActiveOccurrences;

  /// No description provided for @allAreasSafe.
  ///
  /// In pt, this message translates to:
  /// **'Todas as áreas e trilhas estão seguras.'**
  String get allAreasSafe;

  /// No description provided for @searchTeamsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Equipes de Busca'**
  String get searchTeamsTitle;

  /// No description provided for @noSearchTeamsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum grupo de busca criado ainda.'**
  String get noSearchTeamsYet;

  /// No description provided for @occurrenceNumber.
  ///
  /// In pt, this message translates to:
  /// **'Ocorrência #{id}'**
  String occurrenceNumber(int id);

  /// No description provided for @victimLabel.
  ///
  /// In pt, this message translates to:
  /// **'Vítima: {name}'**
  String victimLabel(String name);

  /// No description provided for @locationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Local: {place}'**
  String locationLabel(String place);

  /// No description provided for @remoteRegionFallback.
  ///
  /// In pt, this message translates to:
  /// **'Região remota'**
  String get remoteRegionFallback;

  /// No description provided for @viewTacticalMapButton.
  ///
  /// In pt, this message translates to:
  /// **'VER MAPA TÁTICO'**
  String get viewTacticalMapButton;

  /// No description provided for @membersCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} membro} other{{count} membros}}'**
  String membersCount(int count);

  /// No description provided for @leaderSuffix.
  ///
  /// In pt, this message translates to:
  /// **' · Líder: {name}'**
  String leaderSuffix(String name);

  /// No description provided for @myTeamChip.
  ///
  /// In pt, this message translates to:
  /// **'Minha equipe'**
  String get myTeamChip;

  /// No description provided for @pendingLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get pendingLabel;

  /// No description provided for @requestButton.
  ///
  /// In pt, this message translates to:
  /// **'Solicitar'**
  String get requestButton;

  /// No description provided for @pointTypeAguaShort.
  ///
  /// In pt, this message translates to:
  /// **'Água'**
  String get pointTypeAguaShort;

  /// No description provided for @pointTypeCachShort.
  ///
  /// In pt, this message translates to:
  /// **'Cachoeira'**
  String get pointTypeCachShort;

  /// No description provided for @pointTypeAbrgShort.
  ///
  /// In pt, this message translates to:
  /// **'Abrigo'**
  String get pointTypeAbrgShort;

  /// No description provided for @pointTypePergShort.
  ///
  /// In pt, this message translates to:
  /// **'Perigo'**
  String get pointTypePergShort;

  /// No description provided for @pointTypeDesmShort.
  ///
  /// In pt, this message translates to:
  /// **'Deslizamento'**
  String get pointTypeDesmShort;

  /// No description provided for @pointTypeBloqShort.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio'**
  String get pointTypeBloqShort;

  /// No description provided for @pointTypeAltcShort.
  ///
  /// In pt, this message translates to:
  /// **'Alt. de Caminho'**
  String get pointTypeAltcShort;

  /// No description provided for @pointTypeAguaFull.
  ///
  /// In pt, this message translates to:
  /// **'Fonte de Água'**
  String get pointTypeAguaFull;

  /// No description provided for @pointTypeCachFull.
  ///
  /// In pt, this message translates to:
  /// **'Cachoeira'**
  String get pointTypeCachFull;

  /// No description provided for @pointTypeAbrgFull.
  ///
  /// In pt, this message translates to:
  /// **'Abrigo'**
  String get pointTypeAbrgFull;

  /// No description provided for @pointTypePergFull.
  ///
  /// In pt, this message translates to:
  /// **'Perigo na Trilha'**
  String get pointTypePergFull;

  /// No description provided for @pointTypeDesmFull.
  ///
  /// In pt, this message translates to:
  /// **'Desmoronamento'**
  String get pointTypeDesmFull;

  /// No description provided for @pointTypeBloqFull.
  ///
  /// In pt, this message translates to:
  /// **'Passagem Bloqueada'**
  String get pointTypeBloqFull;

  /// No description provided for @pointTypeAltcFull.
  ///
  /// In pt, this message translates to:
  /// **'Alteração do Caminho'**
  String get pointTypeAltcFull;

  /// No description provided for @mapTrailPointsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de interesse na trilha'**
  String get mapTrailPointsLabel;

  /// No description provided for @viewListTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Ver em lista'**
  String get viewListTooltip;

  /// No description provided for @registeredByLabel.
  ///
  /// In pt, this message translates to:
  /// **'Registrado por: {name}'**
  String registeredByLabel(String name);

  /// No description provided for @profileRescueTeam.
  ///
  /// In pt, this message translates to:
  /// **'Equipe de Resgate'**
  String get profileRescueTeam;

  /// No description provided for @profileAdmin.
  ///
  /// In pt, this message translates to:
  /// **'Administrador'**
  String get profileAdmin;

  /// No description provided for @profileTrilheiro.
  ///
  /// In pt, this message translates to:
  /// **'Trilheiro'**
  String get profileTrilheiro;

  /// No description provided for @completedTrailsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Trilhas concluídas'**
  String get completedTrailsLabel;

  /// No description provided for @inHistoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'No histórico'**
  String get inHistoryLabel;

  /// No description provided for @myDataTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meus Dados'**
  String get myDataTitle;

  /// No description provided for @loginEmailTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail de login'**
  String get loginEmailTileLabel;

  /// No description provided for @cityTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get cityTileLabel;

  /// No description provided for @stateTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'Estado'**
  String get stateTileLabel;

  /// No description provided for @addressProtectedTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'Endereço (protegido)'**
  String get addressProtectedTileLabel;

  /// No description provided for @emergencyContactsSubtitle2.
  ///
  /// In pt, this message translates to:
  /// **'Até 3 contatos para acionamento em caso de SOS'**
  String get emergencyContactsSubtitle2;

  /// No description provided for @logoutButton.
  ///
  /// In pt, this message translates to:
  /// **'SAIR DA CONTA'**
  String get logoutButton;

  /// No description provided for @darkModeTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modo escuro'**
  String get darkModeTileLabel;

  /// No description provided for @darkModeEnabledLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ativado'**
  String get darkModeEnabledLabel;

  /// No description provided for @darkModeDisabledLabel.
  ///
  /// In pt, this message translates to:
  /// **'Desativado'**
  String get darkModeDisabledLabel;

  /// No description provided for @languageTileLabel.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageTileLabel;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Idioma'**
  String get selectLanguageTitle;

  /// No description provided for @languagePortuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In pt, this message translates to:
  /// **'Espanhol'**
  String get languageSpanish;

  /// No description provided for @quickSettingsTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Acessibilidade: idioma e tema'**
  String get quickSettingsTooltip;

  /// No description provided for @quickSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idioma e tema'**
  String get quickSettingsTitle;

  /// No description provided for @occurrenceDetailsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes da Ocorrência'**
  String get occurrenceDetailsTitle;

  /// No description provided for @loadErrorFallback.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os dados da ocorrência #{id}'**
  String loadErrorFallback(int id);

  /// No description provided for @sectorAlreadySearchedByTeam.
  ///
  /// In pt, this message translates to:
  /// **'Setor já sendo buscado pela equipe {team}.'**
  String sectorAlreadySearchedByTeam(String team);

  /// No description provided for @otherTeamFallback.
  ///
  /// In pt, this message translates to:
  /// **'outra equipe'**
  String get otherTeamFallback;

  /// No description provided for @sectorAlreadyVerified.
  ///
  /// In pt, this message translates to:
  /// **'Este setor já foi verificado.'**
  String get sectorAlreadyVerified;

  /// No description provided for @startTacticalSearchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar Busca Tática?'**
  String get startTacticalSearchTitle;

  /// No description provided for @markVictimLocatedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Marcar Vítima como Localizada?'**
  String get markVictimLocatedTitle;

  /// No description provided for @closeOccurrenceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar Ocorrência?'**
  String get closeOccurrenceTitle;

  /// No description provided for @advanceOccurrenceBody.
  ///
  /// In pt, this message translates to:
  /// **'Deseja avançar a ocorrência de {from} para {to}?'**
  String advanceOccurrenceBody(String from, String to);

  /// No description provided for @statusLabel.
  ///
  /// In pt, this message translates to:
  /// **'STATUS: {status}'**
  String statusLabel(String status);

  /// No description provided for @advanceStatusButton.
  ///
  /// In pt, this message translates to:
  /// **'AVANÇAR STATUS'**
  String get advanceStatusButton;

  /// No description provided for @obsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Obs: {text}'**
  String obsLabel(String text);

  /// No description provided for @tacticalMapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapa Tático & Localização da Vítima'**
  String get tacticalMapTitle;

  /// No description provided for @tapGridHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque em uma célula do grid para ativar, assumir ou concluir um setor de busca.'**
  String get tapGridHint;

  /// No description provided for @protectedVictimDataTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dados da Vítima (Protegidos)'**
  String get protectedVictimDataTitle;

  /// No description provided for @nameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome: {name}'**
  String nameLabel(String name);

  /// No description provided for @emailLabel2.
  ///
  /// In pt, this message translates to:
  /// **'E-mail: {email}'**
  String emailLabel2(String email);

  /// No description provided for @addressLabel2.
  ///
  /// In pt, this message translates to:
  /// **'Endereço: {address}'**
  String addressLabel2(String address);

  /// No description provided for @registeredEmergencyContactsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Contatos de Emergência Cadastrados:'**
  String get registeredEmergencyContactsTitle;

  /// No description provided for @noContactRegisteredByVictim.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum contato cadastrado pela vítima.'**
  String get noContactRegisteredByVictim;

  /// No description provided for @searchSectorsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Setores de Busca'**
  String get searchSectorsTitle;

  /// No description provided for @noSectorActivatedHint.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum setor ativado ainda. Toque em uma célula do grid no mapa acima para ativar o primeiro setor de busca.'**
  String get noSectorActivatedHint;

  /// No description provided for @sectorLabel.
  ///
  /// In pt, this message translates to:
  /// **'Setor ({row}, {col}) - {status}'**
  String sectorLabel(int row, int col, String status);

  /// No description provided for @teamLabel.
  ///
  /// In pt, this message translates to:
  /// **'Equipe: {team}'**
  String teamLabel(String team);

  /// No description provided for @waitingTeamLabel.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando equipe'**
  String get waitingTeamLabel;

  /// No description provided for @focusSectorTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Focar setor no mapa'**
  String get focusSectorTooltip;

  /// No description provided for @assumeButton.
  ///
  /// In pt, this message translates to:
  /// **'ASSUMIR'**
  String get assumeButton;

  /// No description provided for @completeButton.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUIR'**
  String get completeButton;

  /// No description provided for @searchedByOtherTeam.
  ///
  /// In pt, this message translates to:
  /// **'Em busca por outra equipe'**
  String get searchedByOtherTeam;

  /// No description provided for @contactsLimitReached.
  ///
  /// In pt, this message translates to:
  /// **'Limite máximo de 3 contatos de emergência atingido'**
  String get contactsLimitReached;

  /// No description provided for @newEmergencyContactTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo Contato de Emergência'**
  String get newEmergencyContactTitle;

  /// No description provided for @contactNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Contato *'**
  String get contactNameLabel;

  /// No description provided for @phoneWithAreaCodeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Telefone com DDD *'**
  String get phoneWithAreaCodeLabel;

  /// No description provided for @errorSavingContact.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao salvar contato'**
  String get errorSavingContact;

  /// No description provided for @invalidPhoneError.
  ///
  /// In pt, this message translates to:
  /// **'Informe somente números, com DDD (10 a 13 dígitos)'**
  String get invalidPhoneError;

  /// No description provided for @addContactButton.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Contato'**
  String get addContactButton;

  /// No description provided for @trustedPeopleHint.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre até 3 pessoas de confiança para serem acionadas em caso de resgate ({count}/3 cadastrados).'**
  String trustedPeopleHint(int count);

  /// No description provided for @noContactsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum contato de emergência cadastrado ainda.'**
  String get noContactsYet;

  /// No description provided for @navigationOnTrailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Navegação na Trilha'**
  String get navigationOnTrailTitle;

  /// No description provided for @finishTrailTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar Trilha'**
  String get finishTrailTooltip;

  /// No description provided for @alertSavedOfflineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Alerta Salvo Offline'**
  String get alertSavedOfflineTitle;

  /// No description provided for @sosSentSuccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'SOS Enviado com Sucesso!'**
  String get sosSentSuccessTitle;

  /// No description provided for @understoodButton.
  ///
  /// In pt, this message translates to:
  /// **'ENTENDIDO'**
  String get understoodButton;

  /// No description provided for @returnAssistTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Auxílio de Retorno'**
  String get returnAssistTooltip;

  /// No description provided for @waitingGpsSignal.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando sinal GPS para registrar ponto'**
  String get waitingGpsSignal;

  /// No description provided for @returnBannerText.
  ///
  /// In pt, this message translates to:
  /// **'Recurso de retorno ativo: siga a linha verde traçada pelo seu percurso de ida. (Aviso: auxílio de orientação, não garante a segurança do caminho).'**
  String get returnBannerText;

  /// No description provided for @triggerSosButton.
  ///
  /// In pt, this message translates to:
  /// **'ACIONAR SOS / EMERGÊNCIA'**
  String get triggerSosButton;

  /// No description provided for @pointDetailsSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'{type}: {details}'**
  String pointDetailsSnackbar(String type, String details);

  /// No description provided for @noDetailsFallback.
  ///
  /// In pt, this message translates to:
  /// **'Sem detalhes'**
  String get noDetailsFallback;

  /// No description provided for @newCollabPointTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo Ponto Colaborativo'**
  String get newCollabPointTitle;

  /// No description provided for @pointTypeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de Ponto:'**
  String get pointTypeLabel;

  /// No description provided for @descriptionOrNotesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição ou Observações'**
  String get descriptionOrNotesLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Água potável perto da cachoeira'**
  String get descriptionHint;

  /// No description provided for @coordinatesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Coordenadas: {lat}, {lng}'**
  String coordinatesLabel(String lat, String lng);

  /// No description provided for @pointSavedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Ponto colaborativo salvo com sucesso!'**
  String get pointSavedSuccess;

  /// No description provided for @collabPointsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pontos Colaborativos'**
  String get collabPointsTitle;

  /// No description provided for @noCollabPointsRegistered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum ponto colaborativo registrado.'**
  String get noCollabPointsRegistered;

  /// No description provided for @markedInactiveSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Ponto marcado como inativo/desatualizado (CT31)'**
  String get markedInactiveSnackbar;

  /// No description provided for @markInactiveMenuItem.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como desatualizado/inativo'**
  String get markInactiveMenuItem;

  /// No description provided for @prepareActivityTitle.
  ///
  /// In pt, this message translates to:
  /// **'Preparar Atividade'**
  String get prepareActivityTitle;

  /// No description provided for @routeInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Informações do Percurso'**
  String get routeInfoTitle;

  /// No description provided for @trailNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da Trilha ou Região *'**
  String get trailNameLabel;

  /// No description provided for @trailNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Morro do Anhangava'**
  String get trailNameHint;

  /// No description provided for @trailNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da trilha'**
  String get trailNameRequired;

  /// No description provided for @avgTimeHint.
  ///
  /// In pt, this message translates to:
  /// **'Tempo médio histórico nesta trilha: {time} (Referência de {count} trilhas).'**
  String avgTimeHint(String time, int count);

  /// No description provided for @schedulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horários e Previsão'**
  String get schedulesTitle;

  /// No description provided for @startTimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Horário de Início'**
  String get startTimeLabel;

  /// No description provided for @returnForecastLabel.
  ///
  /// In pt, this message translates to:
  /// **'Previsão de Retorno'**
  String get returnForecastLabel;

  /// No description provided for @participantsLogisticsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Participantes e Logística'**
  String get participantsLogisticsTitle;

  /// No description provided for @participantsCountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade de Participantes'**
  String get participantsCountLabel;

  /// No description provided for @minParticipantsError.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de 1 participante'**
  String get minParticipantsError;

  /// No description provided for @campingQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Haverá Acampamento?'**
  String get campingQuestion;

  /// No description provided for @minorsPresentQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Presença de Menores de Idade?'**
  String get minorsPresentQuestion;

  /// No description provided for @minorsAgesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Idades dos Menores (ex: 10, 14 anos)'**
  String get minorsAgesLabel;

  /// No description provided for @saveAndDownloadMapButton.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR E BAIXAR MAPA OFFLINE'**
  String get saveAndDownloadMapButton;

  /// No description provided for @activityPreparedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Atividade preparada com sucesso! Dados salvos para uso offline.'**
  String get activityPreparedSuccess;

  /// No description provided for @offlineMapDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando mapa offline... {percent}%'**
  String offlineMapDownloading(int percent);

  /// No description provided for @weatherSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Previsão do Tempo'**
  String get weatherSectionTitle;

  /// No description provided for @weatherLocationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Local: {place}'**
  String weatherLocationLabel(String place);

  /// No description provided for @weatherTempRange.
  ///
  /// In pt, this message translates to:
  /// **'Máx. {max}° / Mín. {min}°'**
  String weatherTempRange(String max, String min);

  /// No description provided for @weatherRainChance.
  ///
  /// In pt, this message translates to:
  /// **'Chance de chuva: {chance}%'**
  String weatherRainChance(int chance);

  /// No description provided for @weatherConditionSunny.
  ///
  /// In pt, this message translates to:
  /// **'Ensolarado'**
  String get weatherConditionSunny;

  /// No description provided for @weatherConditionCloudy.
  ///
  /// In pt, this message translates to:
  /// **'Nublado'**
  String get weatherConditionCloudy;

  /// No description provided for @weatherConditionRainy.
  ///
  /// In pt, this message translates to:
  /// **'Chuvoso'**
  String get weatherConditionRainy;

  /// No description provided for @statusAtividadePrep.
  ///
  /// In pt, this message translates to:
  /// **'Previamente Preparada'**
  String get statusAtividadePrep;

  /// No description provided for @statusAtividadeIncd.
  ///
  /// In pt, this message translates to:
  /// **'Iniciada'**
  String get statusAtividadeIncd;

  /// No description provided for @statusAtividadeFina.
  ///
  /// In pt, this message translates to:
  /// **'Finalizada'**
  String get statusAtividadeFina;

  /// No description provided for @statusOcorrenciaAber.
  ///
  /// In pt, this message translates to:
  /// **'Aberta (SOS)'**
  String get statusOcorrenciaAber;

  /// No description provided for @statusOcorrenciaBusc.
  ///
  /// In pt, this message translates to:
  /// **'Em Busca'**
  String get statusOcorrenciaBusc;

  /// No description provided for @statusOcorrenciaLoca.
  ///
  /// In pt, this message translates to:
  /// **'Pessoa Localizada'**
  String get statusOcorrenciaLoca;

  /// No description provided for @statusOcorrenciaEnce.
  ///
  /// In pt, this message translates to:
  /// **'Encerrada'**
  String get statusOcorrenciaEnce;

  /// No description provided for @statusSetorNaov.
  ///
  /// In pt, this message translates to:
  /// **'Não Verificado'**
  String get statusSetorNaov;

  /// No description provided for @statusSetorVeri.
  ///
  /// In pt, this message translates to:
  /// **'Verificado'**
  String get statusSetorVeri;

  /// No description provided for @gpsUnavailableError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível obter as coordenadas GPS para confirmar o SOS'**
  String get gpsUnavailableError;

  /// No description provided for @sosSentToTeamsSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Alerta de emergência transmitido com sucesso às equipes!'**
  String get sosSentToTeamsSuccess;

  /// No description provided for @noInternetSosQueued.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet. O alerta foi gravado localmente como PENDENTE e será enviado automaticamente assim que o sinal retornar.'**
  String get noInternetSosQueued;

  /// No description provided for @errorActivatingSector.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao ativar setor'**
  String get errorActivatingSector;

  /// No description provided for @errorTakingOverSector.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao assumir setor'**
  String get errorTakingOverSector;

  /// No description provided for @errorUpdatingSector.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar setor'**
  String get errorUpdatingSector;

  /// No description provided for @errorUpdatingOccurrence.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar ocorrência'**
  String get errorUpdatingOccurrence;

  /// No description provided for @errorRegisteringPoint.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao cadastrar ponto'**
  String get errorRegisteringPoint;

  /// No description provided for @errorCreatingGroup.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao criar grupo'**
  String get errorCreatingGroup;

  /// No description provided for @errorRequestingGroupEntry.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao solicitar entrada no grupo'**
  String get errorRequestingGroupEntry;

  /// No description provided for @errorLoggingIn.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao realizar login'**
  String get errorLoggingIn;

  /// No description provided for @errorRegisteringUser.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao cadastrar usuário'**
  String get errorRegisteringUser;

  /// No description provided for @errorPreparingActivity.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao preparar atividade'**
  String get errorPreparingActivity;

  /// No description provided for @errorStartingActivity.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao iniciar atividade'**
  String get errorStartingActivity;

  /// No description provided for @errorFinishingActivity.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao finalizar atividade'**
  String get errorFinishingActivity;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
