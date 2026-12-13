import '../models/theme_customization.dart';

/// Localized strings for AetherLink's theme customization and proxy guidance UI.
class ThemeStrings {
  const ThemeStrings(this.catalogId);

  final String catalogId;

  bool get _zh => catalogId.startsWith('zh');
  bool get _zhHant => catalogId == 'zh_HK' || catalogId == 'zh_TW';

  String _pick(String en, String zhHans, [String? zhHant]) {
    if (_zhHant) return zhHant ?? zhHans;
    if (_zh) return zhHans;
    return en;
  }

  String get entryTitle => _pick('Theme settings', '主题设置', '主題設定');
  String get entrySubtitle => _pick(
    'Colors, custom background, cards, floating bar & theme package',
    '配色方案、自定义背景图、卡片样式、悬浮底栏与主题导入导出',
    '配色方案、自訂背景圖、卡片樣式、懸浮底欄與主題匯入匯出',
  );

  String get previewHeader => _pick('Live preview', '实时预览', '即時預覽');
  String get previewHint => _pick(
    'Changes update live · Tap for full-screen preview',
    '调整下方设置，预览会实时更新 · 点按可全屏查看',
    '調整下方設定，預覽會即時更新 · 點按可全螢幕查看',
  );
  String get previewFullscreenTitle =>
      _pick('Full-screen preview', '全屏预览', '全螢幕預覽');
  String get previewConnected => _pick('Connected', '已连接', '已連線');
  String get previewBadge => _pick('MASQUE', 'MASQUE', 'MASQUE');
  String get previewReady => _pick('Theme active', '主题已生效', '主題已生效');
  String get previewClose => _pick('Close', '关闭', '關閉');

  // 2x3 Category Grid
  String get categoryColors => _pick('Colors', '颜色', '顏色');
  String get categoryColorsSummary => _pick(
    'Color mode, accent color & palette style',
    '深浅模式、强调色与配色风格',
    '深淺模式、強調色與配色風格',
  );
  String get categoryBackground => _pick('Background', '背景', '背景');
  String get categoryBackgroundSummary => _pick(
    'Custom wallpaper, crop, blur, dim & ambient glow',
    '自定义背景图、裁切构图、模糊度、明暗遮罩与氛围渐变',
    '自訂背景圖、裁切構圖、模糊度、明暗遮罩與氛圍漸層',
  );
  String get categoryCards => _pick('Cards', '卡片样式', '卡片樣式');
  String get categoryCardsSummary => _pick(
    'Card opacity, corner radius & tonal borderless style',
    '卡片透明度、圆角风格与无边框色块质感',
    '卡片透明度、圓角風格與無邊框色塊質感',
  );
  String get categoryHome => _pick('Home', '首页外观', '首頁外觀');
  String get categoryHomeSummary => _pick(
    'Custom title, card wallpaper & card decoration',
    '自定义主页标题、卡片背景图与装饰效果',
    '自訂主頁標題、卡片背景圖與裝飾效果',
  );
  String get categoryNavigation => _pick('Bottom bar', '底栏导航', '底欄導覽');
  String get categoryNavigationSummary => _pick(
    'Floating capsule bar, frosted blur & badges',
    '悬浮胶囊底栏、毛玻璃模糊与角标显示',
    '懸浮膠囊底欄、毛玻璃模糊與角標顯示',
  );
  String get categoryPackage => _pick('More & Pack', '缩放与主题包', '縮放與主題包');
  String get categoryPackageSummary => _pick(
    'Interface scale, JSON import/export & reset',
    '界面缩放、主题配置导入导出与恢复默认',
    '介面縮放、主題設定匯入匯出與恢復預設',
  );

  // Color modes
  String get colorModeTitle => _pick('Color mode', '颜色模式', '顏色模式');
  String get modeSystem => _pick('System', '跟随系统', '跟隨系統');
  String get modeLight => _pick('Light', '浅色', '淺色');
  String get modeDark => _pick('Dark', '深色', '深色');
  String get modeAmoled => _pick('AMOLED', 'AMOLED 纯黑', 'AMOLED 純黑');

