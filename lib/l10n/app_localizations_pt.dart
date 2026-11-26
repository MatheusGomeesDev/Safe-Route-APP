// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get navInicio => 'Início';

  @override
  String get navMapas => 'Mapas';

  @override
  String get navGravar => 'Gravar';

  @override
  String get navGrupos => 'Grupos';

  @override
  String get navVoce => 'Você';

  @override
  String get cancelButton => 'CANCELAR';

  @override
  String get confirmButton => 'CONFIRMAR';

  @override
  String get okButton => 'OK';

  @override
  String get saveButton => 'SALVAR';

  @override
  String get createButton => 'CRIAR';

  @override
  String get retryButton => 'Tentar Novamente';

  @override
  String get notInformed => 'Não informado';

  @override
  String get anonymousFallback => 'Anônimo';

  @override
  String get loginTagline =>
      'Segurança e suporte para trilhas em áreas remotas';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailRequired => 'Informe o seu e-mail';

  @override
  String get emailInvalid => 'E-mail inválido';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get passwordRequired => 'Informe a sua senha';

  @override
  String get passwordMinLength => 'A senha deve ter pelo menos 6 caracteres';

  @override
  String get loginButton => 'ENTRAR';

  @override
  String get createAccountButton => 'CRIAR NOVA CONTA';

  @override
  String get createAccountTitle => 'Criar Conta';

  @override
  String get cadastroIntro =>
      'Preencha seus dados para ter mais segurança durante suas aventuras.';

  @override
  String get fullNameLabel => 'Nome Completo *';

  @override
  String get fullNameRequired => 'Informe seu nome';

  @override
  String get loginEmailLabel => 'E-mail de Login *';

  @override
  String get passwordMinLabel => 'Senha * (mínimo 6 caracteres)';

  @override
  String get passwordMinCharsError => 'Mínimo de 6 caracteres';

  @override
  String get cityLabel => 'Cidade';

  @override
  String get stateLabel => 'UF';

  @override
  String get addressLabel => 'Endereço Residencial (Protegido)';

  @override
  String get addressHelper =>
      'Apenas equipes de socorro em resgate ativo têm acesso';

  @override
  String get registerButton => 'CADASTRAR';

  @override
  String get accountCreatedSuccess =>
      'Conta criada com sucesso! Faça login para continuar.';

  @override
  String get sosConfirmTitle => 'Acionar SOS?';

  @override
  String get sosConfirmBody =>
      'Suas coordenadas GPS atuais serão capturadas e enviadas imediatamente para a central de busca e salvamento.\n\nSe você estiver sem internet, o alerta será gravado como pendente e enviado na primeira reconexão.';

  @override
  String get confirmSosButton => 'CONFIRMAR SOS';

  @override
  String get alertSavedLocallyTitle => 'Alerta Gravado Localmente';

  @override
  String get sosSentTitle => 'SOS Enviado!';

  @override
  String greeting(String nome) {
    return 'Olá, $nome';
  }

  @override
  String get readyForAdventure => 'Pronto para a próxima aventura?';

  @override
  String get trailInProgress => 'TRILHA EM ANDAMENTO';

  @override
  String get activityPrepared => 'ATIVIDADE PREPARADA';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '$count participante',
    );
    return '$_temp0';
  }

  @override
  String forecastLabel(String time) {
    return 'Previsão: $time';
  }

  @override
  String get startTrailButton => 'INICIAR TRILHA';

  @override
  String get viewMapButton => 'VER MAPA';

  @override
  String get noActivityInProgress => 'Nenhuma atividade em andamento';

  @override
  String get prepareTrailHint =>
      'Prepare sua trilha na aba Gravar antes de sair, para garantir que os dados essenciais e contatos fiquem salvos.';

  @override
  String get prepareNewActivityButton => 'PREPARAR NOVA ATIVIDADE';

  @override
  String get quickAccessTitle => 'Acesso Rápido';

  @override
  String get emergencyContactsTitle => 'Contatos de Emergência';

  @override
  String get emergencyContactsSubtitle =>
      'Até 3 contatos acionados em caso de SOS';

  @override
  String get historyTitle => 'Histórico de Atividades';

  @override
  String get noFinishedActivities => 'Nenhuma atividade finalizada ainda.';

  @override
  String historyDateStatus(String date, String status) {
    return 'Data: $date - $status';
  }

  @override
  String get sosConfirmBody2 =>
      'Suas coordenadas GPS atuais serão confirmadas e enviadas para a central de resgate.\n\nSem internet, o alerta fica como pendente e é sincronizado automaticamente assim que a conexão voltar.';

  @override
  String get sosTriggeredFallback => 'SOS acionado.';

  @override
  String get finishActivityTitle => 'Finalizar Atividade?';

  @override
  String get finishActivityBody =>
      'Deseja concluir a gravação do seu percurso? A atividade será finalizada.';

  @override
  String get continueTrailButton => 'CONTINUAR NA TRILHA';

  @override
  String get finishButton => 'FINALIZAR';

  @override
  String get readyToRecordTitle => 'Pronto para gravar sua trilha?';

  @override
  String get readyToRecordBody =>
      'Prepare os dados do percurso para que eles fiquem salvos mesmo sem internet, com os contatos de emergência prontos para acionamento.';

  @override
  String get prepareTrailButton => 'PREPARAR TRILHA';

  @override
  String get startLabel => 'INICIAR';

  @override
  String get distanceLabel => 'Distância';

  @override
  String get timeLabel => 'Tempo';

  @override
  String get addCollabPointTooltip => 'Adicionar Ponto Colaborativo';

  @override
  String get createSearchGroupTitle => 'Criar Grupo de Busca';

  @override
  String get teamIdLabel => 'Identificação da equipe';

  @override
  String get teamIdHint => 'Ex: Equipe SAR Alpha';

  @override
  String requestsTitle(String team) {
    return 'Solicitações — $team';
  }

  @override
  String get noPendingRequests => 'Nenhuma solicitação pendente.';

  @override
  String get defaultUserLabel => 'Usuário';

  @override
  String get groupsTitle => 'Grupos';

  @override
  String get createGroupButton => 'Criar Grupo';

  @override
  String myTeamLabel(String team) {
    return 'Minha equipe: $team';
  }

  @override
  String approvedMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros aprovados',
      one: '$count membro aprovado',
    );
    return '$_temp0';
  }

  @override
  String get activeOccurrencesTitle => 'Ocorrências Ativas';

  @override
  String get noActiveOccurrences => 'Nenhuma ocorrência ativa no momento.';

  @override
  String get allAreasSafe => 'Todas as áreas e trilhas estão seguras.';

  @override
  String get searchTeamsTitle => 'Equipes de Busca';

  @override
  String get noSearchTeamsYet => 'Nenhum grupo de busca criado ainda.';

  @override
  String occurrenceNumber(int id) {
    return 'Ocorrência #$id';
  }

  @override
  String victimLabel(String name) {
    return 'Vítima: $name';
  }

  @override
  String locationLabel(String place) {
    return 'Local: $place';
  }

  @override
  String get remoteRegionFallback => 'Região remota';

  @override
  String get viewTacticalMapButton => 'VER MAPA TÁTICO';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String leaderSuffix(String name) {
    return ' · Líder: $name';
  }

  @override
  String get myTeamChip => 'Minha equipe';

  @override
  String get pendingLabel => 'Pendente';

  @override
  String get requestButton => 'Solicitar';

  @override
  String get pointTypeAguaShort => 'Água';

  @override
  String get pointTypeCachShort => 'Cachoeira';

  @override
  String get pointTypeAbrgShort => 'Abrigo';

  @override
  String get pointTypePergShort => 'Perigo';

  @override
  String get pointTypeDesmShort => 'Deslizamento';

  @override
  String get pointTypeBloqShort => 'Bloqueio';

  @override
  String get pointTypeAltcShort => 'Alt. de Caminho';

  @override
  String get pointTypeAguaFull => 'Fonte de Água';

  @override
  String get pointTypeCachFull => 'Cachoeira';

  @override
  String get pointTypeAbrgFull => 'Abrigo';

  @override
  String get pointTypePergFull => 'Perigo na Trilha';

  @override
  String get pointTypeDesmFull => 'Desmoronamento';

  @override
  String get pointTypeBloqFull => 'Passagem Bloqueada';

  @override
  String get pointTypeAltcFull => 'Alteração do Caminho';

  @override
  String get mapTrailPointsLabel => 'Pontos de interesse na trilha';

  @override
  String get viewListTooltip => 'Ver em lista';

  @override
  String registeredByLabel(String name) {
    return 'Registrado por: $name';
  }

  @override
  String get profileRescueTeam => 'Equipe de Resgate';

  @override
  String get profileAdmin => 'Administrador';

  @override
  String get profileTrilheiro => 'Trilheiro';

  @override
  String get completedTrailsLabel => 'Trilhas concluídas';

  @override
  String get inHistoryLabel => 'No histórico';

  @override
  String get myDataTitle => 'Meus Dados';

  @override
  String get loginEmailTileLabel => 'E-mail de login';

  @override
  String get cityTileLabel => 'Cidade';

  @override
  String get stateTileLabel => 'Estado';

  @override
  String get addressProtectedTileLabel => 'Endereço (protegido)';

  @override
  String get emergencyContactsSubtitle2 =>
      'Até 3 contatos para acionamento em caso de SOS';

  @override
  String get logoutButton => 'SAIR DA CONTA';

  @override
  String get darkModeTileLabel => 'Modo escuro';

  @override
  String get darkModeEnabledLabel => 'Ativado';

  @override
  String get darkModeDisabledLabel => 'Desativado';

  @override
  String get languageTileLabel => 'Idioma';

  @override
  String get selectLanguageTitle => 'Selecionar Idioma';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get languageSpanish => 'Espanhol';

  @override
  String get quickSettingsTooltip => 'Acessibilidade: idioma e tema';

  @override
  String get quickSettingsTitle => 'Idioma e tema';

  @override
  String get occurrenceDetailsTitle => 'Detalhes da Ocorrência';

  @override
  String loadErrorFallback(int id) {
    return 'Não foi possível carregar os dados da ocorrência #$id';
  }

  @override
  String sectorAlreadySearchedByTeam(String team) {
    return 'Setor já sendo buscado pela equipe $team.';
  }

  @override
  String get otherTeamFallback => 'outra equipe';

  @override
  String get sectorAlreadyVerified => 'Este setor já foi verificado.';

  @override
  String get startTacticalSearchTitle => 'Iniciar Busca Tática?';

  @override
  String get markVictimLocatedTitle => 'Marcar Vítima como Localizada?';

  @override
  String get closeOccurrenceTitle => 'Encerrar Ocorrência?';

  @override
  String advanceOccurrenceBody(String from, String to) {
    return 'Deseja avançar a ocorrência de $from para $to?';
  }

  @override
  String statusLabel(String status) {
    return 'STATUS: $status';
  }

  @override
  String get advanceStatusButton => 'AVANÇAR STATUS';

  @override
  String obsLabel(String text) {
    return 'Obs: $text';
  }

  @override
  String get tacticalMapTitle => 'Mapa Tático & Localização da Vítima';

  @override
  String get tapGridHint =>
      'Toque em uma célula do grid para ativar, assumir ou concluir um setor de busca.';

  @override
  String get protectedVictimDataTitle => 'Dados da Vítima (Protegidos)';

  @override
  String nameLabel(String name) {
    return 'Nome: $name';
  }

  @override
  String emailLabel2(String email) {
    return 'E-mail: $email';
  }

  @override
  String addressLabel2(String address) {
    return 'Endereço: $address';
  }

  @override
  String get registeredEmergencyContactsTitle =>
      'Contatos de Emergência Cadastrados:';

  @override
  String get noContactRegisteredByVictim =>
      'Nenhum contato cadastrado pela vítima.';

  @override
  String get searchSectorsTitle => 'Setores de Busca';

  @override
  String get noSectorActivatedHint =>
      'Nenhum setor ativado ainda. Toque em uma célula do grid no mapa acima para ativar o primeiro setor de busca.';

  @override
  String sectorLabel(int row, int col, String status) {
    return 'Setor ($row, $col) - $status';
  }

  @override
  String teamLabel(String team) {
    return 'Equipe: $team';
  }

  @override
  String get waitingTeamLabel => 'Aguardando equipe';

  @override
  String get focusSectorTooltip => 'Focar setor no mapa';

  @override
  String get assumeButton => 'ASSUMIR';

  @override
  String get completeButton => 'CONCLUIR';

  @override
  String get searchedByOtherTeam => 'Em busca por outra equipe';

  @override
  String get contactsLimitReached =>
      'Limite máximo de 3 contatos de emergência atingido';

  @override
  String get newEmergencyContactTitle => 'Novo Contato de Emergência';

  @override
  String get contactNameLabel => 'Nome do Contato *';

  @override
  String get phoneWithAreaCodeLabel => 'Telefone com DDD *';

  @override
  String get errorSavingContact => 'Erro ao salvar contato';

  @override
  String get invalidPhoneError =>
      'Informe somente números, com DDD (10 a 13 dígitos)';

  @override
  String get addContactButton => 'Adicionar Contato';

  @override
  String trustedPeopleHint(int count) {
    return 'Cadastre até 3 pessoas de confiança para serem acionadas em caso de resgate ($count/3 cadastrados).';
  }

  @override
  String get noContactsYet => 'Nenhum contato de emergência cadastrado ainda.';

  @override
  String get navigationOnTrailTitle => 'Navegação na Trilha';

  @override
  String get finishTrailTooltip => 'Finalizar Trilha';

  @override
  String get alertSavedOfflineTitle => 'Alerta Salvo Offline';

  @override
  String get sosSentSuccessTitle => 'SOS Enviado com Sucesso!';

  @override
  String get understoodButton => 'ENTENDIDO';

  @override
  String get returnAssistTooltip => 'Auxílio de Retorno';

  @override
  String get waitingGpsSignal => 'Aguardando sinal GPS para registrar ponto';

  @override
  String get returnBannerText =>
      'Recurso de retorno ativo: siga a linha verde traçada pelo seu percurso de ida. (Aviso: auxílio de orientação, não garante a segurança do caminho).';

  @override
  String get triggerSosButton => 'ACIONAR SOS / EMERGÊNCIA';

  @override
  String pointDetailsSnackbar(String type, String details) {
    return '$type: $details';
  }

  @override
  String get noDetailsFallback => 'Sem detalhes';

  @override
  String get newCollabPointTitle => 'Novo Ponto Colaborativo';

  @override
  String get pointTypeLabel => 'Tipo de Ponto:';

  @override
  String get descriptionOrNotesLabel => 'Descrição ou Observações';

  @override
  String get descriptionHint => 'Ex: Água potável perto da cachoeira';

  @override
  String coordinatesLabel(String lat, String lng) {
    return 'Coordenadas: $lat, $lng';
  }

  @override
  String get pointSavedSuccess => 'Ponto colaborativo salvo com sucesso!';

  @override
  String get collabPointsTitle => 'Pontos Colaborativos';

  @override
  String get noCollabPointsRegistered =>
      'Nenhum ponto colaborativo registrado.';

  @override
  String get markedInactiveSnackbar =>
      'Ponto marcado como inativo/desatualizado (CT31)';

  @override
  String get markInactiveMenuItem => 'Marcar como desatualizado/inativo';

  @override
  String get prepareActivityTitle => 'Preparar Atividade';

  @override
  String get routeInfoTitle => 'Informações do Percurso';

  @override
  String get trailNameLabel => 'Nome da Trilha ou Região *';

  @override
  String get trailNameHint => 'Ex: Morro do Anhangava';

  @override
  String get trailNameRequired => 'Informe o nome da trilha';

  @override
  String avgTimeHint(String time, int count) {
    return 'Tempo médio histórico nesta trilha: $time (Referência de $count trilhas).';
  }

  @override
  String get schedulesTitle => 'Horários e Previsão';

  @override
  String get startTimeLabel => 'Horário de Início';

  @override
  String get returnForecastLabel => 'Previsão de Retorno';

  @override
  String get participantsLogisticsTitle => 'Participantes e Logística';

  @override
  String get participantsCountLabel => 'Quantidade de Participantes';

  @override
  String get minParticipantsError => 'Mínimo de 1 participante';

  @override
  String get campingQuestion => 'Haverá Acampamento?';

  @override
  String get minorsPresentQuestion => 'Presença de Menores de Idade?';

  @override
  String get minorsAgesLabel => 'Idades dos Menores (ex: 10, 14 anos)';

  @override
  String get saveAndDownloadMapButton => 'SALVAR E BAIXAR MAPA OFFLINE';

  @override
  String get activityPreparedSuccess =>
      'Atividade preparada com sucesso! Dados salvos para uso offline.';

  @override
  String offlineMapDownloading(int percent) {
    return 'Baixando mapa offline... $percent%';
  }

  @override
  String get weatherSectionTitle => 'Previsão do Tempo';

  @override
  String weatherLocationLabel(String place) {
    return 'Local: $place';
  }

  @override
  String weatherTempRange(String max, String min) {
    return 'Máx. $max° / Mín. $min°';
  }

  @override
  String weatherRainChance(int chance) {
    return 'Chance de chuva: $chance%';
  }

  @override
  String get weatherConditionSunny => 'Ensolarado';

  @override
  String get weatherConditionCloudy => 'Nublado';

  @override
  String get weatherConditionRainy => 'Chuvoso';

  @override
  String get statusAtividadePrep => 'Previamente Preparada';

  @override
  String get statusAtividadeIncd => 'Iniciada';

  @override
  String get statusAtividadeFina => 'Finalizada';

  @override
  String get statusOcorrenciaAber => 'Aberta (SOS)';

  @override
  String get statusOcorrenciaBusc => 'Em Busca';

  @override
  String get statusOcorrenciaLoca => 'Pessoa Localizada';

  @override
  String get statusOcorrenciaEnce => 'Encerrada';

  @override
  String get statusSetorNaov => 'Não Verificado';

  @override
  String get statusSetorVeri => 'Verificado';

  @override
  String get gpsUnavailableError =>
      'Não foi possível obter as coordenadas GPS para confirmar o SOS';

  @override
  String get sosSentToTeamsSuccess =>
      'Alerta de emergência transmitido com sucesso às equipes!';

  @override
  String get noInternetSosQueued =>
      'Sem conexão com a internet. O alerta foi gravado localmente como PENDENTE e será enviado automaticamente assim que o sinal retornar.';

  @override
  String get errorActivatingSector => 'Erro ao ativar setor';

  @override
  String get errorTakingOverSector => 'Erro ao assumir setor';

  @override
  String get errorUpdatingSector => 'Erro ao atualizar setor';

  @override
  String get errorUpdatingOccurrence => 'Erro ao atualizar ocorrência';

  @override
  String get errorRegisteringPoint => 'Erro ao cadastrar ponto';

  @override
  String get errorCreatingGroup => 'Erro ao criar grupo';

  @override
  String get errorRequestingGroupEntry => 'Erro ao solicitar entrada no grupo';

  @override
  String get errorLoggingIn => 'Erro ao realizar login';

  @override
  String get errorRegisteringUser => 'Erro ao cadastrar usuário';

  @override
  String get errorPreparingActivity => 'Erro ao preparar atividade';

  @override
  String get errorStartingActivity => 'Erro ao iniciar atividade';

  @override
  String get errorFinishingActivity => 'Erro ao finalizar atividade';
}
