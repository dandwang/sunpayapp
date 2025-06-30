/// 全局配置
const isSunpay = !(String.fromEnvironment('ENV') == 'lantondev' ||
  String.fromEnvironment('ENV') == 'lantonuat' ||
  String.fromEnvironment('ENV') == 'lantonprod');
const assetPath = isSunpay ? 'assets' : 'assets/lanton';

const appName = isSunpay ? 'SunPay' : 'LantonPay';
const appPackageName = 'com.demo.app.sunpay';
const appUriScheme = 'sunpay';

const paipayPackageName = 'com.demo.app.paipay';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

final h5DocBaseURL = switch (const String.fromEnvironment('ENV')) {
  'lantonprod' => '',
  'lantonuat' => 'https://sunpay-h5-docs.nppuat.com',
  'lantondev' => 'https://dev-sunpay-h5-docs.paiops.com',
  'prod' => '',
  'uat' => 'https://sunpay-h5-docs.nppuat.com',
  _ => 'https://dev-sunpay-h5-docs.paiops.com',
};
