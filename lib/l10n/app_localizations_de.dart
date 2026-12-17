// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String readerForFormat(String format) {
    return '$format-Lese-App';
  }

  @override
  String get builtInReader => 'Integrierte Lese-App';

  @override
  String get askEveryTime => 'Jedes Mal fragen';

  @override
  String get systemDefaultReader => 'Standard-App des Systems';

  @override
  String get readerSaveFailed =>
      'Die Lese-App konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get readerLoadFailed =>
      'Die Lese-App konnte nicht geladen werden. Zum Wiederholen tippen.';

  @override
  String get readerListFailed =>
      'Installierte Lese-Apps konnten nicht aufgelistet werden.';

  @override
  String get readerListLoading => 'Installierte Lese-Apps werden geladen…';

  @override
  String get readerOpenHint => 'Wird beim Tippen auf Öffnen verwendet.';

  @override
  String get readerLoading => 'Lese-App wird geladen…';

  @override
  String get readerUnavailable => 'Lese-App nicht verfügbar';

  @override
  String get readerOpenFailed =>
      'Die ausgewählte Lese-App konnte nicht geöffnet werden. Bitte in den Einstellungen eine andere wählen.';

  @override
  String get noDescriptionAvailable => 'Keine Beschreibung verfügbar';

  @override
  String get searchSource => 'Suchquelle';

  @override
  String get automaticSource => 'Automatisch (aktivierte Quellen)';

  @override
  String get appTitle => 'OpenlibExtended';

  @override
  String get navHome => 'Start';

  @override
  String get navSearch => 'Suche';

  @override
  String get navMyLibrary => 'Meine Bibliothek';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get add => 'Hinzufügen';

  @override
  String get delete => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get advancedSearch => 'Erweiterte Suche';

  @override
  String get author => 'Autor';

  @override
  String get publisher => 'Verlag';

  @override
  String get searchLibraryHint =>
      'Bibliothek durchsuchen (Titel, Autor, Verlag, Jahr)';

  @override
  String get newCollection => 'Neue Sammlung';

  @override
  String get noResultsFound => 'Keine Ergebnisse gefunden';

  @override
  String resultsFor(String query) {
    return 'Ergebnisse für \'$query\'';
  }

  @override
  String get followSystem => 'Dem System folgen';

  @override
  String get lightTheme => 'Helles Design';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get languageSetting => 'Sprache';

  @override
  String get systemLanguage => 'Systemstandard';

  @override
  String get enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get notificationsExplanation =>
      'OpenlibExtended benötigt die Berechtigung für Benachrichtigungen, um den Download-Fortschritt im Hintergrund anzuzeigen. So behalten Sie Ihre Buch-Downloads auch im minimierten Zustand im Blick.';

  @override
  String get maybeLater => 'Vielleicht später';

  @override
  String get enable => 'Aktivieren';

  @override
  String get statusUnread => 'Ungelesen';

  @override
  String get statusInProgress => 'In Bearbeitung';

  @override
  String get statusCompleted => 'Fertig';

  @override
  String get readingStatus => 'Lesestatus';

  @override
  String get collectionsLabel => 'Sammlungen';

  @override
  String markedAsStatus(String status) {
    return 'Als $status markiert';
  }

  @override
  String get statusUpdateFailed =>
      'Der Lesestatus konnte nicht geändert werden. Bitte erneut versuchen.';

  @override
  String get collectionNameHint => 'z. B. Favoriten, Science-Fiction';

  @override
  String get manageCollectionsHint =>
      'Halten Sie ein Buch lange gedrückt, um Lesestatus und Sammlungen zu verwalten';

  @override
  String get results => 'Ergebnisse';

  @override
  String get loading => 'Wird geladen...';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get about => 'Über';

  @override
  String get aboutDescription =>
      'Eine Open-Source-App zum Herunterladen und Lesen von Büchern aus Schattenbibliotheken (Library Genesis, Z-Library und WeLib).';

  @override
  String get aboutForkNote =>
      'Dies ist eine Fork-Version, gepflegt von warreth für den persönlichen Gebrauch und Community-Updates.';

  @override
  String get aboutOriginalNote =>
      'Original-App von dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => 'Version';

  @override
  String get github => 'GitHub';

  @override
  String get thisForkByWarreth => 'Dieser Fork (von warreth)';

  @override
  String get reportAnIssue => 'Problem melden';

  @override
  String get originalProject => 'Original-Projekt (von dstark5)';

  @override
  String get licence => 'Lizenz';

  @override
  String get gplLicense => 'GPL v3.0 Lizenz';

  @override
  String couldNotLaunch(String url) {
    return 'Konnte $url nicht öffnen';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get searchProvidersSection => 'Suchanbieter';

  @override
  String get libraryInstancesSection => 'Bibliothek & Instanzen';

  @override
  String get appearanceSection => 'Erscheinungsbild';

  @override
  String get generalSection => 'Allgemein';

  @override
  String get readerSection => 'Leser';

  @override
  String get advancedSection => 'Erweitert';

  @override
  String get backupSection => 'Sicherung';

  @override
  String get updatesSection => 'Updates';

  @override
  String get aboutSection => 'Über';

  @override
  String get archiveInstance => 'Archiv-Instanz';

  @override
  String get mirrorsAndProviders => 'Spiegel & Anbieter';

  @override
  String get fontSizeTitle => 'Schriftgröße';

  @override
  String scaleValue(String value) {
    return 'Skalierung: ${value}x';
  }

  @override
  String get preview => 'Vorschau';

  @override
  String get coverSizeTitle => 'Covergröße';

  @override
  String get storageLocation => 'Speicherort';

  @override
  String get openPdfExternally => 'PDF extern öffnen';

  @override
  String get useDefaultPdfViewer => 'Standard-PDF-Viewer verwenden';

  @override
  String get openEpubExternally => 'EPUB extern öffnen';

  @override
  String get useDefaultEpubReader => 'Standard-EPUB-Reader verwenden';

  @override
  String get manualDownloadButton => 'Manuelle Download-Schaltfläche';

  @override
  String get backgroundVerification => 'Verifizierung im Hintergrund';

  @override
  String get backgroundVerificationHint =>
      'Löst DDoS-Prüfungen unsichtbar. Auf manchen Geräten schlägt das fehl - ausschalten, um stattdessen in einem sichtbaren Fenster zu prüfen';

  @override
  String get backgroundVerificationFix =>
      'Falls die Verifizierung immer wieder fehlschlägt, deaktiviere \"Verifizierung im Hintergrund\" in den Einstellungen - manche Geräte können Prüfungen nicht unsichtbar lösen.';

  @override
  String get showManualDownloadHint =>
      'Schaltfläche zum manuellen Starten von Downloads anzeigen';

  @override
  String get donationKeyTitle => 'Anna\'s Archive Spende-Schlüssel';

  @override
  String get enterKeyForFasterDownloads =>
      'Schlüssel für schnellere Downloads eingeben';

  @override
  String get aboutOpenlib => 'Über OpenlibExtended';

  @override
  String get redoOnboarding => 'Onboarding wiederholen';

  @override
  String get resetAppSetup => 'App-Setup zurücksetzen und neu starten';

  @override
  String get exportLogs => 'Protokolle exportieren';

  @override
  String get shareDiagnosticLogs => 'Diagnoseprotokolle teilen (letzte 5 Min.)';

  @override
  String failedExportLogs(String error) {
    return 'Protokolle konnten nicht exportiert werden: $error';
  }

  @override
  String get donationKeyDialog => 'Spende-Schlüssel';

  @override
  String get enterYourKey => 'Schlüssel eingeben';

  @override
  String get instanceChanged => 'Instanz erfolgreich geändert';

  @override
  String rankingFailed(String error) {
    return 'Rangfolge fehlgeschlagen: $error';
  }

  @override
  String get autoRankInstances => 'Instanzen automatisch sortieren';

  @override
  String get sortBySpeedOnStartup =>
      'Beim Start automatisch nach Geschwindigkeit sortieren';

  @override
  String get rankInstancesNow => 'Instanzen jetzt sortieren';

  @override
  String onLatestVersion(String version) {
    return 'Sie nutzen die neueste Version ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'Update-Prüfung fehlgeschlagen: $error';
  }

  @override
  String get includeBetaUpdates => 'Beta-Updates einbeziehen';

  @override
  String get getPreReleaseVersions => 'Vorabversionen erhalten';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

  @override
  String get backupSaved => 'Sicherung gespeichert';

  @override
  String failedExportBackup(String error) {
    return 'Sicherung konnte nicht exportiert werden: $error';
  }

  @override
  String get backupRestored => 'Sicherung wiederhergestellt';

  @override
  String failedImportBackup(String error) {
    return 'Sicherung konnte nicht importiert werden: $error';
  }

  @override
  String get atLeastOneSource => 'Mindestens eine Suchquelle ist erforderlich';

  @override
  String rankedFastest(String name, String time) {
    return 'Sortiert! Schnellste: $name (${time}ms)';
  }

  @override
  String get rankingComplete => 'Sortierung abgeschlossen';

  @override
  String get providerSourceOriginal =>
      'Wird zuletzt durchsucht - durch DDoS-Guard geschützt';

  @override
  String get providerLibgenCatalog =>
      'Schnelle, direkte Downloads - wird zuerst durchsucht';

  @override
  String get providerZlibMirrors =>
      'Spiegel wechseln; Anmeldung kann nötig sein';

  @override
  String get themeTitle => 'Design';

  @override
  String get saveBackupTitle => 'Sicherung speichern';

  @override
  String get pickBackupFile => 'Sicherungsdatei auswählen';

  @override
  String get notABackup => 'Diese Datei ist keine OpenlibExtended-Sicherung';

  @override
  String get donationKeyHelper =>
      'Wird für schnellere Downloads auf Anna\'s Archive verwendet';

  @override
  String get mirrorsTestedRanked =>
      'Spiegel getestet und nach Geschwindigkeit sortiert';

  @override
  String testingFailed(String error) {
    return 'Test fehlgeschlagen: $error';
  }

  @override
  String get addCustomMirror => 'Benutzerdefinierten Spiegel hinzufügen';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'z. B. Mein LibGen-Spiegel';

  @override
  String get serviceLabel => 'Dienst';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => 'Bitte alle Felder ausfüllen';

  @override
  String get enterValidUrl =>
      'Bitte eine gültige URL mit http:// oder https:// eingeben';

  @override
  String get mirrorAdded => 'Spiegel erfolgreich hinzugefügt';

  @override
  String get deleteMirror => 'Spiegel löschen';

  @override
  String deleteMirrorConfirm(String name) {
    return 'Möchten Sie \"$name\" wirklich löschen?';
  }

  @override
  String get mirrorDeleted => 'Spiegel gelöscht';

  @override
  String get cannotDeleteDefaultMirrors =>
      'Standard-Spiegel können nicht gelöscht werden';

  @override
  String get manageMirrors => 'Spiegel verwalten';

  @override
  String get noMirrorsAvailable => 'Keine Spiegel verfügbar';

  @override
  String errorLabel(String error) {
    return 'Fehler: $error';
  }

  @override
  String get addMirror => 'Spiegel hinzufügen';

  @override
  String get testRankMirrors =>
      'Spiegel testen und nach Geschwindigkeit sortieren';

  @override
  String get unreachable => 'nicht erreichbar';

  @override
  String get open => 'Öffnen';

  @override
  String get unableToOpenFile => 'Datei konnte nicht geöffnet werden!';

  @override
  String get openInSite => 'Auf der Seite öffnen';

  @override
  String get bookDeleted => 'Buch wurde gelöscht!';

  @override
  String get deleteBook => 'Buch löschen';

  @override
  String get deletePermanentWarning =>
      'Dies ist dauerhaft und kann nicht rückgängig gemacht werden';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get showBlockedContent => 'Gesperrten Seiteninhalt anzeigen';

  @override
  String get verifyInBrowser => 'Im Browser verifizieren';

  @override
  String get manualVerificationRequired =>
      'Manuelle Verifizierung erforderlich';

  @override
  String get systemBrowser => 'Systembrowser';

  @override
  String get embeddedBrowser => 'Eingebetteter Browser';

  @override
  String get unableToOpenVerification =>
      'Verifizierungsseite konnte nicht geöffnet werden – keine URL verfügbar';

  @override
  String get blockedPageContent => 'Gesperrter Seiteninhalt';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get gotIt => 'Verstanden!';

  @override
  String get copy => 'Kopieren';

  @override
  String get tryUsingVpn => 'Versuchen Sie ein VPN';

  @override
  String get trending => 'Beliebt';

  @override
  String get genres => 'Genres';

  @override
  String get copiedBookPath => 'Buchpfad in die Zwischenablage kopiert';

  @override
  String get pauseDownload => 'Download anhalten';

  @override
  String get resumeDownload => 'Download fortsetzen';

  @override
  String get cancelDownload => 'Download abbrechen';

  @override
  String get copiedBookLink => 'Buchlink in die Zwischenablage kopiert';

  @override
  String get noMirrors => 'Keine Spiegel verfügbar!';

  @override
  String get downloadLinksFailed =>
      'Download-Links konnten nicht geladen werden. Versuche es erneut oder wähle eine andere Quelle.';

  @override
  String get addToMyLibrary => 'Zu Meiner Bibliothek hinzufügen';

  @override
  String get downloadStartedBackground => 'Download im Hintergrund gestartet';

  @override
  String get bookDownloaded => 'Buch wurde heruntergeladen!';

  @override
  String get selectStorageToContinue =>
      'Bitte wählen Sie einen Speicherordner aus, um fortzufahren';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get next => 'Weiter';

  @override
  String get welcomeTitle => 'Willkommen bei OpenlibExtended';

  @override
  String get welcomeSubtitle =>
      'Ihr persönliches Tor zu einer Welt voller Wissen. Lassen Sie uns alles einrichten.';

  @override
  String get whereToStoreBooks => 'Wo sollen Ihre Bücher gespeichert werden?';

  @override
  String get noPathSelected => 'Kein Pfad ausgewählt';

  @override
  String get selectFolder => 'Ordner auswählen';

  @override
  String get storageScanNote =>
      'Wir durchsuchen diesen Ordner nur nach PDF-/EPUB-Dateien. Unterordner werden nicht eingescannt.';

  @override
  String get automaticUpdates => 'Automatische Updates';

  @override
  String get enableAutoUpdates => 'Auto-Updates aktivieren';

  @override
  String get autoUpdatesFdroidNote =>
      'Nicht empfohlen bei Installation über F-Droid (F-Droid verwaltet die Updates).';

  @override
  String get enableBetaUpdatesOnboarding => 'Beta-Updates aktivieren';

  @override
  String get betaUpdatesNote =>
      'Vorabversionen (Beta-Updates) erhalten, wenn verfügbar.';

  @override
  String get supportAnnasArchive => 'Anna\'s Archive unterstützen';

  @override
  String get donationPitch =>
      'Eine Spende an Anna\'s Archive ermöglicht schnellere Downloads und hilft, den Dienst für alle am Laufen zu halten. Sie können Ihren geheimen Schlüssel unten eingeben.';

  @override
  String get annasSecretKey => 'Geheimer Schlüssel von Anna\'s Archive';

  @override
  String get supportThisApp => 'Diese App unterstützen';

  @override
  String get sponsorPitch =>
      'Wenn Ihnen diese App gefällt, ziehen Sie in Betracht, die Entwicklung zu unterstützen. So kann ich mehr Zeit in die Verbesserung stecken!';

  @override
  String get sponsorOnGithub => 'Auf GitHub sponsern';

  @override
  String get stayUpdated => 'Auf dem Laufenden bleiben';

  @override
  String get notifyOnComplete =>
      'Benachrichtigung erhalten, wenn Downloads abgeschlossen sind.';

  @override
  String get chooseTheme => 'Design wählen';

  @override
  String get lightThemeShort => 'Hell';

  @override
  String get darkThemeShort => 'Dunkel';

  @override
  String get verifyingAccess => 'Zugriff wird verifiziert';

  @override
  String get done => 'Fertig';

  @override
  String get nothingToRead => 'Nichts auf dieser Seite zu lesen';

  @override
  String get noVoiceAvailable => 'Keine Stimme für das Vorlesen verfügbar';

  @override
  String get pauseReadingAloud => 'Vorlesen anhalten';

  @override
  String get resumeReadingAloud => 'Vorlesen';

  @override
  String get stopReadingAloud => 'Vorlesen beenden';

  @override
  String get speechSpeed => 'Sprechgeschwindigkeit';

  @override
  String get decreaseFontSize => 'Schriftgröße verkleinern';

  @override
  String get increaseFontSize => 'Schriftgröße vergrößern';

  @override
  String get close => 'Schließen';

  @override
  String get sortLibrary => 'Bibliothek sortieren';

  @override
  String get reloadHealthData => 'Gesundheitsdaten neu laden';

  @override
  String addServiceMirror(String title) {
    return '$title-Spiegel hinzufügen';
  }

  @override
  String get deleteMirrorTooltip => 'Spiegel löschen';

  @override
  String get ttsEngineMissing =>
      'Keine Sprachausgabe-Engine gefunden. Installiere eine (z.B. Sprachdienste) in den Systemeinstellungen.';

  @override
  String get previousPage => 'Vorherige Seite';

  @override
  String get nextPage => 'Nächste Seite';

  @override
  String searchingOn(String source) {
    return 'Ergebnisse von $source';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return 'Download von $source';
  }

  @override
  String get tryingNextSource =>
      'Keine Ergebnisse, nächste Quelle wird versucht…';

  @override
  String get slowMirrorsSkipped => 'Schnellere Spiegel werden verwendet';

  @override
  String whatsNewTitle(String version) {
    return 'Neu in $version';
  }

  @override
  String get whatsNewIntro =>
      'OpenlibExtended wurde aktualisiert. Das hat sich geändert.';

  @override
  String get whatsNewTabFeatures => 'Neue Funktionen';

  @override
  String get whatsNewTabSources => 'Quellen & Mirror';

  @override
  String get whatsNewProvidersHint =>
      'Dieses Release fügt neue Suchanbieter und Mirror hinzu. Aktualisiere deine Liste, um tote Mirror zu entfernen und die neuen hinzuzufügen; alle drei Suchanbieter werden aktiviert.';

  @override
  String get whatsNewUpdateInstances => 'Mirror-Liste aktualisieren';

  @override
  String get whatsNewInstancesUpdated => 'Mirror-Liste aktualisiert';

  @override
  String get whatsNewContinue => 'Weiter';

  @override
  String get whatsNewFeatureSpeed =>
      'Downloads starten schneller: keine Mirror-Prüfung mehr, schnelle Hosts zuerst, langsame IPFS-Gateways zuletzt.';

  @override
  String get whatsNewFeatureSourceLabels =>
      'Jedes Suchergebnis und jeder Download zeigt jetzt, aus welchem Katalog er stammt.';

  @override
  String get whatsNewFeatureCovers =>
      'Fehlende LibGen-Cover werden von der Detailseite des Buchs geladen.';

  @override
  String get annaShutdownTitle => 'Anna\'s Archive wurde eingestellt';

  @override
  String get annaShutdownBody =>
      'Die Suche und Downloads bei Anna\'s Archive funktionieren nicht mehr. Library Genesis (LibGen), Z-Library und WeLib funktionieren weiterhin.';

  @override
  String get searchHint => 'Nach Titel, Autor oder ISBN suchen';

  @override
  String get searchEmptyQuery =>
      'Gib einen Titel, Autor oder eine ISBN ein, um zu suchen.';

  @override
  String get filterType => 'Typ';

  @override
  String get filterSortBy => 'Sortierung';

  @override
  String get filterFileType => 'Dateityp';

  @override
  String get filterYearPublished => 'Erscheinungsjahr';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get searchResultsEmptyHint =>
      'Probiere eine andere Schreibweise oder wähle eine andere Suchquelle.';

  @override
  String get loadingResults => 'Bibliotheken werden durchsucht...';

  @override
  String get myLibraryEmptyTitle => 'Deine Bibliothek ist leer';

  @override
  String get myLibraryEmptyMessage =>
      'Heruntergeladene Bücher erscheinen hier. Durchsuche die Bibliotheken, um dein erstes Buch zu finden.';

  @override
  String get noBooksMatchFilters =>
      'Keine Bücher passen zu den aktuellen Filtern';

  @override
  String get syncLibraryTooltip => 'Bibliothek mit Speicherordner abgleichen';

  @override
  String get refreshLibraryTooltip => 'Bibliothek aktualisieren';

  @override
  String get scrollToSyncHint => 'Zum Abgleichen nach unten scrollen';

  @override
  String get clearSearchTooltip => 'Suche leeren';

  @override
  String get storageLocationHint => 'Ändern, wo Bücher gespeichert werden';

  @override
  String get exportBackupTitle => 'Backup exportieren';

  @override
  String get exportBackupSubtitle =>
      'Einstellungen, Bücher und Instanzen in einer JSON-Datei speichern';

  @override
  String get importBackupTitle => 'Backup importieren';

  @override
  String get importBackupSubtitle =>
      'Aus einer Backup-Datei wiederherstellen (ersetzt aktuelle Daten)';

  @override
  String get welibProviderDescription =>
      'Von Cloudflare geschützte Suche und offene Buchseiten';

  @override
  String get backupShareText => 'OpenlibExtended Backup';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get shareBook => 'Buch teilen';

  @override
  String get fastDownloadStartedBackground =>
      'Schneller Download im Hintergrund gestartet';

  @override
  String get openLinkFailed => 'Link konnte nicht geöffnet werden.';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadQueued => 'In Warteschlange';

  @override
  String get downloadFetchingMirrors => 'Spiegel werden geladen...';

  @override
  String get downloadFindingMirror => 'Spiegel wird gesucht...';

  @override
  String get downloadDownloading => 'Wird heruntergeladen';

  @override
  String get downloadPaused => 'Pausiert';

  @override
  String get downloadVerifying => 'Wird überprüft';

  @override
  String get downloadCompleted => 'Abgeschlossen';

  @override
  String get downloadFailed => 'Fehlgeschlagen';

  @override
  String get downloadCancelled => 'Abgebrochen';

  @override
  String get verify => 'Überprüfen';

  @override
  String get downloadFailedDefault => 'Download fehlgeschlagen';

  @override
  String onboardingStep(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get readerHelpTitle => 'Reader-Steuerung';

  @override
  String get readerHelpKeys => 'Pfeiltasten';

  @override
  String get readerHelpTapSides => 'Seiten tippen';

  @override
  String get readerHelpKeysBody =>
      'Mit den Pfeiltasten links/rechts umblättern';

  @override
  String get readerHelpTapSidesBody =>
      'Linke/rechte Kante tippen, um umzublättern';

  @override
  String get readerHelpZoom => 'Zoomen';

  @override
  String get readerHelpZoomDesktop => 'Die Zoom-Steuerung verwenden';

  @override
  String get readerHelpZoomMobile => 'Mit zwei Fingern zoomen (PDF)';

  @override
  String get readerHelpMenu => 'Menü';

  @override
  String get readerHelpMenuDesktop => 'Inhaltsverzeichnis in der Seitenleiste';

  @override
  String get readerHelpMenuMobile => 'Mitte tippen oder wischen für das Menü';

  @override
  String get whatToDo => 'Was du tun kannst';

  @override
  String get vpnHint =>
      'Ein VPN kann regionale Sperren umgehen und den Zugriff ermöglichen.';

  @override
  String get manualVerificationDialogBody =>
      'Die Website möchte bestätigen, dass du ein Mensch bist. Wir öffnen ein Browserfenster, in dem du die Überprüfung abschließen kannst.';

  @override
  String get manualVerificationDialogNote =>
      'Kehre nach der Überprüfung zur App zurück und tippe auf „Erneut versuchen“.';

  @override
  String get noContentAvailable => 'Kein Inhalt verfügbar';

  @override
  String responseTruncated(int count) {
    return '... (gekürzt, insgesamt $count Zeichen)';
  }

  @override
  String get mirrorsTitle => 'Spiegel';

  @override
  String get automaticMirrorOrder => 'Automatische Spiegelreihenfolge';

  @override
  String get automaticMirrorOrderSubtitle =>
      'Einfachster Schutz zuerst, dann der schnellste. Empfohlen.';

  @override
  String get manualMirrorOrderSubtitle =>
      'Manuell: Mit den Pfeilen die eigene Reihenfolge festlegen.';

  @override
  String get mirrorListUpToDate => 'Spiegelliste ist aktuell';

  @override
  String mirrorListUpdated(int count) {
    return 'Spiegelliste aktualisiert: $count Änderung(en)';
  }

  @override
  String get mirrorListUnavailable =>
      'open-slum.org nicht erreichbar - keine Spiegelliste verfügbar';

  @override
  String mirrorRefreshFailed(String error) {
    return 'Aktualisierung fehlgeschlagen: $error';
  }

  @override
  String get mirrorSourceNote =>
      'Spiegeladressen und ihr Status stammen von open-slum.org und werden automatisch aktualisiert. Ein als DOWN gemeldeter Spiegel wird nie kontaktiert.';

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get noMirrorsReported => 'Keine Spiegel gemeldet';

  @override
  String get noMirrorsReportedSubtitle =>
      'open-slum.org hat (noch) keinen Eintrag oder ist nicht erreichbar.';

  @override
  String get couldNotLoadMirrors => 'Spiegel konnten nicht geladen werden';

  @override
  String get emptyStateRetryHint =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get refreshMirrorsTooltip => 'Spiegel aktualisieren';
}
