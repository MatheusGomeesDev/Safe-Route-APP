// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get navInicio => 'Home';

  @override
  String get navMapas => 'Maps';

  @override
  String get navGravar => 'Record';

  @override
  String get navGrupos => 'Groups';

  @override
  String get navVoce => 'You';

  @override
  String get cancelButton => 'CANCEL';

  @override
  String get confirmButton => 'CONFIRM';

  @override
  String get okButton => 'OK';

  @override
  String get saveButton => 'SAVE';

  @override
  String get createButton => 'CREATE';

  @override
  String get retryButton => 'Try Again';

  @override
  String get notInformed => 'Not provided';

  @override
  String get anonymousFallback => 'Anonymous';

  @override
  String get loginTagline => 'Safety and support for trails in remote areas';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailRequired => 'Enter your email';

  @override
  String get emailInvalid => 'Invalid email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get loginButton => 'LOG IN';

  @override
  String get createAccountButton => 'CREATE NEW ACCOUNT';

  @override
  String get createAccountTitle => 'Create Account';

  @override
  String get cadastroIntro =>
      'Fill in your details for more safety during your adventures.';

  @override
  String get fullNameLabel => 'Full Name *';

  @override
  String get fullNameRequired => 'Enter your name';

  @override
  String get loginEmailLabel => 'Login Email *';

  @override
  String get passwordMinLabel => 'Password * (minimum 6 characters)';

  @override
  String get passwordMinCharsError => 'Minimum of 6 characters';

  @override
  String get cityLabel => 'City';

  @override
  String get stateLabel => 'State';

  @override
  String get addressLabel => 'Home Address (Protected)';

  @override
  String get addressHelper =>
      'Only rescue teams on an active rescue have access';

  @override
  String get registerButton => 'SIGN UP';

  @override
  String get accountCreatedSuccess =>
      'Account created successfully! Log in to continue.';

  @override
  String get sosConfirmTitle => 'Trigger SOS?';

  @override
  String get sosConfirmBody =>
      'Your current GPS coordinates will be captured and sent immediately to the search and rescue center.\n\nIf you are offline, the alert will be recorded as pending and sent as soon as you reconnect.';

  @override
  String get confirmSosButton => 'CONFIRM SOS';

  @override
  String get alertSavedLocallyTitle => 'Alert Saved Locally';

  @override
  String get sosSentTitle => 'SOS Sent!';

  @override
  String greeting(String nome) {
    return 'Hello, $nome';
  }

  @override
  String get readyForAdventure => 'Ready for your next adventure?';

  @override
  String get trailInProgress => 'TRAIL IN PROGRESS';

  @override
  String get activityPrepared => 'ACTIVITY PREPARED';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '$count participant',
    );
    return '$_temp0';
  }

  @override
  String forecastLabel(String time) {
    return 'Forecast: $time';
  }

  @override
  String get startTrailButton => 'START TRAIL';

  @override
  String get viewMapButton => 'VIEW MAP';

  @override
  String get noActivityInProgress => 'No activity in progress';

  @override
  String get prepareTrailHint =>
      'Prepare your trail in the Record tab before heading out, to make sure essential data and contacts are saved.';

  @override
  String get prepareNewActivityButton => 'PREPARE NEW ACTIVITY';

  @override
  String get quickAccessTitle => 'Quick Access';

  @override
  String get emergencyContactsTitle => 'Emergency Contacts';

  @override
  String get emergencyContactsSubtitle =>
      'Up to 3 contacts triggered in case of SOS';

  @override
  String get historyTitle => 'Activity History';

  @override
  String get noFinishedActivities => 'No finished activities yet.';

  @override
  String historyDateStatus(String date, String status) {
    return 'Date: $date - $status';
  }

  @override
  String get sosConfirmBody2 =>
      'Your current GPS coordinates will be confirmed and sent to the rescue center.\n\nWithout internet, the alert stays pending and syncs automatically once the connection is back.';

  @override
  String get sosTriggeredFallback => 'SOS triggered.';

  @override
  String get finishActivityTitle => 'Finish Activity?';

  @override
  String get finishActivityBody =>
      'Do you want to finish recording your route? The activity will be completed.';

  @override
  String get continueTrailButton => 'CONTINUE ON TRAIL';

  @override
  String get finishButton => 'FINISH';

  @override
  String get readyToRecordTitle => 'Ready to record your trail?';

  @override
  String get readyToRecordBody =>
      'Prepare your route data so it stays saved even without internet, with emergency contacts ready to be triggered.';

  @override
  String get prepareTrailButton => 'PREPARE TRAIL';

  @override
  String get startLabel => 'START';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get timeLabel => 'Time';

  @override
  String get addCollabPointTooltip => 'Add Collaborative Point';

  @override
  String get createSearchGroupTitle => 'Create Search Group';

  @override
  String get teamIdLabel => 'Team identification';

  @override
  String get teamIdHint => 'E.g.: SAR Alpha Team';

  @override
  String requestsTitle(String team) {
    return 'Requests — $team';
  }

  @override
  String get noPendingRequests => 'No pending requests.';

  @override
  String get defaultUserLabel => 'User';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get createGroupButton => 'Create Group';

  @override
  String myTeamLabel(String team) {
    return 'My team: $team';
  }

  @override
  String approvedMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count approved members',
      one: '$count approved member',
    );
    return '$_temp0';
  }

  @override
  String get activeOccurrencesTitle => 'Active Occurrences';

  @override
  String get noActiveOccurrences => 'No active occurrences at the moment.';

  @override
  String get allAreasSafe => 'All areas and trails are safe.';

  @override
  String get searchTeamsTitle => 'Search Teams';

  @override
  String get noSearchTeamsYet => 'No search groups created yet.';

  @override
  String occurrenceNumber(int id) {
    return 'Occurrence #$id';
  }

  @override
  String victimLabel(String name) {
    return 'Victim: $name';
  }

  @override
  String locationLabel(String place) {
    return 'Location: $place';
  }

  @override
  String get remoteRegionFallback => 'Remote region';

  @override
  String get viewTacticalMapButton => 'VIEW TACTICAL MAP';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String leaderSuffix(String name) {
    return ' · Leader: $name';
  }

  @override
  String get myTeamChip => 'My team';

  @override
  String get pendingLabel => 'Pending';

  @override
  String get requestButton => 'Request';

  @override
  String get pointTypeAguaShort => 'Water';

  @override
  String get pointTypeCachShort => 'Waterfall';

  @override
  String get pointTypeAbrgShort => 'Shelter';

  @override
  String get pointTypePergShort => 'Danger';

  @override
  String get pointTypeDesmShort => 'Landslide';

  @override
  String get pointTypeBloqShort => 'Blockage';

  @override
  String get pointTypeAltcShort => 'Path Change';

  @override
  String get pointTypeAguaFull => 'Water Source';

  @override
  String get pointTypeCachFull => 'Waterfall';

  @override
  String get pointTypeAbrgFull => 'Shelter';

  @override
  String get pointTypePergFull => 'Trail Danger';

  @override
  String get pointTypeDesmFull => 'Landslide';

  @override
  String get pointTypeBloqFull => 'Blocked Path';

  @override
  String get pointTypeAltcFull => 'Path Alteration';

  @override
  String get mapTrailPointsLabel => 'Points of interest on the trail';

  @override
  String get viewListTooltip => 'View as list';

  @override
  String registeredByLabel(String name) {
    return 'Registered by: $name';
  }

  @override
  String get profileRescueTeam => 'Rescue Team';

  @override
  String get profileAdmin => 'Administrator';

  @override
  String get profileTrilheiro => 'Hiker';

  @override
  String get completedTrailsLabel => 'Completed trails';

  @override
  String get inHistoryLabel => 'In history';

  @override
  String get myDataTitle => 'My Data';

  @override
  String get loginEmailTileLabel => 'Login email';

  @override
  String get cityTileLabel => 'City';

  @override
  String get stateTileLabel => 'State';

  @override
  String get addressProtectedTileLabel => 'Address (protected)';

  @override
  String get emergencyContactsSubtitle2 =>
      'Up to 3 contacts for SOS triggering';

  @override
  String get logoutButton => 'LOG OUT';

  @override
  String get darkModeTileLabel => 'Dark mode';

  @override
  String get darkModeEnabledLabel => 'On';

  @override
  String get darkModeDisabledLabel => 'Off';

  @override
  String get languageTileLabel => 'Language';

  @override
  String get selectLanguageTitle => 'Select Language';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get quickSettingsTooltip => 'Accessibility: language and theme';

  @override
  String get quickSettingsTitle => 'Language and theme';

  @override
  String get occurrenceDetailsTitle => 'Occurrence Details';

  @override
  String loadErrorFallback(int id) {
    return 'Could not load data for occurrence #$id';
  }

  @override
  String sectorAlreadySearchedByTeam(String team) {
    return 'Sector already being searched by team $team.';
  }

  @override
  String get otherTeamFallback => 'another team';

  @override
  String get sectorAlreadyVerified => 'This sector has already been verified.';

  @override
  String get startTacticalSearchTitle => 'Start Tactical Search?';

  @override
  String get markVictimLocatedTitle => 'Mark Victim as Located?';

  @override
  String get closeOccurrenceTitle => 'Close Occurrence?';

  @override
  String advanceOccurrenceBody(String from, String to) {
    return 'Do you want to move the occurrence from $from to $to?';
  }

  @override
  String statusLabel(String status) {
    return 'STATUS: $status';
  }

  @override
  String get advanceStatusButton => 'ADVANCE STATUS';

  @override
  String obsLabel(String text) {
    return 'Note: $text';
  }

  @override
  String get tacticalMapTitle => 'Tactical Map & Victim Location';

  @override
  String get tapGridHint =>
      'Tap a grid cell to activate, take over, or complete a search sector.';

  @override
  String get protectedVictimDataTitle => 'Victim Data (Protected)';

  @override
  String nameLabel(String name) {
    return 'Name: $name';
  }

  @override
  String emailLabel2(String email) {
    return 'Email: $email';
  }

  @override
  String addressLabel2(String address) {
    return 'Address: $address';
  }

  @override
  String get registeredEmergencyContactsTitle =>
      'Registered Emergency Contacts:';

  @override
  String get noContactRegisteredByVictim =>
      'No contact registered by the victim.';

  @override
  String get searchSectorsTitle => 'Search Sectors';

  @override
  String get noSectorActivatedHint =>
      'No sector activated yet. Tap a grid cell on the map above to activate the first search sector.';

  @override
  String sectorLabel(int row, int col, String status) {
    return 'Sector ($row, $col) - $status';
  }

  @override
  String teamLabel(String team) {
    return 'Team: $team';
  }

  @override
  String get waitingTeamLabel => 'Waiting for team';

  @override
  String get focusSectorTooltip => 'Focus sector on map';

  @override
  String get assumeButton => 'TAKE OVER';

  @override
  String get completeButton => 'COMPLETE';

  @override
  String get searchedByOtherTeam => 'Being searched by another team';

  @override
  String get contactsLimitReached =>
      'Maximum limit of 3 emergency contacts reached';

  @override
  String get newEmergencyContactTitle => 'New Emergency Contact';

  @override
  String get contactNameLabel => 'Contact Name *';

  @override
  String get phoneWithAreaCodeLabel => 'Phone with area code *';

  @override
  String get errorSavingContact => 'Error saving contact';

  @override
  String get invalidPhoneError =>
      'Digits only, including area code (10 to 13 digits)';

  @override
  String get addContactButton => 'Add Contact';

  @override
  String trustedPeopleHint(int count) {
    return 'Register up to 3 trusted people to be contacted in case of rescue ($count/3 registered).';
  }

  @override
  String get noContactsYet => 'No emergency contacts registered yet.';

  @override
  String get navigationOnTrailTitle => 'Trail Navigation';

  @override
  String get finishTrailTooltip => 'Finish Trail';

  @override
  String get alertSavedOfflineTitle => 'Alert Saved Offline';

  @override
  String get sosSentSuccessTitle => 'SOS Sent Successfully!';

  @override
  String get understoodButton => 'UNDERSTOOD';

  @override
  String get returnAssistTooltip => 'Return Assist';

  @override
  String get waitingGpsSignal => 'Waiting for GPS signal to register point';

  @override
  String get returnBannerText =>
      'Return feature active: follow the green line traced by your outbound route. (Note: guidance aid only, does not guarantee path safety).';

  @override
  String get triggerSosButton => 'TRIGGER SOS / EMERGENCY';

  @override
  String pointDetailsSnackbar(String type, String details) {
    return '$type: $details';
  }

  @override
  String get noDetailsFallback => 'No details';

  @override
  String get newCollabPointTitle => 'New Collaborative Point';

  @override
  String get pointTypeLabel => 'Point Type:';

  @override
  String get descriptionOrNotesLabel => 'Description or Notes';

  @override
  String get descriptionHint => 'E.g.: Drinkable water near the waterfall';

  @override
  String coordinatesLabel(String lat, String lng) {
    return 'Coordinates: $lat, $lng';
  }

  @override
  String get pointSavedSuccess => 'Collaborative point saved successfully!';

  @override
  String get collabPointsTitle => 'Collaborative Points';

  @override
  String get noCollabPointsRegistered => 'No collaborative points registered.';

  @override
  String get markedInactiveSnackbar =>
      'Point marked as inactive/outdated (CT31)';

  @override
  String get markInactiveMenuItem => 'Mark as outdated/inactive';

  @override
  String get prepareActivityTitle => 'Prepare Activity';

  @override
  String get routeInfoTitle => 'Route Information';

  @override
  String get trailNameLabel => 'Trail or Region Name *';

  @override
  String get trailNameHint => 'E.g.: Morro do Anhangava';

  @override
  String get trailNameRequired => 'Enter the trail name';

  @override
  String avgTimeHint(String time, int count) {
    return 'Historical average time on this trail: $time (Based on $count trails).';
  }

  @override
  String get schedulesTitle => 'Schedule and Forecast';

  @override
  String get startTimeLabel => 'Start Time';

  @override
  String get returnForecastLabel => 'Return Forecast';

  @override
  String get participantsLogisticsTitle => 'Participants and Logistics';

  @override
  String get participantsCountLabel => 'Number of Participants';

  @override
  String get minParticipantsError => 'Minimum of 1 participant';

  @override
  String get campingQuestion => 'Will there be camping?';

  @override
  String get minorsPresentQuestion => 'Presence of Minors?';

  @override
  String get minorsAgesLabel => 'Ages of Minors (e.g.: 10, 14 years)';

  @override
  String get saveAndDownloadMapButton => 'SAVE AND DOWNLOAD OFFLINE MAP';

  @override
  String get activityPreparedSuccess =>
      'Activity prepared successfully! Data saved for offline use.';

  @override
  String offlineMapDownloading(int percent) {
    return 'Downloading offline map... $percent%';
  }

  @override
  String get weatherSectionTitle => 'Weather Forecast';

  @override
  String weatherLocationLabel(String place) {
    return 'Location: $place';
  }

  @override
  String weatherTempRange(String max, String min) {
    return 'Max $max° / Min $min°';
  }

  @override
  String weatherRainChance(int chance) {
    return 'Chance of rain: $chance%';
  }

  @override
  String get weatherConditionSunny => 'Sunny';

  @override
  String get weatherConditionCloudy => 'Cloudy';

  @override
  String get weatherConditionRainy => 'Rainy';

  @override
  String get statusAtividadePrep => 'Previously Prepared';

  @override
  String get statusAtividadeIncd => 'Started';

  @override
  String get statusAtividadeFina => 'Finished';

  @override
  String get statusOcorrenciaAber => 'Open (SOS)';

  @override
  String get statusOcorrenciaBusc => 'Searching';

  @override
  String get statusOcorrenciaLoca => 'Person Located';

  @override
  String get statusOcorrenciaEnce => 'Closed';

  @override
  String get statusSetorNaov => 'Not Verified';

  @override
  String get statusSetorVeri => 'Verified';

  @override
  String get gpsUnavailableError =>
      'Could not get GPS coordinates to confirm the SOS';

  @override
  String get sosSentToTeamsSuccess =>
      'Emergency alert successfully transmitted to the teams!';

  @override
  String get noInternetSosQueued =>
      'No internet connection. The alert was saved locally as PENDING and will be sent automatically once the signal returns.';

  @override
  String get errorActivatingSector => 'Error activating sector';

  @override
  String get errorTakingOverSector => 'Error taking over sector';

  @override
  String get errorUpdatingSector => 'Error updating sector';

  @override
  String get errorUpdatingOccurrence => 'Error updating occurrence';

  @override
  String get errorRegisteringPoint => 'Error registering point';

  @override
  String get errorCreatingGroup => 'Error creating group';

  @override
  String get errorRequestingGroupEntry => 'Error requesting group entry';

  @override
  String get errorLoggingIn => 'Error logging in';

  @override
  String get errorRegisteringUser => 'Error registering user';

  @override
  String get errorPreparingActivity => 'Error preparing activity';

  @override
  String get errorStartingActivity => 'Error starting activity';

  @override
  String get errorFinishingActivity => 'Error finishing activity';
}