  // Key color & Palette style
  String get keyColorTitle => _pick('Key color', '主题强调色', '主題強調色');
  String get keyColorSubtitle => _pick(
    'Pick a 3-tone swatch or set a custom HEX color',
    '选择三色系预设或自定义 HEX 色值',
    '選擇三色系預設或自訂 HEX 色值',
  );
  String get defaultColor => _pick('Default', '默认', '預設');
  String get customColor => _pick('Custom color', '自定义配色', '自訂配色');
  String get customColorSubtitle => _pick(
    'Fine-tune with RGB sliders or HEX value',
    '通过 RGB 滑块或 HEX 色值自定义主题色',
    '透過 RGB 滑桿或 HEX 色值自訂主題色',
  );
  String get customColorDialogTitle =>
      _pick('Custom seed color', '自定义主题色', '自訂主題色');
  String get hexLabel =>
      _pick('HEX color (#RRGGBB)', 'HEX 色值 (#RRGGBB)', 'HEX 色值 (#RRGGBB)');
  String get invalidHex => _pick(
    'Enter a valid 6-digit HEX color',
    '请输入有效的 6 位十六进制颜色',
    '請輸入有效的 6 位十六進位顏色',
  );
  String get apply => _pick('Apply', '应用', '套用');
  String get cancel => _pick('Cancel', '取消', '取消');

  String get paletteStyleTitle => _pick('Palette style', '色彩风格', '色彩風格');
  String paletteStyleLabel(ThemePaletteStyle style) => switch (style) {
    ThemePaletteStyle.tonalSpot => _pick('TonalSpot', '柔和色调', '柔和色調'),
    ThemePaletteStyle.vibrant => _pick('Vibrant', '鲜明活力', '鮮明活力'),
    ThemePaletteStyle.expressive => _pick('Expressive', '表现力', '表現力'),
    ThemePaletteStyle.neutral => _pick('Neutral', '中性极简', '中性極簡'),
    ThemePaletteStyle.monochrome => _pick('Monochrome', '单色黑白', '單色黑白'),
    ThemePaletteStyle.rainbow => _pick('Rainbow', '多彩彩虹', '多彩彩虹'),
    ThemePaletteStyle.fidelity => _pick('Fidelity', '高保真', '高保真'),
    ThemePaletteStyle.content => _pick('Content', '内容自适应', '內容自適應'),
    ThemePaletteStyle.fruitSalad => _pick('FruitSalad', '撞色风格', '撞色風格'),
  };

