/// 全局配置
const isSunpay = String.fromEnvironment('ENV') != 'lanton';
const assetPath = isSunpay ? 'assets' : 'assets/lanton';

const appName = isSunpay ? 'SunPay' : 'LantonPay';
const appPackageName = 'com.demo.app.sunpay';
const appUriScheme = 'sunpay';

const paipayPackageName = 'com.demo.app.paipay';
const paipayUrlScheme = 'paipay';

enum SupportedLanguageCode {
  zh,
  en,
  km,
}

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);
