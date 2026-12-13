import '../models/theme_customization.dart';

/// Localized strings for the SukiSU-Nova style theme customization UI.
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
    '配色方案、自定义背景图、卡片样式、悬浮底栏与主题包',
    '配色方案、自訂背景圖、卡片樣式、懸浮底欄與主題包',
  );

  String get previewHeader => _pick(
    'Preview · Material 3 Expressive',
    '预览 · Material 3 Expressive',
    '預覽 · Material 3 Expressive',
  );
  String get previewHint => _pick(
    'Changes update live · Tap for full-screen preview',
    '调整下方设置，预览会实时更新 · 点按可全屏查看',
    '調整下方設定，預覽會即時更新 · 點按可全螢幕查看',
  );
  String get previewFullscreenTitle =>
      _pick('Full-screen preview', '全屏预览', '全螢幕預覽');
  String get previewConnected => _pick('Connected', '工作中', '工作中');
  String get previewBadge => _pick('MASQUE', 'Built-in', 'Built-in');
  String get previewReady => _pick('Theme active', '主题已生效', '主題已生效');
  String get previewClose => _pick('Close', '关闭', '關閉');

  // 2x4 Category Grid matching SukiSU-Nova
  String get categoryColors => _pick('Colors', '颜色', '顏色');
  String get categoryColorsSummary => _pick(
    'Monet, accent color & palette style',
    'Monet、强调色与配色风格',
    'Monet、強調色與配色風格',
  );
  String get categoryBackground => _pick('Background', '背景', '背景');
  String get categoryBackgroundSummary => _pick(
    'Custom wallpaper, blur, dim & ambient glow',
    '自定义背景图、模糊度、明暗遮罩与氛围渐变',
    '自訂背景圖、模糊度、明暗遮罩與氛圍漸層',
  );
  String get categoryCards => _pick('Cards', '卡片样式', '卡片樣式');
  String get categoryCardsSummary => _pick(
    'Card opacity, corner radius & tonal borderless style',
    '卡片透明度、圆角风格与无边框色块质感',
    '卡片透明度、圓角風格與無邊框色塊質感',
  );
  String get categoryHome => _pick('Home', '首页卡片', '首頁卡片');
  String get categoryHomeSummary => _pick(
    'Custom home title & hero card decoration',
    '自定义主页标题与状态卡片装饰',
    '自訂主頁標題與狀態卡片裝飾',
  );
  String get categoryNavigation => _pick('Bottom bar', '底栏导航', '底欄導覽');
  String get categoryNavigationSummary => _pick(
    'Floating capsule bar, frosted blur & badges',
    '悬浮胶囊底栏、毛玻璃模糊与角标显示',
    '懸浮膠囊底欄、毛玻璃模糊與角標顯示',
  );
  String get categoryDisplay => _pick('Display', '界面细节', '介面細節');
  String get categoryDisplaySummary =>
      _pick('Interface text & density scaling', '界面字号与显示缩放比例', '介面字號與顯示縮放比例');
  String get categoryPresets => _pick('Presets', '快速预设', '快速預設');
  String get categoryPresetsSummary => _pick(
    'One-tap curated SukiSU-Nova style themes',
    '一键应用精选 SukiSU-Nova 风格主题方案',
    '一鍵套用精選 SukiSU-Nova 風格主題方案',
  );
  String get categoryPackage => _pick('Theme pack', '主题包', '主題包');
  String get categoryPackageSummary => _pick(
    'Export, import JSON theme or reset to default',
    '导出或导入主题配置 JSON，或恢复默认设置',
    '匯出或匯入主題設定 JSON，或恢復預設設定',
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
  String get customColor => _pick('Custom HEX', '自定义配色', '自訂配色');
  String get customColorSubtitle => _pick(
    'Set an exact HEX color seed',
    '输入精确的 HEX 十六进制色值',
    '輸入精確的 HEX 十六進位色值',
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
    ThemePaletteStyle.tonalSpot => _pick(
      'TonalSpot',
      'TonalSpot · 柔和',
      'TonalSpot · 柔和',
    ),
    ThemePaletteStyle.vibrant => _pick(
      'Vibrant',
      'Vibrant · 鲜明',
      'Vibrant · 鮮明',
    ),
    ThemePaletteStyle.expressive => _pick(
      'Expressive',
      'Expressive · 表现力',
      'Expressive · 表現力',
    ),
    ThemePaletteStyle.neutral => _pick(
      'Neutral',
      'Neutral · 中性',
      'Neutral · 中性',
    ),
    ThemePaletteStyle.monochrome => _pick(
      'Monochrome',
      'Monochrome · 单色',
      'Monochrome · 單色',
    ),
    ThemePaletteStyle.rainbow => _pick(
      'Rainbow',
      'Rainbow · 彩虹',
      'Rainbow · 彩虹',
    ),
    ThemePaletteStyle.fidelity => _pick(
      'Fidelity',
      'Fidelity · 保真',
      'Fidelity · 保真',
    ),
    ThemePaletteStyle.content => _pick(
      'Content',
      'Content · 内容',
      'Content · 內容',
    ),
    ThemePaletteStyle.fruitSalad => _pick(
      'FruitSalad',
      'FruitSalad · 撞色',
      'FruitSalad · 撞色',
    ),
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
  String get customBgPathButton => _pick('Set path', '输入路径', '輸入路徑');
  String get customBgClearButton => _pick('Remove', '清除背景', '清除背景');
  String get cropImageButton => _pick('Crop', '裁切构图', '裁切構圖');
  String get cropDialogTitle =>
      _pick('Crop & frame image', '裁切与调整构图', '裁切與調整構圖');
  String get cropDialogHint => _pick(
    'Drag to reposition and slide to zoom',
    '拖动画面调整位置，滑动下方滑块缩放比例',
    '拖曳畫面調整位置，滑動下方滑桿縮放比例',
  );
  String get cropZoomLabel => _pick('Zoom', '缩放', '縮放');
  String get cropResetLabel => _pick('Reset', '重置', '重設');
  String get homeCardBgTitle =>
      _pick('Home card background image', '首页卡片背景图', '首頁卡片背景圖');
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
    'Use SukiSU-Nova style borderless tonal surfaces',
    '隐藏细边框，采用 SukiSU-Nova 风格纯色层级卡片',
    '隱藏細邊框，採用 SukiSU-Nova 風格純色層級卡片',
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
      _pick('Hero card concentric rings', '状态卡片同心圆装饰', '狀態卡片同心圓裝飾');
  String get heroDecorationSubtitle => _pick(
    'Show SukiSU-Nova concentric ring artwork on hero cards',
    '在 Expressive 主题与关于卡片右侧显示同心圆装饰图案',
    '在 Expressive 主題與關於卡片右側顯示同心圓裝飾圖案',
  );

  // Navigation / Bottom Bar
  String get floatingBarTitle =>
      _pick('Floating capsule bottom bar', '悬浮胶囊底部导航栏', '懸浮膠囊底部導覽列');
  String get floatingBarSubtitle => _pick(
    'Active tab expands into a primary pill; inactive tabs show icons',
    '选中项展开为主色胶囊，未选中项仅显示图标（与 SukiSU-Nova 一致）',
    '選中項展開為主色膠囊，未選中項僅顯示圖示（與 SukiSU-Nova 一致）',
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
    'Show subtle badge count on Profiles tab in floating bar',
    '在悬浮底栏的配置页图标上显示数量角标',
    '在懸浮底欄的設定頁圖示上顯示數量角標',
  );

  // Display
  String get pageScaleTitle => _pick('Interface scale', '界面缩放', '介面縮放');

  // Presets
  String get presetApplied => _pick('Preset applied', '已应用预设主题', '已套用預設主題');
  String get presetNovaWarm =>
      _pick('Nova Warm Peach', 'SukiSU 暖杏暗夜', 'SukiSU 暖杏暗夜');
  String get presetNovaWarmDesc => _pick(
    'Warm peach accent, tonal borderless cards & floating capsule bar',
    '暖杏强调色、无边框色块卡片与悬浮胶囊底栏',
    '暖杏強調色、無邊框色塊卡片與懸浮膠囊底欄',
  );
  String get presetAmoledEmerald =>
      _pick('AMOLED Emerald', 'AMOLED 纯黑翠绿', 'AMOLED 純黑翠綠');
  String get presetAmoledEmeraldDesc => _pick(
    'True black OLED canvas with vibrant emerald accent',
    '纯黑省电背景搭配鲜明翠绿强调色',
    '純黑省電背景搭配鮮明翠綠強調色',
  );
  String get presetOceanExpressive =>
      _pick('Ocean Expressive', '深海表现力蓝', '深海表現力藍');
  String get presetOceanExpressiveDesc => _pick(
    'Expressive blue palette with ambient gradient wash',
    '表现力蓝配色叠加柔和氛围渐变',
    '表現力藍配色疊加柔和氛圍漸層',
  );
  String get presetSakuraGlass =>
      _pick('Sakura Translucent', '樱粉半透质感', '櫻粉半透質感');
  String get presetSakuraGlassDesc => _pick(
    'Sakura pink accent with translucent cards & frosted floating bar',
    '樱粉色主题、半透明卡片与毛玻璃悬浮底栏',
    '櫻粉色主題、半透明卡片與毛玻璃懸浮底欄',
  );

  // Theme package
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
      _pick('Smart auto-configuration', '智能自动配置与连接优化', '智慧自動設定與連線最佳化');
  String get proxyAutoActiveBadge =>
      _pick('Auto (Default)', '自动模式（默认）', '自動模式（預設）');
  String get proxyAutoCustomBadge => _pick('Custom', '已自定义', '已自訂');
  String get proxyAutoSubtitle => _pick(
    'Uses HTTP/3 + HTTP/2 auto fallback, smart IPv4/IPv6 routing, encrypted remote DNS, and safe local SOCKS5/HTTP listeners for maximum stability.',
    '默认启用自动协议回退（HTTP/3 优先、弱网自动切 HTTP/2）、智能双栈选路、防泄露远端 DNS 及本机安全回环代理，兼顾速度与长连接稳定性。',
    '預設啟用自動協定回退（HTTP/3 優先、弱網自動切 HTTP/2）、智慧雙棧選路、防洩漏遠端 DNS 及本機安全回環代理，兼顧速度與長連線穩定性。',
  );
  String get proxyAutoButton =>
      _pick('Apply auto-config (Recommended)', '一键自动配置（推荐）', '一鍵自動設定（推薦）');
  String get proxyAutoAlreadyOptimal =>
      _pick('Already on recommended auto-config', '当前已是最佳自动配置', '目前已是最佳自動設定');
  String get proxyAutoApplied => _pick(
    'Recommended stable proxy & connection settings applied',
    '已应用推荐的自动代理与高稳定性连接配置',
    '已套用推薦的自動代理與高穩定性連線設定',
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
}