  // Custom Background Image
  String get customBgTitle =>
      _pick('Custom background image', '自定义背景图片', '自訂背景圖片');
  String get customBgNotSet => _pick(
    'Not set · Using solid theme canvas',
    '未设置 · 当前使用纯色主题背景',
    '未設定 · 目前使用純色主題背景',
  );
  String get customBgPickButton => _pick('Choose image', '选择图片', '選擇圖片');
  String get customBgReplaceButton => _pick('Change image', '更换图片', '更換圖片');
  String get customBgPathButton => _pick('Set path', '输入路径', '輸入路徑');
  String get customBgClearButton =>
      _pick('Remove background', '清除背景', '清除背景');
  String get homeCardBgClearButton =>
      _pick('Remove card image', '清除卡片背景', '清除卡片背景');
  String get customIconClearButton =>
      _pick('Reset icon', '恢复默认图标', '恢復預設圖示');
  String get homeCardBgApplied =>
      _pick('Home card background updated', '首页卡片背景已生效', '首頁卡片背景已生效');
  String get homeCardBgCleared =>
      _pick('Home card background removed', '已清除首页卡片背景', '已清除首頁卡片背景');
  String get cropDialogTitle => _pick('Crop image', '裁切图片', '裁切圖片');
  String get cropIconTitle => _pick('Crop icon', '裁切图标', '裁切圖示');
  String get cropDialogHint => _pick(
    'Drag or pinch to frame; pick a ratio template below',
    '拖动或双指缩放调整画面，下方可切换裁切比例模板',
    '拖曳或雙指縮放調整畫面，下方可切換裁切比例範本',
  );
  String get cropDialogHintIcon => _pick(
    'Drag or pinch to frame your circular icon',
    '拖动或双指缩放调整圆形图标构图',
    '拖曳或雙指縮放調整圓形圖示構圖',
  );
  String get cropRatioScreen => _pick('Screen', '屏幕比例', '螢幕比例');
  String get cropUseOriginal => _pick('Use original', '使用原图', '使用原圖');
  String get cropRotateLabel => _pick('Rotate 90°', '旋转 90°', '旋轉 90°');
  String get cropDone => _pick('Done', '完成', '完成');
  String get cropZoomLabel => _pick('Zoom', '缩放', '縮放');
  String get cropResetLabel => _pick('Reset', '重置', '重設');
  String get customIconTitle => _pick('Custom icon image', '自定义图标图片', '自訂圖示圖片');
  String get customIconNotSet => _pick(
    'Not set · Using default AetherLink icon',
    '未设置 · 当前使用默认应用图标',
    '未設定 · 目前使用預設應用圖示',
  );
  String get customIconApplied =>
      _pick('Custom icon updated', '自定义图标已生效', '自訂圖示已生效');
  String get customIconCleared =>
      _pick('Custom icon removed', '已恢复默认图标', '已恢復預設圖示');
  String get homeCardBgTitle =>
      _pick('Card background image', '卡片背景图片', '卡片背景圖片');
  String get homeCardBgNotSet => _pick(
    'Not set · Using theme accent color',
    '未设置 · 当前使用主题强调色',
    '未設定 · 目前使用主題強調色',
  );
  String get customBgPathDialogTitle =>
      _pick('Background image file path', '背景图片文件路径', '背景圖片檔案路徑');
  String get customBgPathHint => _pick(
    'Enter a local image file path (PNG/JPG/WEBP)',
    '输入本地图片文件路径（PNG / JPG / WEBP）',
    '輸入本地圖片檔案路徑（PNG / JPG / WEBP）',
  );
  String get customBgUnavailable => _pick(
    'No system picker available; you can enter a file path instead',
    '当前设备未提供系统图片选择器，可直接输入本地路径',
    '目前裝置未提供系統圖片選擇器，可直接輸入本地路徑',
  );
  String get customBgApplied =>
      _pick('Custom background updated', '自定义背景图已生效', '自訂背景圖已生效');
  String get customBgCleared =>
      _pick('Custom background removed', '已清除自定义背景图', '已清除自訂背景圖');
  String get customBgBlurTitle => _pick('Background blur', '背景模糊度', '背景模糊度');
  String get customBgDimTitle =>
      _pick('Background dim / scrim', '背景明暗遮罩', '背景明暗遮罩');
  String get ambientBackgroundTitle =>
      _pick('Ambient gradient backdrop', '氛围渐变背景', '氛圍漸層背景');
  String get ambientBackgroundSubtitle => _pick(
    'Add a subtle tinted gradient glow behind pages',
    '在页面底层叠加柔和的主题色氛围渐变',
    '在頁面底層疊加柔和的主題色氛圍漸層',
  );

