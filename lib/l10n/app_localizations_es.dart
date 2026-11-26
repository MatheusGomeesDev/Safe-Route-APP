// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get navInicio => 'Inicio';

  @override
  String get navMapas => 'Mapas';

  @override
  String get navGravar => 'Grabar';

  @override
  String get navGrupos => 'Grupos';

  @override
  String get navVoce => 'Tú';

  @override
  String get cancelButton => 'CANCELAR';

  @override
  String get confirmButton => 'CONFIRMAR';

  @override
  String get okButton => 'OK';

  @override
  String get saveButton => 'GUARDAR';

  @override
  String get createButton => 'CREAR';

  @override
  String get retryButton => 'Intentar de Nuevo';

  @override
  String get notInformed => 'No informado';

  @override
  String get anonymousFallback => 'Anónimo';

  @override
  String get loginTagline =>
      'Seguridad y soporte para senderos en áreas remotas';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailRequired => 'Ingresa tu correo electrónico';

  @override
  String get emailInvalid => 'Correo electrónico inválido';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordRequired => 'Ingresa tu contraseña';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get loginButton => 'INGRESAR';

  @override
  String get createAccountButton => 'CREAR NUEVA CUENTA';

  @override
  String get createAccountTitle => 'Crear Cuenta';

  @override
  String get cadastroIntro =>
      'Completa tus datos para mayor seguridad durante tus aventuras.';

  @override
  String get fullNameLabel => 'Nombre Completo *';

  @override
  String get fullNameRequired => 'Ingresa tu nombre';

  @override
  String get loginEmailLabel => 'Correo de Acceso *';

  @override
  String get passwordMinLabel => 'Contraseña * (mínimo 6 caracteres)';

  @override
  String get passwordMinCharsError => 'Mínimo de 6 caracteres';

  @override
  String get cityLabel => 'Ciudad';

  @override
  String get stateLabel => 'Estado';

  @override
  String get addressLabel => 'Dirección Residencial (Protegida)';

  @override
  String get addressHelper =>
      'Solo los equipos de rescate en rescate activo tienen acceso';

  @override
  String get registerButton => 'REGISTRARSE';

  @override
  String get accountCreatedSuccess =>
      '¡Cuenta creada con éxito! Inicia sesión para continuar.';

  @override
  String get sosConfirmTitle => '¿Activar SOS?';

  @override
  String get sosConfirmBody =>
      'Tus coordenadas GPS actuales se capturarán y enviarán de inmediato a la central de búsqueda y rescate.\n\nSi no tienes conexión, la alerta se guardará como pendiente y se enviará en cuanto se reconecte.';

  @override
  String get confirmSosButton => 'CONFIRMAR SOS';

  @override
  String get alertSavedLocallyTitle => 'Alerta Guardada Localmente';

  @override
  String get sosSentTitle => '¡SOS Enviado!';

  @override
  String greeting(String nome) {
    return 'Hola, $nome';
  }

  @override
  String get readyForAdventure => '¿Listo para tu próxima aventura?';

  @override
  String get trailInProgress => 'SENDERO EN CURSO';

  @override
  String get activityPrepared => 'ACTIVIDAD PREPARADA';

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
    return 'Previsión: $time';
  }

  @override
  String get startTrailButton => 'INICIAR SENDERO';

  @override
  String get viewMapButton => 'VER MAPA';

  @override
  String get noActivityInProgress => 'Ninguna actividad en curso';

  @override
  String get prepareTrailHint =>
      'Prepara tu sendero en la pestaña Grabar antes de salir, para asegurar que los datos esenciales y contactos queden guardados.';

  @override
  String get prepareNewActivityButton => 'PREPARAR NUEVA ACTIVIDAD';

  @override
  String get quickAccessTitle => 'Acceso Rápido';

  @override
  String get emergencyContactsTitle => 'Contactos de Emergencia';

  @override
  String get emergencyContactsSubtitle =>
      'Hasta 3 contactos activados en caso de SOS';

  @override
  String get historyTitle => 'Historial de Actividades';

  @override
  String get noFinishedActivities => 'Aún no hay actividades finalizadas.';

  @override
  String historyDateStatus(String date, String status) {
    return 'Fecha: $date - $status';
  }

  @override
  String get sosConfirmBody2 =>
      'Tus coordenadas GPS actuales se confirmarán y enviarán a la central de rescate.\n\nSin conexión, la alerta queda pendiente y se sincroniza automáticamente en cuanto vuelva la conexión.';

  @override
  String get sosTriggeredFallback => 'SOS activado.';

  @override
  String get finishActivityTitle => '¿Finalizar Actividad?';

  @override
  String get finishActivityBody =>
      '¿Deseas finalizar el registro de tu recorrido? La actividad se dará por terminada.';

  @override
  String get continueTrailButton => 'CONTINUAR EN EL SENDERO';

  @override
  String get finishButton => 'FINALIZAR';

  @override
  String get readyToRecordTitle => '¿Listo para grabar tu sendero?';

  @override
  String get readyToRecordBody =>
      'Prepara los datos del recorrido para que queden guardados incluso sin internet, con los contactos de emergencia listos para activarse.';

  @override
  String get prepareTrailButton => 'PREPARAR SENDERO';

  @override
  String get startLabel => 'INICIAR';

  @override
  String get distanceLabel => 'Distancia';

  @override
  String get timeLabel => 'Tiempo';

  @override
  String get addCollabPointTooltip => 'Agregar Punto Colaborativo';

  @override
  String get createSearchGroupTitle => 'Crear Grupo de Búsqueda';

  @override
  String get teamIdLabel => 'Identificación del equipo';

  @override
  String get teamIdHint => 'Ej: Equipo SAR Alpha';

  @override
  String requestsTitle(String team) {
    return 'Solicitudes — $team';
  }

  @override
  String get noPendingRequests => 'Ninguna solicitud pendiente.';

  @override
  String get defaultUserLabel => 'Usuario';

  @override
  String get groupsTitle => 'Grupos';

  @override
  String get createGroupButton => 'Crear Grupo';

  @override
  String myTeamLabel(String team) {
    return 'Mi equipo: $team';
  }

  @override
  String approvedMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros aprobados',
      one: '$count miembro aprobado',
    );
    return '$_temp0';
  }

  @override
  String get activeOccurrencesTitle => 'Ocurrencias Activas';

  @override
  String get noActiveOccurrences =>
      'Ninguna ocurrencia activa en este momento.';

  @override
  String get allAreasSafe => 'Todas las áreas y senderos están seguros.';

  @override
  String get searchTeamsTitle => 'Equipos de Búsqueda';

  @override
  String get noSearchTeamsYet =>
      'Aún no se ha creado ningún grupo de búsqueda.';

  @override
  String occurrenceNumber(int id) {
    return 'Ocurrencia #$id';
  }

  @override
  String victimLabel(String name) {
    return 'Víctima: $name';
  }

  @override
  String locationLabel(String place) {
    return 'Ubicación: $place';
  }

  @override
  String get remoteRegionFallback => 'Región remota';

  @override
  String get viewTacticalMapButton => 'VER MAPA TÁCTICO';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '$count miembro',
    );
    return '$_temp0';
  }

  @override
  String leaderSuffix(String name) {
    return ' · Líder: $name';
  }

  @override
  String get myTeamChip => 'Mi equipo';

  @override
  String get pendingLabel => 'Pendiente';

  @override
  String get requestButton => 'Solicitar';

  @override
  String get pointTypeAguaShort => 'Agua';

  @override
  String get pointTypeCachShort => 'Cascada';

  @override
  String get pointTypeAbrgShort => 'Refugio';

  @override
  String get pointTypePergShort => 'Peligro';

  @override
  String get pointTypeDesmShort => 'Deslizamiento';

  @override
  String get pointTypeBloqShort => 'Bloqueo';

  @override
  String get pointTypeAltcShort => 'Cambio de Ruta';

  @override
  String get pointTypeAguaFull => 'Fuente de Agua';

  @override
  String get pointTypeCachFull => 'Cascada';

  @override
  String get pointTypeAbrgFull => 'Refugio';

  @override
  String get pointTypePergFull => 'Peligro en el Sendero';

  @override
  String get pointTypeDesmFull => 'Derrumbe';

  @override
  String get pointTypeBloqFull => 'Paso Bloqueado';

  @override
  String get pointTypeAltcFull => 'Alteración del Camino';

  @override
  String get mapTrailPointsLabel => 'Puntos de interés en el sendero';

  @override
  String get viewListTooltip => 'Ver en lista';

  @override
  String registeredByLabel(String name) {
    return 'Registrado por: $name';
  }

  @override
  String get profileRescueTeam => 'Equipo de Rescate';

  @override
  String get profileAdmin => 'Administrador';

  @override
  String get profileTrilheiro => 'Excursionista';

  @override
  String get completedTrailsLabel => 'Senderos completados';

  @override
  String get inHistoryLabel => 'En el historial';

  @override
  String get myDataTitle => 'Mis Datos';

  @override
  String get loginEmailTileLabel => 'Correo de acceso';

  @override
  String get cityTileLabel => 'Ciudad';

  @override
  String get stateTileLabel => 'Estado';

  @override
  String get addressProtectedTileLabel => 'Dirección (protegida)';

  @override
  String get emergencyContactsSubtitle2 =>
      'Hasta 3 contactos para activación en caso de SOS';

  @override
  String get logoutButton => 'CERRAR SESIÓN';

  @override
  String get darkModeTileLabel => 'Modo oscuro';

  @override
  String get darkModeEnabledLabel => 'Activado';

  @override
  String get darkModeDisabledLabel => 'Desactivado';

  @override
  String get languageTileLabel => 'Idioma';

  @override
  String get selectLanguageTitle => 'Seleccionar Idioma';

  @override
  String get languagePortuguese => 'Portugués';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageSpanish => 'Español';

  @override
  String get quickSettingsTooltip => 'Accesibilidad: idioma y tema';

  @override
  String get quickSettingsTitle => 'Idioma y tema';

  @override
  String get occurrenceDetailsTitle => 'Detalles de la Ocurrencia';

  @override
  String loadErrorFallback(int id) {
    return 'No se pudieron cargar los datos de la ocurrencia #$id';
  }

  @override
  String sectorAlreadySearchedByTeam(String team) {
    return 'Sector ya está siendo buscado por el equipo $team.';
  }

  @override
  String get otherTeamFallback => 'otro equipo';

  @override
  String get sectorAlreadyVerified => 'Este sector ya ha sido verificado.';

  @override
  String get startTacticalSearchTitle => '¿Iniciar Búsqueda Táctica?';

  @override
  String get markVictimLocatedTitle => '¿Marcar Víctima como Localizada?';

  @override
  String get closeOccurrenceTitle => '¿Cerrar Ocurrencia?';

  @override
  String advanceOccurrenceBody(String from, String to) {
    return '¿Deseas avanzar la ocurrencia de $from a $to?';
  }

  @override
  String statusLabel(String status) {
    return 'ESTADO: $status';
  }

  @override
  String get advanceStatusButton => 'AVANZAR ESTADO';

  @override
  String obsLabel(String text) {
    return 'Obs: $text';
  }

  @override
  String get tacticalMapTitle => 'Mapa Táctico y Ubicación de la Víctima';

  @override
  String get tapGridHint =>
      'Toca una celda de la cuadrícula para activar, asumir o completar un sector de búsqueda.';

  @override
  String get protectedVictimDataTitle => 'Datos de la Víctima (Protegidos)';

  @override
  String nameLabel(String name) {
    return 'Nombre: $name';
  }

  @override
  String emailLabel2(String email) {
    return 'Correo: $email';
  }

  @override
  String addressLabel2(String address) {
    return 'Dirección: $address';
  }

  @override
  String get registeredEmergencyContactsTitle =>
      'Contactos de Emergencia Registrados:';

  @override
  String get noContactRegisteredByVictim =>
      'Ningún contacto registrado por la víctima.';

  @override
  String get searchSectorsTitle => 'Sectores de Búsqueda';

  @override
  String get noSectorActivatedHint =>
      'Aún no se ha activado ningún sector. Toca una celda de la cuadrícula en el mapa de arriba para activar el primer sector de búsqueda.';

  @override
  String sectorLabel(int row, int col, String status) {
    return 'Sector ($row, $col) - $status';
  }

  @override
  String teamLabel(String team) {
    return 'Equipo: $team';
  }

  @override
  String get waitingTeamLabel => 'Esperando equipo';

  @override
  String get focusSectorTooltip => 'Enfocar sector en el mapa';

  @override
  String get assumeButton => 'ASUMIR';

  @override
  String get completeButton => 'COMPLETAR';

  @override
  String get searchedByOtherTeam => 'Siendo buscado por otro equipo';

  @override
  String get contactsLimitReached =>
      'Límite máximo de 3 contactos de emergencia alcanzado';

  @override
  String get newEmergencyContactTitle => 'Nuevo Contacto de Emergencia';

  @override
  String get contactNameLabel => 'Nombre del Contacto *';

  @override
  String get phoneWithAreaCodeLabel => 'Teléfono con código de área *';

  @override
  String get errorSavingContact => 'Error al guardar contacto';

  @override
  String get invalidPhoneError =>
      'Solo números, con código de área (10 a 13 dígitos)';

  @override
  String get addContactButton => 'Agregar Contacto';

  @override
  String trustedPeopleHint(int count) {
    return 'Registra hasta 3 personas de confianza para ser contactadas en caso de rescate ($count/3 registradas).';
  }

  @override
  String get noContactsYet => 'Aún no hay contactos de emergencia registrados.';

  @override
  String get navigationOnTrailTitle => 'Navegación en el Sendero';

  @override
  String get finishTrailTooltip => 'Finalizar Sendero';

  @override
  String get alertSavedOfflineTitle => 'Alerta Guardada sin Conexión';

  @override
  String get sosSentSuccessTitle => '¡SOS Enviado con Éxito!';

  @override
  String get understoodButton => 'ENTENDIDO';

  @override
  String get returnAssistTooltip => 'Asistencia de Regreso';

  @override
  String get waitingGpsSignal => 'Esperando señal GPS para registrar el punto';

  @override
  String get returnBannerText =>
      'Función de regreso activa: sigue la línea verde trazada por tu recorrido de ida. (Aviso: ayuda de orientación, no garantiza la seguridad del camino).';

  @override
  String get triggerSosButton => 'ACTIVAR SOS / EMERGENCIA';

  @override
  String pointDetailsSnackbar(String type, String details) {
    return '$type: $details';
  }

  @override
  String get noDetailsFallback => 'Sin detalles';

  @override
  String get newCollabPointTitle => 'Nuevo Punto Colaborativo';

  @override
  String get pointTypeLabel => 'Tipo de Punto:';

  @override
  String get descriptionOrNotesLabel => 'Descripción u Observaciones';

  @override
  String get descriptionHint => 'Ej: Agua potable cerca de la cascada';

  @override
  String coordinatesLabel(String lat, String lng) {
    return 'Coordenadas: $lat, $lng';
  }

  @override
  String get pointSavedSuccess => '¡Punto colaborativo guardado con éxito!';

  @override
  String get collabPointsTitle => 'Puntos Colaborativos';

  @override
  String get noCollabPointsRegistered =>
      'Ningún punto colaborativo registrado.';

  @override
  String get markedInactiveSnackbar =>
      'Punto marcado como inactivo/desactualizado (CT31)';

  @override
  String get markInactiveMenuItem => 'Marcar como desactualizado/inactivo';

  @override
  String get prepareActivityTitle => 'Preparar Actividad';

  @override
  String get routeInfoTitle => 'Información del Recorrido';

  @override
  String get trailNameLabel => 'Nombre del Sendero o Región *';

  @override
  String get trailNameHint => 'Ej: Morro do Anhangava';

  @override
  String get trailNameRequired => 'Ingresa el nombre del sendero';

  @override
  String avgTimeHint(String time, int count) {
    return 'Tiempo promedio histórico en este sendero: $time (Referencia de $count senderos).';
  }

  @override
  String get schedulesTitle => 'Horarios y Previsión';

  @override
  String get startTimeLabel => 'Hora de Inicio';

  @override
  String get returnForecastLabel => 'Previsión de Regreso';

  @override
  String get participantsLogisticsTitle => 'Participantes y Logística';

  @override
  String get participantsCountLabel => 'Cantidad de Participantes';

  @override
  String get minParticipantsError => 'Mínimo de 1 participante';

  @override
  String get campingQuestion => '¿Habrá Campamento?';

  @override
  String get minorsPresentQuestion => '¿Presencia de Menores de Edad?';

  @override
  String get minorsAgesLabel => 'Edades de los Menores (ej: 10, 14 años)';

  @override
  String get saveAndDownloadMapButton =>
      'GUARDAR Y DESCARGAR MAPA SIN CONEXIÓN';

  @override
  String get activityPreparedSuccess =>
      '¡Actividad preparada con éxito! Datos guardados para uso sin conexión.';

  @override
  String offlineMapDownloading(int percent) {
    return 'Descargando mapa sin conexión... $percent%';
  }

  @override
  String get weatherSectionTitle => 'Previsión del Tiempo';

  @override
  String weatherLocationLabel(String place) {
    return 'Lugar: $place';
  }

  @override
  String weatherTempRange(String max, String min) {
    return 'Máx. $max° / Mín. $min°';
  }

  @override
  String weatherRainChance(int chance) {
    return 'Probabilidad de lluvia: $chance%';
  }

  @override
  String get weatherConditionSunny => 'Soleado';

  @override
  String get weatherConditionCloudy => 'Nublado';

  @override
  String get weatherConditionRainy => 'Lluvioso';

  @override
  String get statusAtividadePrep => 'Previamente Preparada';

  @override
  String get statusAtividadeIncd => 'Iniciada';

  @override
  String get statusAtividadeFina => 'Finalizada';

  @override
  String get statusOcorrenciaAber => 'Abierta (SOS)';

  @override
  String get statusOcorrenciaBusc => 'En Búsqueda';

  @override
  String get statusOcorrenciaLoca => 'Persona Localizada';

  @override
  String get statusOcorrenciaEnce => 'Cerrada';

  @override
  String get statusSetorNaov => 'No Verificado';

  @override
  String get statusSetorVeri => 'Verificado';

  @override
  String get gpsUnavailableError =>
      'No se pudieron obtener las coordenadas GPS para confirmar el SOS';

  @override
  String get sosSentToTeamsSuccess =>
      '¡Alerta de emergencia transmitida con éxito a los equipos!';

  @override
  String get noInternetSosQueued =>
      'Sin conexión a internet. La alerta se guardó localmente como PENDIENTE y se enviará automáticamente en cuanto vuelva la señal.';

  @override
  String get errorActivatingSector => 'Error al activar sector';

  @override
  String get errorTakingOverSector => 'Error al asumir sector';

  @override
  String get errorUpdatingSector => 'Error al actualizar sector';

  @override
  String get errorUpdatingOccurrence => 'Error al actualizar ocurrencia';

  @override
  String get errorRegisteringPoint => 'Error al registrar punto';

  @override
  String get errorCreatingGroup => 'Error al crear grupo';

  @override
  String get errorRequestingGroupEntry => 'Error al solicitar entrada al grupo';

  @override
  String get errorLoggingIn => 'Error al iniciar sesión';

  @override
  String get errorRegisteringUser => 'Error al registrar usuario';

  @override
  String get errorPreparingActivity => 'Error al preparar actividad';

  @override
  String get errorStartingActivity => 'Error al iniciar actividad';

  @override
  String get errorFinishingActivity => 'Error al finalizar actividad';
}
