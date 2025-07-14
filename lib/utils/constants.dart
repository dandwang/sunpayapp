/// 全局配置
const assetPath = 'assets';

const appName = 'SunPay';
const appPackageName = 'com.newsunpay.app';
const appUriScheme = 'sunpay';

const paipayPackageName = 'com.newpaipay.app';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

final h5DocBaseURL = switch (const String.fromEnvironment('ENV')) {
  'prod' => '',
  'uat' => 'https://sunpay-h5-docs.nppuat.com',
  _ => 'https://dev-sunpay-h5-docs.paiops.com',
};