  // Cards
  String get cardOpacityTitle => _pick('Card opacity', '卡片不透明度', '卡片不透明度');
  String get cardRadiusTitle => _pick('Card corner style', '卡片圆角风格', '卡片圓角風格');
  String cardRadiusLabel(ThemeCardRadius radius) => switch (radius) {
    ThemeCardRadius.compact => _pick('Compact', '紧凑', '緊湊'),
    ThemeCardRadius.classic => _pick('Classic', '经典', '經典'),
    ThemeCardRadius.expressive => _pick('Expressive', '大圆角', '大圓角'),
  };
  String get borderlessCardsTitle =>
      _pick('Borderless tonal cards', '无边框色块卡片', '無邊框色塊卡片');
  String get borderlessCardsSubtitle => _pick(
    'Hide hairline borders and use clean tonal card surfaces',
    '隐藏细边框，采用柔和的纯色层级卡片质感',
    '隱藏細邊框，採用柔和的純色層級卡片質感',
  );

  // Home
  String get customHomeTitleLabel =>
      _pick('Custom home title', '自定义主页标题', '自訂主頁標題');
  String get customHomeTitleHint => _pick(
    'Leave blank for AetherLink',
    '留空则显示 AetherLink',
    '留空則顯示 AetherLink',
  );
  String get heroDecorationTitle =>
      _pick('Card concentric rings', '卡片同心圆装饰', '卡片同心圓裝飾');
  String get heroDecorationSubtitle => _pick(
    'Show concentric ring artwork on the header card',
    '在顶部卡片右侧显示柔和的同心圆装饰图案',
    '在頂部卡片右側顯示柔和的同心圓裝飾圖案',
  );

  // Navigation / Bottom Bar
  String get floatingBarTitle =>
      _pick('Floating capsule bottom bar', '悬浮胶囊底部导航栏', '懸浮膠囊底部導覽列');
  String get floatingBarSubtitle => _pick(
    'Active tab expands into a primary pill; inactive tabs show icons',
    '选中项展开为主色胶囊，未选中项仅显示图标',
    '選中項展開為主色膠囊，未選中項僅顯示圖示',
  );
  String get floatingBarBlurTitle =>
      _pick('Floating bar blur', '悬浮栏毛玻璃效果', '懸浮列毛玻璃效果');
  String get floatingBarBlurSubtitle => _pick(
    'Apply translucent glass blur to the floating bar',
    '为悬浮底部导航栏启用半透明模糊质感',
    '為懸浮底部導覽列啟用半透明模糊質感',
  );
  String get navBadgeTitle => _pick('Navigation badges', '底栏计数角标', '底欄計數角標');
  String get navBadgeSubtitle => _pick(
    'Show profile count badge on the floating bar',
    '在悬浮底栏的配置文件图标上显示数量角标',
    '在懸浮底欄的設定檔圖示上顯示數量角標',
  );

  // Display & Theme package
  String get pageScaleTitle => _pick('Interface scale', '界面缩放', '介面縮放');

  String get exportThemeTitle => _pick('Export theme JSON', '导出主题配置', '匯出主題設定');
  String get exportThemeSubtitle => _pick(
    'Copy current theme settings as JSON to clipboard',
    '将当前自定义主题复制为 JSON 文本',
    '將目前自訂主題複製為 JSON 文字',
  );
  String get exportCopied =>
      _pick('Theme JSON copied to clipboard', '已复制主题配置到剪贴板', '已複製主題設定到剪貼簿');

  String get importThemeTitle => _pick('Import theme JSON', '导入主题配置', '匯入主題設定');
  String get importThemeSubtitle => _pick(
    'Paste a theme JSON exported from AetherLink',
    '粘贴导出的主题 JSON 并立即应用',
    '貼上匯出的主題 JSON 並立即套用',
  );
  String get importDialogHint =>
      _pick('Paste theme JSON here', '在此粘贴主题 JSON', '在此貼上主題 JSON');
  String get importSuccess => _pick('Theme imported', '主题已导入并生效', '主題已匯入並生效');
  String get importInvalid =>
      _pick('Invalid theme JSON format', '主题 JSON 格式无效', '主題 JSON 格式無效');

