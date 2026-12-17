// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String readerForFormat(String format) {
    return 'Leitor de $format';
  }

  @override
  String get builtInReader => 'Leitor integrado';

  @override
  String get askEveryTime => 'Perguntar sempre';

  @override
  String get systemDefaultReader => 'App padrão do sistema';

  @override
  String get readerSaveFailed =>
      'Não foi possível salvar o leitor. Tente novamente.';

  @override
  String get readerLoadFailed =>
      'Não foi possível carregar o leitor. Toque para tentar novamente.';

  @override
  String get readerListFailed =>
      'Não foi possível listar os leitores instalados.';

  @override
  String get readerListLoading => 'Carregando leitores instalados…';

  @override
  String get readerOpenHint => 'Usado quando você toca em Abrir.';

  @override
  String get readerLoading => 'Carregando leitor…';

  @override
  String get readerUnavailable => 'Leitor indisponível';

  @override
  String get readerOpenFailed =>
      'Não foi possível abrir o leitor selecionado. Escolha outro em Configurações.';

  @override
  String get noDescriptionAvailable => 'Nenhuma descrição disponível';

  @override
  String get searchSource => 'Fonte de busca';

  @override
  String get automaticSource => 'Automático (fontes ativadas)';

  @override
  String get appTitle => 'OpenlibExtended';

  @override
  String get navHome => 'Início';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navMyLibrary => 'Minha biblioteca';

  @override
  String get navSettings => 'Configurações';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get add => 'Adicionar';

  @override
  String get delete => 'Excluir';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get advancedSearch => 'Busca avançada';

  @override
  String get author => 'Autor';

  @override
  String get publisher => 'Editora';

  @override
  String get searchLibraryHint =>
      'Buscar na biblioteca (título, autor, editora, ano)';

  @override
  String get newCollection => 'Nova coleção';

  @override
  String get noResultsFound => 'Nenhum resultado encontrado';

  @override
  String resultsFor(String query) {
    return 'Resultados para \'$query\'';
  }

  @override
  String get followSystem => 'Seguir o sistema';

  @override
  String get lightTheme => 'Tema claro';

  @override
  String get darkTheme => 'Tema escuro';

  @override
  String get languageSetting => 'Idioma';

  @override
  String get systemLanguage => 'Padrão do sistema';

  @override
  String get enableNotifications => 'Ativar notificações';

  @override
  String get notificationsExplanation =>
      'O OpenlibExtended precisa da permissão de notificações para mostrar o progresso dos downloads em segundo plano. Assim você acompanha seus downloads de livros mesmo com o app minimizado.';

  @override
  String get maybeLater => 'Talvez depois';

  @override
  String get enable => 'Ativar';

  @override
  String get statusUnread => 'Não lido';

  @override
  String get statusInProgress => 'Em andamento';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get readingStatus => 'Status de leitura';

  @override
  String get collectionsLabel => 'Coleções';

  @override
  String markedAsStatus(String status) {
    return 'Marcado como $status';
  }

  @override
  String get statusUpdateFailed =>
      'Não foi possível alterar o status de leitura. Tente novamente.';

  @override
  String get collectionNameHint => 'ex.: Favoritos, Ficção científica';

  @override
  String get manageCollectionsHint =>
      'Toque e segure em qualquer livro para gerenciar o status de leitura e as coleções';

  @override
  String get results => 'Resultados';

  @override
  String get loading => 'Carregando...';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get about => 'Sobre';

  @override
  String get aboutDescription =>
      'Um app de código aberto para baixar e ler livros de bibliotecas paralelas (Library Genesis, Z-Library e WeLib).';

  @override
  String get aboutForkNote =>
      'Esta é uma versão derivada (fork) mantida por warreth para uso pessoal e atualizações da comunidade.';

  @override
  String get aboutOriginalNote =>
      'App original de dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => 'Versão';

  @override
  String get github => 'GitHub';

  @override
  String get thisForkByWarreth => 'Este fork (por warreth)';

  @override
  String get reportAnIssue => 'Relatar um problema';

  @override
  String get originalProject => 'Projeto original (por dstark5)';

  @override
  String get licence => 'Licença';

  @override
  String get gplLicense => 'Licença GPL v3.0';

  @override
  String couldNotLaunch(String url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get searchProvidersSection => 'Provedores de busca';

  @override
  String get libraryInstancesSection => 'Biblioteca e instâncias';

  @override
  String get appearanceSection => 'Aparência';

  @override
  String get generalSection => 'Geral';

  @override
  String get readerSection => 'Leitor';

  @override
  String get advancedSection => 'Avançado';

  @override
  String get backupSection => 'Backup';

  @override
  String get updatesSection => 'Atualizações';

  @override
  String get aboutSection => 'Sobre';

  @override
  String get archiveInstance => 'Instância do Archive';

  @override
  String get mirrorsAndProviders => 'Espelhos e provedores';

  @override
  String get fontSizeTitle => 'Tamanho da fonte';

  @override
  String scaleValue(String value) {
    return 'Escala: ${value}x';
  }

  @override
  String get preview => 'Pré-visualização';

  @override
  String get coverSizeTitle => 'Tamanho da capa';

  @override
  String get storageLocation => 'Local de armazenamento';

  @override
  String get openPdfExternally => 'Abrir PDF externamente';

  @override
  String get useDefaultPdfViewer => 'Usar seu visualizador de PDF padrão';

  @override
  String get openEpubExternally => 'Abrir EPUB externamente';

  @override
  String get useDefaultEpubReader => 'Usar seu leitor de EPUB padrão';

  @override
  String get manualDownloadButton => 'Botão de download manual';

  @override
  String get backgroundVerification => 'Verificar desafios em segundo plano';

  @override
  String get backgroundVerificationHint =>
      'Resolve as verificações anti-DDoS de forma invisível. Alguns dispositivos falham nisso; desative para verificar em uma janela visível';

  @override
  String get backgroundVerificationFix =>
      'Se a verificação continuar falhando, tente desativar \"Verificar desafios em segundo plano\" em Configurações. Alguns dispositivos não conseguem resolver as verificações de forma invisível.';

  @override
  String get showManualDownloadHint =>
      'Mostrar botão para iniciar downloads manualmente';

  @override
  String get donationKeyTitle => 'Chave de doação do Anna\'s Archive';

  @override
  String get enterKeyForFasterDownloads =>
      'Insira a chave para downloads mais rápidos';

  @override
  String get aboutOpenlib => 'Sobre o OpenlibExtended';

  @override
  String get redoOnboarding => 'Refazer configuração inicial';

  @override
  String get resetAppSetup =>
      'Redefinir a configuração do app e começar de novo';

  @override
  String get exportLogs => 'Exportar logs';

  @override
  String get shareDiagnosticLogs =>
      'Compartilhar logs de diagnóstico (últimos 5 min)';

  @override
  String failedExportLogs(String error) {
    return 'Falha ao exportar logs: $error';
  }

  @override
  String get donationKeyDialog => 'Chave de doação';

  @override
  String get enterYourKey => 'Insira sua chave';

  @override
  String get instanceChanged => 'Instância alterada com sucesso';

  @override
  String rankingFailed(String error) {
    return 'Falha na classificação: $error';
  }

  @override
  String get autoRankInstances => 'Classificar instâncias automaticamente';

  @override
  String get sortBySpeedOnStartup =>
      'Ordenar por velocidade automaticamente ao iniciar';

  @override
  String get rankInstancesNow => 'Classificar instâncias agora';

  @override
  String onLatestVersion(String version) {
    return 'Você está na versão mais recente ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'Falha ao verificar atualizações: $error';
  }

  @override
  String get includeBetaUpdates => 'Incluir atualizações beta';

  @override
  String get getPreReleaseVersions => 'Receber versões de pré-lançamento';

  @override
  String get checkForUpdates => 'Verificar atualizações';

  @override
  String get backupSaved => 'Backup salvo';

  @override
  String failedExportBackup(String error) {
    return 'Falha ao exportar backup: $error';
  }

  @override
  String get backupRestored => 'Backup restaurado';

  @override
  String failedImportBackup(String error) {
    return 'Falha ao importar backup: $error';
  }

  @override
  String get atLeastOneSource => 'É necessária pelo menos uma fonte de busca';

  @override
  String rankedFastest(String name, String time) {
    return 'Classificado! Mais rápido: $name (${time}ms)';
  }

  @override
  String get rankingComplete => 'Classificação concluída';

  @override
  String get providerSourceOriginal =>
      'Buscado por último; protegido por DDoS-Guard';

  @override
  String get providerLibgenCatalog =>
      'Downloads rápidos e diretos; buscado primeiro';

  @override
  String get providerZlibMirrors => 'Os espelhos mudam; pode exigir login';

  @override
  String get themeTitle => 'Tema';

  @override
  String get saveBackupTitle => 'Salvar backup';

  @override
  String get pickBackupFile => 'Escolha um arquivo de backup';

  @override
  String get notABackup => 'Esse arquivo não é um backup do OpenlibExtended';

  @override
  String get donationKeyHelper =>
      'Usada para downloads mais rápidos no Anna\'s Archive';

  @override
  String get mirrorsTestedRanked =>
      'Espelhos testados e classificados por velocidade';

  @override
  String testingFailed(String error) {
    return 'Falha no teste: $error';
  }

  @override
  String get addCustomMirror => 'Adicionar espelho personalizado';

  @override
  String get nameLabel => 'Nome';

  @override
  String get nameHint => 'ex.: Meu espelho do LibGen';

  @override
  String get serviceLabel => 'Serviço';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://exemplo.com';

  @override
  String get pleaseFillAllFields => 'Preencha todos os campos';

  @override
  String get enterValidUrl => 'Insira uma URL válida com http:// ou https://';

  @override
  String get mirrorAdded => 'Espelho adicionado com sucesso';

  @override
  String get deleteMirror => 'Excluir espelho';

  @override
  String deleteMirrorConfirm(String name) {
    return 'Tem certeza de que deseja excluir \"$name\"?';
  }

  @override
  String get mirrorDeleted => 'Espelho excluído';

  @override
  String get cannotDeleteDefaultMirrors =>
      'Não é possível excluir os espelhos padrão';

  @override
  String get manageMirrors => 'Gerenciar espelhos';

  @override
  String get noMirrorsAvailable => 'Nenhum espelho disponível';

  @override
  String errorLabel(String error) {
    return 'Erro: $error';
  }

  @override
  String get addMirror => 'Adicionar espelho';

  @override
  String get testRankMirrors => 'Testar e classificar espelhos por velocidade';

  @override
  String get unreachable => 'inacessível';

  @override
  String get open => 'Abrir';

  @override
  String get unableToOpenFile => 'Não foi possível abrir o arquivo!';

  @override
  String get openInSite => 'Abrir no site';

  @override
  String get bookDeleted => 'O livro foi excluído!';

  @override
  String get deleteBook => 'Excluir livro';

  @override
  String get deletePermanentWarning =>
      'Esta ação é permanente e não pode ser desfeita';

  @override
  String get tryAgain => 'Tentar novamente';

  @override
  String get showBlockedContent => 'Mostrar conteúdo da página bloqueada';

  @override
  String get verifyInBrowser => 'Verificar no navegador';

  @override
  String get manualVerificationRequired => 'Verificação manual necessária';

  @override
  String get systemBrowser => 'Navegador do sistema';

  @override
  String get embeddedBrowser => 'Navegador integrado';

  @override
  String get unableToOpenVerification =>
      'Não foi possível abrir a página de verificação: nenhuma URL disponível';

  @override
  String get blockedPageContent => 'Conteúdo da página bloqueada';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get gotIt => 'Entendi!';

  @override
  String get copy => 'Copiar';

  @override
  String get tryUsingVpn => 'Tente usar uma VPN';

  @override
  String get trending => 'Em alta';

  @override
  String get genres => 'Gêneros';

  @override
  String get copiedBookPath =>
      'Caminho do livro copiado para a área de transferência';

  @override
  String get pauseDownload => 'Pausar download';

  @override
  String get resumeDownload => 'Retomar download';

  @override
  String get cancelDownload => 'Cancelar download';

  @override
  String get copiedBookLink =>
      'Link do livro copiado para a área de transferência';

  @override
  String get noMirrors => 'Nenhum espelho disponível!';

  @override
  String get downloadLinksFailed =>
      'Não foi possível obter os links de download. Tente novamente ou escolha outra fonte.';

  @override
  String get addToMyLibrary => 'Adicionar à minha biblioteca';

  @override
  String get downloadStartedBackground => 'Download iniciado em segundo plano';

  @override
  String get bookDownloaded => 'O livro foi baixado!';

  @override
  String get selectStorageToContinue =>
      'Selecione uma pasta de armazenamento para continuar';

  @override
  String get getStarted => 'Começar';

  @override
  String get next => 'Avançar';

  @override
  String get welcomeTitle => 'Boas-vindas ao OpenlibExtended';

  @override
  String get welcomeSubtitle =>
      'Seu portal pessoal para um mundo de conhecimento. Vamos configurar tudo.';

  @override
  String get whereToStoreBooks => 'Onde devemos guardar seus livros?';

  @override
  String get noPathSelected => 'Nenhum caminho selecionado';

  @override
  String get selectFolder => 'Selecionar pasta';

  @override
  String get storageScanNote =>
      'Vamos procurar apenas arquivos PDF/EPUB nesta pasta. As subpastas não são verificadas.';

  @override
  String get automaticUpdates => 'Atualizações automáticas';

  @override
  String get enableAutoUpdates => 'Ativar atualizações automáticas';

  @override
  String get autoUpdatesFdroidNote =>
      'Não recomendado se você instalou pelo F-Droid (o F-Droid cuida das atualizações).';

  @override
  String get enableBetaUpdatesOnboarding => 'Ativar atualizações beta';

  @override
  String get betaUpdatesNote =>
      'Receba versões de pré-lançamento (atualizações beta) quando disponíveis.';

  @override
  String get supportAnnasArchive => 'Apoie o Anna\'s Archive';

  @override
  String get donationPitch =>
      'Doar para o Anna\'s Archive garante downloads mais rápidos e ajuda a manter o serviço funcionando para todos. Você pode inserir sua chave secreta abaixo.';

  @override
  String get annasSecretKey => 'Chave secreta do Anna\'s Archive';

  @override
  String get supportThisApp => 'Apoie este app';

  @override
  String get sponsorPitch =>
      'Se você gosta deste app, considere apoiar o desenvolvimento. Isso me ajuda a dedicar mais tempo para torná-lo ainda melhor!';

  @override
  String get sponsorOnGithub => 'Apoiar no GitHub';

  @override
  String get stayUpdated => 'Fique por dentro';

  @override
  String get notifyOnComplete =>
      'Receba uma notificação quando os downloads terminarem.';

  @override
  String get chooseTheme => 'Escolha um tema';

  @override
  String get lightThemeShort => 'Claro';

  @override
  String get darkThemeShort => 'Escuro';

  @override
  String get verifyingAccess => 'Verificando acesso';

  @override
  String get done => 'Concluído';

  @override
  String get nothingToRead => 'Nada para ler nesta página';

  @override
  String get noVoiceAvailable =>
      'Nenhuma voz disponível para leitura em voz alta';

  @override
  String get pauseReadingAloud => 'Pausar leitura em voz alta';

  @override
  String get resumeReadingAloud => 'Ler em voz alta';

  @override
  String get stopReadingAloud => 'Parar leitura em voz alta';

  @override
  String get speechSpeed => 'Velocidade da fala';

  @override
  String get decreaseFontSize => 'Diminuir tamanho da fonte';

  @override
  String get increaseFontSize => 'Aumentar tamanho da fonte';

  @override
  String get close => 'Fechar';

  @override
  String get sortLibrary => 'Ordenar biblioteca';

  @override
  String get reloadHealthData => 'Recarregar dados de disponibilidade';

  @override
  String addServiceMirror(String title) {
    return 'Adicionar um espelho de $title';
  }

  @override
  String get deleteMirrorTooltip => 'Excluir espelho';

  @override
  String get ttsEngineMissing =>
      'Nenhum mecanismo de fala encontrado. Instale um (ex.: Speech Services) nas configurações do sistema.';

  @override
  String get previousPage => 'Página anterior';

  @override
  String get nextPage => 'Próxima página';

  @override
  String searchingOn(String source) {
    return 'Resultados de $source';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return 'Baixando de $source';
  }

  @override
  String get tryingNextSource =>
      'Nenhum resultado aqui, tentando a próxima fonte…';

  @override
  String get slowMirrorsSkipped => 'Usando espelhos mais rápidos';

  @override
  String whatsNewTitle(String version) {
    return 'Novidades da versão $version';
  }

  @override
  String get whatsNewIntro =>
      'O OpenlibExtended foi atualizado. Veja o que mudou.';

  @override
  String get whatsNewTabFeatures => 'Novos recursos';

  @override
  String get whatsNewTabSources => 'Fontes e espelhos';

  @override
  String get whatsNewProvidersHint =>
      'Esta versão adiciona novos provedores de busca e espelhos. Atualize sua lista para remover espelhos inativos e adicionar os novos; os três provedores de busca serão ativados.';

  @override
  String get whatsNewUpdateInstances => 'Atualizar lista de espelhos';

  @override
  String get whatsNewInstancesUpdated => 'Lista de espelhos atualizada';

  @override
  String get whatsNewContinue => 'Continuar';

  @override
  String get whatsNewFeatureSpeed =>
      'Os downloads começam mais rápido: sem sondagem de espelhos, servidores rápidos primeiro, gateways IPFS lentos por último.';

  @override
  String get whatsNewFeatureSourceLabels =>
      'Agora cada resultado de busca e download mostra de qual catálogo veio.';

  @override
  String get whatsNewFeatureCovers =>
      'Capas ausentes do LibGen são buscadas na página de detalhes do livro.';

  @override
  String get annaShutdownTitle => 'O Anna\'s Archive encerrou';

  @override
  String get annaShutdownBody =>
      'Pesquisar e baixar do Anna\'s Archive não funciona mais. Library Genesis (LibGen), Z-Library e WeLib continuam funcionando.';

  @override
  String get searchHint => 'Buscar por título, autor ou ISBN';

  @override
  String get searchEmptyQuery => 'Digite um título, autor ou ISBN para buscar.';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterSortBy => 'Ordenar por';

  @override
  String get filterFileType => 'Tipo de arquivo';

  @override
  String get filterYearPublished => 'Ano de publicação';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get searchResultsEmptyHint =>
      'Tente outra grafia ou escolha outra fonte de busca.';

  @override
  String get loadingResults => 'Buscando nas bibliotecas...';

  @override
  String get myLibraryEmptyTitle => 'Sua biblioteca está vazia';

  @override
  String get myLibraryEmptyMessage =>
      'Os livros baixados aparecerão aqui. Busque nas bibliotecas para encontrar seu primeiro livro.';

  @override
  String get noBooksMatchFilters =>
      'Nenhum livro corresponde aos filtros atuais';

  @override
  String get syncLibraryTooltip =>
      'Sincronizar biblioteca com a pasta de armazenamento';

  @override
  String get refreshLibraryTooltip => 'Atualizar biblioteca';

  @override
  String get scrollToSyncHint => 'Role para baixo para sincronizar';

  @override
  String get clearSearchTooltip => 'Limpar busca';

  @override
  String get storageLocationHint => 'Alterar onde os livros são salvos';

  @override
  String get exportBackupTitle => 'Exportar backup';

  @override
  String get exportBackupSubtitle =>
      'Salvar configurações, livros e instâncias em um arquivo JSON';

  @override
  String get importBackupTitle => 'Importar backup';

  @override
  String get importBackupSubtitle =>
      'Restaurar de um arquivo de backup (substitui os dados atuais)';

  @override
  String get welibProviderDescription =>
      'Busca protegida por Cloudflare e páginas de livros abertas';

  @override
  String get backupShareText => 'Backup do OpenlibExtended';

  @override
  String versionLabel(String version) {
    return 'Versão $version';
  }

  @override
  String get descriptionLabel => 'Descrição';

  @override
  String get shareBook => 'Compartilhar livro';

  @override
  String get fastDownloadStartedBackground =>
      'Download rápido iniciado em segundo plano';

  @override
  String get openLinkFailed => 'Não foi possível abrir o link.';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadQueued => 'Na fila';

  @override
  String get downloadFetchingMirrors => 'Obtendo espelhos...';

  @override
  String get downloadFindingMirror => 'Encontrando espelho...';

  @override
  String get downloadDownloading => 'Baixando';

  @override
  String get downloadPaused => 'Pausado';

  @override
  String get downloadVerifying => 'Verificando';

  @override
  String get downloadCompleted => 'Concluído';

  @override
  String get downloadFailed => 'Falhou';

  @override
  String get downloadCancelled => 'Cancelado';

  @override
  String get verify => 'Verificar';

  @override
  String get downloadFailedDefault => 'Falha no download';

  @override
  String onboardingStep(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String get readerHelpTitle => 'Controles do leitor';

  @override
  String get readerHelpKeys => 'Teclas de seta';

  @override
  String get readerHelpTapSides => 'Toque nas laterais';

  @override
  String get readerHelpKeysBody =>
      'Use as setas esquerda/direita para virar páginas';

  @override
  String get readerHelpTapSidesBody =>
      'Toque nas bordas esquerda/direita para virar páginas';

  @override
  String get readerHelpZoom => 'Zoom';

  @override
  String get readerHelpZoomDesktop => 'Use os controles de zoom';

  @override
  String get readerHelpZoomMobile => 'Use dois dedos para ampliar (PDF)';

  @override
  String get readerHelpMenu => 'Menu';

  @override
  String get readerHelpMenuDesktop => 'Sumário na barra lateral';

  @override
  String get readerHelpMenuMobile =>
      'Toque no centro ou deslize para abrir o menu';

  @override
  String get whatToDo => 'O que fazer';

  @override
  String get vpnHint =>
      'Uma VPN pode ajudar a contornar bloqueios regionais e acessar o conteúdo.';

  @override
  String get manualVerificationDialogBody =>
      'O site está pedindo para confirmar que você é humano. Abriremos uma janela do navegador onde você pode concluir a verificação.';

  @override
  String get manualVerificationDialogNote =>
      'Depois de concluir a verificação, volte ao aplicativo e toque em \"Tentar novamente\".';

  @override
  String get noContentAvailable => 'Nenhum conteúdo disponível';

  @override
  String responseTruncated(int count) {
    return '... (truncado, $count caracteres no total)';
  }

  @override
  String get mirrorsTitle => 'Espelhos';

  @override
  String get automaticMirrorOrder => 'Ordem automática dos espelhos';

  @override
  String get automaticMirrorOrderSubtitle =>
      'Proteção mais simples primeiro, depois o mais rápido. Recomendado.';

  @override
  String get manualMirrorOrderSubtitle =>
      'Manual: use as setas para definir sua própria ordem.';

  @override
  String get mirrorListUpToDate => 'A lista de espelhos está atualizada';

  @override
  String mirrorListUpdated(int count) {
    return 'Lista de espelhos atualizada: $count alteração(ões)';
  }

  @override
  String get mirrorListUnavailable =>
      'Não foi possível acessar open-slum.org - nenhuma lista de espelhos disponível';

  @override
  String mirrorRefreshFailed(String error) {
    return 'Falha ao atualizar: $error';
  }

  @override
  String get mirrorSourceNote =>
      'Os endereços dos espelhos e seu estado vêm de open-slum.org e são atualizados automaticamente. Um espelho marcado como DOWN nunca é contatado.';

  @override
  String get moveUp => 'Mover para cima';

  @override
  String get moveDown => 'Mover para baixo';

  @override
  String get noMirrorsReported => 'Nenhum espelho informado';

  @override
  String get noMirrorsReportedSubtitle =>
      'open-slum.org ainda não tem uma entrada ou não pôde ser acessado.';

  @override
  String get couldNotLoadMirrors => 'Não foi possível carregar os espelhos';

  @override
  String get emptyStateRetryHint => 'Verifique sua conexão e tente novamente.';

  @override
  String get refreshMirrorsTooltip => 'Atualizar espelhos';
}
