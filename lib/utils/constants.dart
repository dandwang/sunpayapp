const appName = 'SunPay';
const appPackageName = 'com.demo.app.sunpay';
const appUriScheme = 'sunpay://';

const isSunpay = String.fromEnvironment('APP') != 'LantonPay';

enum SupportedLanguageCode {
  zh,
  en,
  km,
}

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);