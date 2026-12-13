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

  String get entryTitle => _pick('Theme & appearance', '主题与外观', '主題與外觀');
  String get entrySubtitle => _pick(
    'Colors, AMOLED dark, floating bar, cards & theme presets',
    '配色方案、AMOLED 纯黑、悬浮底栏、卡片样式与主题导入导出',
    '配色方案、AMOLED 純黑、懸浮底欄、卡片樣式與主題匯入匯出',
  );

  String get previewTitle => _pick('Live preview', '实时预览', '即時預覽');
  String get previewConnected => _pick('Connected', '已连接', '已連線');
  String get previewReady => _pick('Theme active', '主题已生效', '主題已生效');

  String get categoryColors => _pick('Colors', '色彩', '色彩');
  String get categorySurface => _pick('Surface', '外观与卡片', '外觀與卡片');
  String get categoryNavigation => _pick('Navigation', '导航与主页', '導覽與主頁');
  String get categoryPackage => _pick('Theme package', '主题包', '主題包');

  String get colorModeTitle => _pick('Color mode', '颜色模式', '顏色模式');
  String get modeSystem => _pick('System', '跟随系统', '跟隨系統');
  String get modeLight => _pick('Light', '浅色', '淺色');
  String get modeDark => _pick('Dark', '深色', '深色');
  String get modeAmoled => _pick('AMOLED', 'AMOLED 纯黑', 'AMOLED 純黑');

  String get keyColorTitle => _pick('Key color', '主题主色', '主題主色');
  String get keyColorSubtitle => _pick(
    'Pick a preset or enter a custom HEX color',
    '选择预设配色或自定义 HEX 色值',
    '選擇預設配色或自訂 HEX 色值',
  );
  String get defaultColor => _pick('Default', '默认', '預設');
  String get customColor => _pick('Custom', '自定义', '自訂');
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

  String get paletteStyleTitle => _pick('Palette style', '调色板风格', '調色盤風格');
  String paletteStyleLabel(ThemePaletteStyle style) => switch (style) {
    ThemePaletteStyle.tonalSpot => _pick('Tonal Spot', '柔和色调', '柔和色調'),
    ThemePaletteStyle.vibrant => _pick('Vibrant', '鲜明活力', '鮮明活力'),
    ThemePaletteStyle.expressive => _pick('Expressive', '表现力', '表現力'),
    ThemePaletteStyle.neutral => _pick('Neutral', '中性极简', '中性極簡'),
    ThemePaletteStyle.monochrome => _pick('Monochrome', '单色黑白', '單色黑白'),
    ThemePaletteStyle.rainbow => _pick('Rainbow', '多彩彩虹', '多彩彩虹'),
    ThemePaletteStyle.fidelity => _pick('Fidelity', '高保真', '高保真'),
    ThemePaletteStyle.content => _pick('Content', '内容自适应', '內容自適應'),
    ThemePaletteStyle.fruitSalad => _pick('Fruit Salad', '撞色', '撞色'),
  };

  String get ambientBackgroundTitle =>
      _pick('Ambient gradient backdrop', '氛围渐变背景', '氛圍漸層背景');
  String get ambientBackgroundSubtitle => _pick(
    'Add a subtle tinted gradient glow behind pages',
    '在页面底层叠加柔和的主题色氛围渐变',
    '在頁面底層疊加柔和的主題色氛圍漸層',
  );

  String get cardOpacityTitle => _pick('Card opacity', '卡片不透明度', '卡片不透明度');
  String get cardRadiusTitle => _pick('Card corner style', '卡片圆角风格', '卡片圓角風格');
  String cardRadiusLabel(ThemeCardRadius radius) => switch (radius) {
    ThemeCardRadius.compact => _pick('Compact', '紧凑', '緊湊'),
    ThemeCardRadius.classic => _pick('Classic', '经典', '經典'),
    ThemeCardRadius.expressive => _pick('Expressive', '大圆角', '大圓角'),
  };

  String get floatingBarTitle =>
      _pick('Floating bottom bar', '悬浮底部导航栏', '懸浮底部導覽列');
  String get floatingBarSubtitle => _pick(
    'Use a floating capsule navigation bar on compact screens',
    '在手机和窄屏界面使用悬浮胶囊式底部导航栏',
    '在手機和窄螢幕介面使用懸浮膠囊式底部導覽列',
  );
  String get floatingBarBlurTitle =>
      _pick('Floating bar blur', '悬浮栏毛玻璃效果', '懸浮列毛玻璃效果');
  String get floatingBarBlurSubtitle => _pick(
    'Apply translucent glass blur to the floating bar',
    '为悬浮底部导航栏启用半透明模糊质感',
    '為懸浮底部導覽列啟用半透明模糊質感',
  );

  String get customHomeTitleLabel =>
      _pick('Custom home title', '自定义主页标题', '自訂主頁標題');
  String get customHomeTitleHint => _pick(
    'Leave blank for AetherLink',
    '留空则显示 AetherLink',
    '留空則顯示 AetherLink',
  );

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
    'Restore default colors, cards and navigation bar',
    '重置所有自定义颜色、卡片样式和导航栏设置',
    '重設所有自訂顏色、卡片樣式和導覽列設定',
  );
  String get resetDone => _pick('Default theme restored', '已恢复默认主题', '已恢復預設主題');

  String get aboutTagline => _pick(
    'Cloudflare WARP / MASQUE client',
    'Cloudflare WARP / MASQUE 客户端',
    'Cloudflare WARP / MASQUE 用戶端',
  );
}