  String get resetThemeTitle =>
      _pick('Reset to default theme', '恢复默认主题', '恢復預設主題');
  String get resetThemeSubtitle => _pick(
    'Restore default colors, background, cards and navigation bar',
    '重置所有自定义颜色、背景图、卡片样式和导航栏设置',
    '重設所有自訂顏色、背景圖、卡片樣式和導覽列設定',
  );
  String get resetDone => _pick('Default theme restored', '已恢复默认主题', '已恢復預設主題');
  String get resetConfirmTitle =>
      _pick('Reset all theme settings?', '确认恢复默认主题？', '確認恢復預設主題？');
  String get resetConfirmBody => _pick(
    'This will clear your custom colors, background images, crop framing, and card style.',
    '这将清除当前自定义配色、背景图片、裁切构图与卡片样式。',
    '這將清除目前自訂配色、背景圖片、裁切構圖與卡片樣式。',
  );
  String get resetConfirmAction => _pick('Reset', '恢复默认', '恢復預設');

  // Proxy auto-configure, stability & usage guide
  String get proxyAutoTitle =>
      _pick('Proxy configuration mode', '代理配置模式', '代理設定模式');
  String get proxyAutoActiveBadge => _pick('Auto', '自动模式', '自動模式');
  String get proxyAutoCustomBadge => _pick('Manual', '手动模式', '手動模式');
  String get proxyAutoSubtitle => _pick(
    'Uses HTTP/3 with automatic HTTP/2 fallback, BBR congestion control, parallel MASQUE tunnels when supported, smart IPv4/IPv6 routing, and encrypted remote DNS for fast, stable connections.',
    '自动启用 HTTP/3 优先（弱网自动回退 HTTP/2）、BBR 拥塞控制加速、多路并发 MASQUE 通道、智能 IPv4/IPv6 选路与防泄露远端 DNS，兼顾连接速度与稳定性。',
    '自動啟用 HTTP/3 優先（弱網自動回退 HTTP/2）、BBR 壅塞控制加速、多路併發 MASQUE 通道、智慧 IPv4/IPv6 選路與防洩漏遠端 DNS，兼顧連線速度與穩定性。',
  );
  String get proxyAutoButton =>
      _pick('Auto configure (Recommended)', '自动配置（推荐）', '自動設定（推薦）');
  String get proxyAutoAlreadyOptimal =>
      _pick('Auto configuration active', '当前已启用自动配置', '目前已啟用自動設定');
  String get proxyAutoApplied => _pick(
    'Recommended stable proxy & connection settings applied',
    '已恢复推荐的自动代理与高稳定性连接配置',
    '已恢復推薦的自動代理與高穩定性連線設定',
  );
  String get proxyGuideTitle =>
      _pick('How to use proxy & outputs', '功能使用说明', '功能使用說明');
  String get proxyGuideTunnel => _pick(
    'Global VPN / Tunnel: routes all device traffic automatically after connecting — no per-app setup required.',
    '全局隧道 (VPN / TUN)：开启并连接后，整机流量自动加密转发，无需给其他软件单独设置代理。',
    '全域隧道 (VPN / TUN)：開啟並連線後，整機流量自動加密轉發，無需給其他軟體單獨設定代理。',
  );
  String get proxyGuideLocal => _pick(
    'Local SOCKS5 (127.0.0.1:1080) & HTTP (127.0.0.1:8080): point browsers, terminals, or third-party apps to these local ports.',
    '本地 SOCKS5 (127.0.0.1:1080) 与 HTTP (127.0.0.1:8080)：适合浏览器、终端或第三方客户端手动填写本机代理端口。',
    '本機 SOCKS5 (127.0.0.1:1080) 與 HTTP (127.0.0.1:8080)：適合瀏覽器、終端或第三方用戶端手動填寫本機代理連接埠。',
  );
  String get proxyGuideChain => _pick(
    'Chain Proxy: forwards traffic through WARP first and then exits via your custom proxy node.',
    '链式代理 (Chain Proxy)：流量先经过 WARP 加密通道，再由你配置的自定义节点出站。',
    '鏈式代理 (Chain Proxy)：流量先經過 WARP 加密通道，再由你設定的自訂節點出站。',
  );
  String get proxyGuideStability => _pick(
    'Stability tip: keep Auto mode enabled so HTTP/3 falls back to HTTP/2 automatically on restricted or unstable networks.',
    '稳定性建议：保持「自动模式」即可在 UDP 受限或切换网络时自动回退并恢复连接，减少断流。',
    '穩定性建議：保持「自動模式」即可在 UDP 受限或切換網路時自動回退並恢復連線，減少斷流。',
  );

