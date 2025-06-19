const appName = 'SunPay';
const appPackageName = 'com.demo.app.sunpay';

enum SupportedLanguageCode {
  zh,
  en,
  km,
}

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

/// 全局配置
const isSunpay = String.fromEnvironment('APP') != 'LantonPay';
const assetPath = isSunpay ? 'assets' : 'assets/lanton';