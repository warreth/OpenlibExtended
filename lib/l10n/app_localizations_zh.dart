// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String readerForFormat(String format) {
    return '$format 阅读器';
  }

  @override
  String get builtInReader => '内置阅读器';

  @override
  String get askEveryTime => '每次都询问';

  @override
  String get systemDefaultReader => '系统默认应用';

  @override
  String get readerSaveFailed => '无法保存阅读器。请重试。';

  @override
  String get readerLoadFailed => '无法加载阅读器。点击重试。';

  @override
  String get readerListFailed => '无法列出已安装的阅读器。';

  @override
  String get readerListLoading => '正在加载已安装的阅读器…';

  @override
  String get readerOpenHint => '点击“打开”时使用。';

  @override
  String get readerLoading => '正在加载阅读器…';

  @override
  String get readerUnavailable => '阅读器不可用';

  @override
  String get readerOpenFailed => '无法打开所选阅读器。请在设置中选择其他阅读器。';

  @override
  String get noDescriptionAvailable => '暂无描述';

  @override
  String get searchSource => '搜索来源';

  @override
  String get automaticSource => '自动（已启用的来源）';

  @override
  String get appTitle => 'OpenlibExtended';

  @override
  String get navHome => '首页';

  @override
  String get navSearch => '搜索';

  @override
  String get navMyLibrary => '我的书库';

  @override
  String get navSettings => '设置';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get add => '添加';

  @override
  String get delete => '删除';

  @override
  String get retry => '重试';

  @override
  String get advancedSearch => '高级搜索';

  @override
  String get author => '作者';

  @override
  String get publisher => '出版社';

  @override
  String get searchLibraryHint => '搜索书库（书名、作者、出版社、年份）';

  @override
  String get newCollection => '新建收藏集';

  @override
  String get noResultsFound => '未找到结果';

  @override
  String resultsFor(String query) {
    return '“$query”的搜索结果';
  }

  @override
  String get followSystem => '跟随系统';

  @override
  String get lightTheme => '浅色主题';

  @override
  String get darkTheme => '深色主题';

  @override
  String get languageSetting => '语言';

  @override
  String get systemLanguage => '系统默认';

  @override
  String get enableNotifications => '启用通知';

  @override
  String get notificationsExplanation =>
      'OpenlibExtended 需要通知权限才能在后台显示下载进度。这样即使应用已最小化，您也能跟踪图书下载情况。';

  @override
  String get maybeLater => '稍后再说';

  @override
  String get enable => '启用';

  @override
  String get statusUnread => '未读';

  @override
  String get statusInProgress => '在读';

  @override
  String get statusCompleted => '已读';

  @override
  String get readingStatus => '阅读状态';

  @override
  String get collectionsLabel => '收藏集';

  @override
  String markedAsStatus(String status) {
    return '已标记为$status';
  }

  @override
  String get statusUpdateFailed => '无法更改阅读状态。请重试。';

  @override
  String get collectionNameHint => '例如：收藏、科幻';

  @override
  String get manageCollectionsHint => '长按任意图书即可管理其阅读状态和收藏集';

  @override
  String get results => '结果';

  @override
  String get loading => '加载中...';

  @override
  String get unknown => '未知';

  @override
  String get about => '关于';

  @override
  String get aboutDescription =>
      '一款开源应用，用于从影子图书馆（Library Genesis、Z-Library 和 WeLib）下载和阅读图书。';

  @override
  String get aboutForkNote => '这是由 warreth 维护的衍生版本，用于个人使用和社区更新。';

  @override
  String get aboutOriginalNote =>
      '原应用由 dstark5 开发（https://github.com/dstark5/Openlib）。';

  @override
  String get version => '版本';

  @override
  String get github => 'GitHub';

  @override
  String get thisForkByWarreth => '此衍生版本（由 warreth 维护）';

  @override
  String get reportAnIssue => '报告问题';

  @override
  String get originalProject => '原始项目（由 dstark5 开发）';

  @override
  String get licence => '许可证';

  @override
  String get gplLicense => 'GPL v3.0 许可证';

  @override
  String couldNotLaunch(String url) {
    return '无法打开 $url';
  }

  @override
  String get settingsTitle => '设置';

  @override
  String get searchProvidersSection => '搜索来源';

  @override
  String get libraryInstancesSection => '书库与实例';

  @override
  String get appearanceSection => '外观';

  @override
  String get generalSection => '通用';

  @override
  String get readerSection => '阅读器';

  @override
  String get advancedSection => '高级';

  @override
  String get backupSection => '备份';

  @override
  String get updatesSection => '更新';

  @override
  String get aboutSection => '关于';

  @override
  String get archiveInstance => '存档实例';

  @override
  String get mirrorsAndProviders => '镜像与来源';

  @override
  String get fontSizeTitle => '字体大小';

  @override
  String scaleValue(String value) {
    return '缩放：${value}x';
  }

  @override
  String get preview => '预览';

  @override
  String get coverSizeTitle => '封面大小';

  @override
  String get storageLocation => '存储位置';

  @override
  String get openPdfExternally => '使用外部应用打开 PDF';

  @override
  String get useDefaultPdfViewer => '使用系统默认 PDF 阅读器';

  @override
  String get openEpubExternally => '使用外部应用打开 EPUB';

  @override
  String get useDefaultEpubReader => '使用系统默认 EPUB 阅读器';

  @override
  String get manualDownloadButton => '手动下载按钮';

  @override
  String get backgroundVerification => '在后台验证挑战';

  @override
  String get backgroundVerificationHint =>
      '无感解决 DDoS 检查。部分设备无法支持——关闭后可在可见窗口中验证';

  @override
  String get backgroundVerificationFix =>
      '如果验证持续失败，请尝试在设置中关闭“在后台验证挑战”——部分设备无法无感解决检查。';

  @override
  String get showManualDownloadHint => '显示手动触发下载的按钮';

  @override
  String get donationKeyTitle => 'Anna\'s Archive 捐赠密钥';

  @override
  String get enterKeyForFasterDownloads => '输入密钥以加快下载';

  @override
  String get aboutOpenlib => '关于 OpenlibExtended';

  @override
  String get redoOnboarding => '重新进行引导';

  @override
  String get resetAppSetup => '重置应用设置并重新开始';

  @override
  String get exportLogs => '导出日志';

  @override
  String get shareDiagnosticLogs => '分享诊断日志（最近 5 分钟）';

  @override
  String failedExportLogs(String error) {
    return '导出日志失败：$error';
  }

  @override
  String get donationKeyDialog => '捐赠密钥';

  @override
  String get enterYourKey => '输入您的密钥';

  @override
  String get instanceChanged => '实例已成功更改';

  @override
  String rankingFailed(String error) {
    return '排序失败：$error';
  }

  @override
  String get autoRankInstances => '自动排序实例';

  @override
  String get sortBySpeedOnStartup => '启动时按速度自动排序';

  @override
  String get rankInstancesNow => '立即排序实例';

  @override
  String onLatestVersion(String version) {
    return '您已是最新版本（$version）';
  }

  @override
  String failedCheckUpdates(String error) {
    return '检查更新失败：$error';
  }

  @override
  String get includeBetaUpdates => '包含测试版更新';

  @override
  String get getPreReleaseVersions => '获取预发布版本';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get backupSaved => '备份已保存';

  @override
  String failedExportBackup(String error) {
    return '导出备份失败：$error';
  }

  @override
  String get backupRestored => '备份已恢复';

  @override
  String failedImportBackup(String error) {
    return '导入备份失败：$error';
  }

  @override
  String get atLeastOneSource => '至少需要一个搜索来源';

  @override
  String rankedFastest(String name, String time) {
    return '排序完成！最快：$name（${time}ms）';
  }

  @override
  String get rankingComplete => '排序完成';

  @override
  String get providerSourceOriginal => '最后搜索 - 受 DDoS-Guard 保护';

  @override
  String get providerLibgenCatalog => '快速、直接下载 - 优先搜索';

  @override
  String get providerZlibMirrors => '镜像会轮换；可能需要登录';

  @override
  String get themeTitle => '主题';

  @override
  String get saveBackupTitle => '保存备份';

  @override
  String get pickBackupFile => '选择备份文件';

  @override
  String get notABackup => '该文件不是 OpenlibExtended 备份';

  @override
  String get donationKeyHelper => '用于加快 Anna\'s Archive 下载速度';

  @override
  String get mirrorsTestedRanked => '镜像已测试并按速度排序';

  @override
  String testingFailed(String error) {
    return '测试失败：$error';
  }

  @override
  String get addCustomMirror => '添加自定义镜像';

  @override
  String get nameLabel => '名称';

  @override
  String get nameHint => '例如：我的 LibGen 镜像';

  @override
  String get serviceLabel => '服务';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => '请填写所有字段';

  @override
  String get enterValidUrl => '请输入以 http:// 或 https:// 开头的有效 URL';

  @override
  String get mirrorAdded => '镜像添加成功';

  @override
  String get deleteMirror => '删除镜像';

  @override
  String deleteMirrorConfirm(String name) {
    return '确定要删除“$name”吗？';
  }

  @override
  String get mirrorDeleted => '镜像已删除';

  @override
  String get cannotDeleteDefaultMirrors => '无法删除默认镜像';

  @override
  String get manageMirrors => '管理镜像';

  @override
  String get noMirrorsAvailable => '没有可用的镜像';

  @override
  String errorLabel(String error) {
    return '错误：$error';
  }

  @override
  String get addMirror => '添加镜像';

  @override
  String get testRankMirrors => '测试并按速度排序镜像';

  @override
  String get unreachable => '无法访问';

  @override
  String get open => '打开';

  @override
  String get unableToOpenFile => '无法打开文件！';

  @override
  String get openInSite => '在站点中打开';

  @override
  String get bookDeleted => '图书已删除！';

  @override
  String get deleteBook => '删除图书';

  @override
  String get deletePermanentWarning => '此操作是永久性的，无法撤销';

  @override
  String get tryAgain => '重试';

  @override
  String get showBlockedContent => '显示被阻止的页面内容';

  @override
  String get verifyInBrowser => '在浏览器中验证';

  @override
  String get manualVerificationRequired => '需要手动验证';

  @override
  String get systemBrowser => '系统浏览器';

  @override
  String get embeddedBrowser => '内置浏览器';

  @override
  String get unableToOpenVerification => '无法打开验证页面 - 没有可用的 URL';

  @override
  String get blockedPageContent => '被阻止的页面内容';

  @override
  String get copiedToClipboard => '已复制到剪贴板';

  @override
  String get gotIt => '知道了！';

  @override
  String get copy => '复制';

  @override
  String get tryUsingVpn => '尝试使用 VPN';

  @override
  String get trending => '热门';

  @override
  String get genres => '类型';

  @override
  String get copiedBookPath => '已将图书路径复制到剪贴板';

  @override
  String get pauseDownload => '暂停下载';

  @override
  String get resumeDownload => '继续下载';

  @override
  String get cancelDownload => '取消下载';

  @override
  String get copiedBookLink => '已将图书链接复制到剪贴板';

  @override
  String get noMirrors => '没有可用的镜像！';

  @override
  String get downloadLinksFailed => '无法获取下载链接。请重试或选择其他来源。';

  @override
  String get addToMyLibrary => '添加到我的书库';

  @override
  String get downloadStartedBackground => '已在后台开始下载';

  @override
  String get bookDownloaded => '图书已下载！';

  @override
  String get selectStorageToContinue => '请选择存储文件夹以继续';

  @override
  String get getStarted => '开始使用';

  @override
  String get next => '下一步';

  @override
  String get welcomeTitle => '欢迎使用 OpenlibExtended';

  @override
  String get welcomeSubtitle => '您通往知识世界的个人门户。让我们完成初始设置。';

  @override
  String get whereToStoreBooks => '我们应该把图书保存在哪里？';

  @override
  String get noPathSelected => '未选择路径';

  @override
  String get selectFolder => '选择文件夹';

  @override
  String get storageScanNote => '我们只会在该文件夹中查找 PDF/EPUB 文件，不会递归扫描子文件夹。';

  @override
  String get automaticUpdates => '自动更新';

  @override
  String get enableAutoUpdates => '启用自动更新';

  @override
  String get autoUpdatesFdroidNote => '如果您通过 F-Droid 安装，不建议启用（F-Droid 会处理更新）。';

  @override
  String get enableBetaUpdatesOnboarding => '启用测试版更新';

  @override
  String get betaUpdatesNote => '在可用时获取预发布版本（测试版更新）。';

  @override
  String get supportAnnasArchive => '支持 Anna\'s Archive';

  @override
  String get donationPitch =>
      '向 Anna\'s Archive 捐赠可获得更快的下载速度，并帮助其继续为所有人提供服务。您可以在下方输入您的密钥。';

  @override
  String get annasSecretKey => 'Anna\'s Archive 密钥';

  @override
  String get supportThisApp => '支持此应用';

  @override
  String get sponsorPitch => '如果您喜欢这个应用，请考虑支持它的开发。这有助于我投入更多时间让它变得更好！';

  @override
  String get sponsorOnGithub => '在 GitHub 上赞助';

  @override
  String get stayUpdated => '保持更新';

  @override
  String get notifyOnComplete => '下载完成时获得通知。';

  @override
  String get chooseTheme => '选择主题';

  @override
  String get lightThemeShort => '浅色';

  @override
  String get darkThemeShort => '深色';

  @override
  String get verifyingAccess => '正在验证访问权限';

  @override
  String get done => '完成';

  @override
  String get nothingToRead => '此页面没有可朗读的内容';

  @override
  String get noVoiceAvailable => '没有可用于朗读的语音';

  @override
  String get pauseReadingAloud => '暂停朗读';

  @override
  String get resumeReadingAloud => '朗读';

  @override
  String get stopReadingAloud => '停止朗读';

  @override
  String get speechSpeed => '语速';

  @override
  String get decreaseFontSize => '减小字体大小';

  @override
  String get increaseFontSize => '增大字体大小';

  @override
  String get close => '关闭';

  @override
  String get sortLibrary => '排序书库';

  @override
  String get reloadHealthData => '重新加载镜像状态数据';

  @override
  String addServiceMirror(String title) {
    return '添加 $title 镜像';
  }

  @override
  String get deleteMirrorTooltip => '删除镜像';

  @override
  String get ttsEngineMissing => '未找到语音引擎。请在系统设置中安装一个（例如 Speech Services）。';

  @override
  String get previousPage => '上一页';

  @override
  String get nextPage => '下一页';

  @override
  String searchingOn(String source) {
    return '来自 $source 的结果';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return '正在从 $source 下载';
  }

  @override
  String get tryingNextSource => '此处没有结果，正在尝试下一个来源…';

  @override
  String get slowMirrorsSkipped => '正在使用更快的镜像';

  @override
  String whatsNewTitle(String version) {
    return '$version 的新功能';
  }

  @override
  String get whatsNewIntro => 'OpenlibExtended 已更新。以下是变更内容。';

  @override
  String get whatsNewTabFeatures => '新功能';

  @override
  String get whatsNewTabSources => '来源与镜像';

  @override
  String get whatsNewProvidersHint =>
      '此版本新增了搜索来源和镜像。请更新列表以移除失效镜像并添加新镜像；三个搜索来源都会启用。';

  @override
  String get whatsNewUpdateInstances => '更新镜像列表';

  @override
  String get whatsNewInstancesUpdated => '镜像列表已更新';

  @override
  String get whatsNewContinue => '继续';

  @override
  String get whatsNewFeatureSpeed => '下载启动更快：不再探测镜像，优先使用快速主机，慢速 IPFS 网关排在最后。';

  @override
  String get whatsNewFeatureSourceLabels => '每个搜索结果和下载现在都会显示其来源目录。';

  @override
  String get whatsNewFeatureCovers => '缺失的 LibGen 封面会从图书详情页获取。';

  @override
  String get annaShutdownTitle => 'Anna\'s Archive 已关闭';

  @override
  String get annaShutdownBody =>
      '已无法从 Anna\'s Archive 搜索和下载。Library Genesis (LibGen)、Z-Library 和 WeLib 仍可使用。';

  @override
  String get searchHint => '按书名、作者或 ISBN 搜索';

  @override
  String get searchEmptyQuery => '请输入书名、作者或 ISBN 进行搜索。';

  @override
  String get filterType => '类型';

  @override
  String get filterSortBy => '排序方式';

  @override
  String get filterFileType => '文件类型';

  @override
  String get filterYearPublished => '出版年份';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get searchResultsEmptyHint => '请尝试其他拼写或选择其他搜索来源。';

  @override
  String get loadingResults => '正在搜索各图书馆...';

  @override
  String get myLibraryEmptyTitle => '你的书库为空';

  @override
  String get myLibraryEmptyMessage => '下载的书籍会显示在这里。搜索图书馆以找到你的第一本书。';

  @override
  String get noBooksMatchFilters => '没有书籍符合当前筛选条件';

  @override
  String get syncLibraryTooltip => '将书库与存储文件夹同步';

  @override
  String get refreshLibraryTooltip => '刷新书库';

  @override
  String get scrollToSyncHint => '向下滚动以同步书库';

  @override
  String get clearSearchTooltip => '清除搜索';

  @override
  String get storageLocationHint => '更改书籍保存位置';

  @override
  String get exportBackupTitle => '导出备份';

  @override
  String get exportBackupSubtitle => '将设置、书籍和实例保存到 JSON 文件';

  @override
  String get importBackupTitle => '导入备份';

  @override
  String get importBackupSubtitle => '从备份文件恢复（将替换当前数据）';

  @override
  String get welibProviderDescription => '受 Cloudflare 保护的搜索和开放书籍页面';

  @override
  String get backupShareText => 'OpenlibExtended 备份';

  @override
  String versionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get descriptionLabel => '简介';

  @override
  String get shareBook => '分享书籍';

  @override
  String get fastDownloadStartedBackground => '快速下载已在后台开始';

  @override
  String get openLinkFailed => '无法打开链接。';

  @override
  String get downloadsTitle => '下载';

  @override
  String get downloadQueued => '排队中';

  @override
  String get downloadFetchingMirrors => '正在获取镜像...';

  @override
  String get downloadFindingMirror => '正在查找镜像...';

  @override
  String get downloadDownloading => '正在下载';

  @override
  String get downloadPaused => '已暂停';

  @override
  String get downloadVerifying => '正在验证';

  @override
  String get downloadCompleted => '已完成';

  @override
  String get downloadFailed => '失败';

  @override
  String get downloadCancelled => '已取消';

  @override
  String get verify => '验证';

  @override
  String get downloadFailedDefault => '下载失败';

  @override
  String onboardingStep(int current, int total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get readerHelpTitle => '阅读器控制';

  @override
  String get readerHelpKeys => '方向键';

  @override
  String get readerHelpTapSides => '点击两侧';

  @override
  String get readerHelpKeysBody => '使用左/右方向键翻页';

  @override
  String get readerHelpTapSidesBody => '点击左/右边缘翻页';

  @override
  String get readerHelpZoom => '缩放';

  @override
  String get readerHelpZoomDesktop => '使用缩放控件';

  @override
  String get readerHelpZoomMobile => '双指缩放（PDF）';

  @override
  String get readerHelpMenu => '菜单';

  @override
  String get readerHelpMenuDesktop => '侧边栏中的目录';

  @override
  String get readerHelpMenuMobile => '点击中间或滑动打开菜单';

  @override
  String get whatToDo => '该怎么办';

  @override
  String get vpnHint => 'VPN 可帮助绕过地区限制并访问内容。';

  @override
  String get manualVerificationDialogBody => '该网站要求确认你是真人。我们将打开浏览器窗口供你完成验证。';

  @override
  String get manualVerificationDialogNote => '完成验证后，请返回应用并点击“重试”。';

  @override
  String get noContentAvailable => '没有可用内容';

  @override
  String responseTruncated(int count) {
    return '...（已截断，共 $count 个字符）';
  }

  @override
  String get mirrorsTitle => '镜像';

  @override
  String get automaticMirrorOrder => '自动镜像顺序';

  @override
  String get automaticMirrorOrderSubtitle => '优先最简单的保护，再选最快的。推荐。';

  @override
  String get manualMirrorOrderSubtitle => '手动：使用箭头设置你的顺序。';

  @override
  String get mirrorListUpToDate => '镜像列表已是最新';

  @override
  String mirrorListUpdated(int count) {
    return '镜像列表已更新：$count 项更改';
  }

  @override
  String get mirrorListUnavailable => '无法连接 open-slum.org，没有可用的镜像列表';

  @override
  String mirrorRefreshFailed(String error) {
    return '刷新失败：$error';
  }

  @override
  String get mirrorSourceNote =>
      '镜像地址及其状态来自 open-slum.org 并自动刷新。标记为 DOWN 的镜像永远不会被访问。';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get noMirrorsReported => '未报告镜像';

  @override
  String get noMirrorsReportedSubtitle => 'open-slum.org 暂无记录或无法访问。';

  @override
  String get couldNotLoadMirrors => '无法加载镜像';

  @override
  String get emptyStateRetryHint => '请检查网络连接后重试。';

  @override
  String get refreshMirrorsTooltip => '刷新镜像';
}