  String get aboutTagline => _pick(
    'Cloudflare WARP / MASQUE client',
    'Cloudflare WARP / MASQUE 客户端',
    'Cloudflare WARP / MASQUE 用戶端',
  );

  String get aboutDisclaimerTitle =>
      _pick('Disclaimer & Acceptable Use', '免责声明与合规使用须知', '免責聲明與合規使用須知');

  List<String> get aboutDisclaimerItems => <String>[
    _pick(
      'Tool neutrality: AetherLink is an open-source network encryption and proxy client intended solely for connectivity testing, privacy protection, and technical research. It does not provide, host, or endorse any proxy servers or exit nodes.',
      '工具性质：AetherLink 为开源网络加密与代理客户端工具，仅用于网络连通性测试、隐私保护及技术学习研究，不提供、不托管也不推荐任何代理服务器或出站节点。',
      '工具性質：AetherLink 為開源網路加密與代理用戶端工具，僅用於網路連通性測試、隱私保護及技術學習研究，不提供、不託管亦不推薦任何代理伺服器或出站節點。',
    ),
    _pick(
      'Legal compliance: You must strictly comply with all applicable laws and regulations in your country or region. Any unlawful, infringing, abusive, or unauthorized use is strictly prohibited.',
      '合法合规：请严格遵守您所在国家或地区的法律法规与网络管理规定，严禁将本软件用于任何违法违规、侵权、攻击或未经授权的访问行为。',
      '合法合規：請嚴格遵守您所在國家或地區的法律法規與網路管理規定，嚴禁將本軟體用於任何違法違規、侵權、攻擊或未經授權的存取行為。',
    ),
    _pick(
      'User responsibility: You are solely responsible for all network activity, data risks, and legal consequences arising from using this software. The authors and contributors assume no direct or joint liability.',
      '责任自负：因使用或滥用本软件所产生的一切网络行为、数据风险及法律后果均由使用者自行承担，开发者与贡献者不承担任何直接或连带责任。',
      '責任自負：因使用或濫用本軟體所產生的一切網路行為、資料風險及法律後果均由使用者自行承擔，開發者與貢獻者不承擔任何直接或連帶責任。',
    ),
    _pick(
      'Third-party services: This is an independent, unofficial client not affiliated with or endorsed by Cloudflare or any third-party provider. No warranty is made regarding third-party availability, speed, or policy changes.',
      '第三方服务：本软件为独立非官方客户端，与 Cloudflare 及其他第三方服务商无隶属、合作或背书关系，不对第三方服务的可用性、速率或条款变更作出保证。',
      '第三方服務：本軟體為獨立非官方用戶端，與 Cloudflare 及其他第三方服務商無隸屬、合作或背書關係，不對第三方服務的可用性、速率或條款變更作出保證。',
    ),
    _pick(
      'Local privacy: Account credentials, routing rules, and theme settings are stored locally on your device. This software does not collect, log, or upload your personal data or browsing history.',
      '本地隐私：账号凭据、分流规则与主题设置均仅保存在您的设备本地，本软件不会收集、记录或上传您的个人身份信息或网络浏览历史。',
      '本地隱私：帳號憑證、分流規則與主題設定均僅保存在您的裝置本地，本軟體不會收集、記錄或上傳您的個人身分資訊或網路瀏覽歷史。',
    ),
  ];
}
