/// 全局配置
const assetPath = 'assets/lanton';

const appName = 'LantonPay';
const appPackageName = 'com.newlantonpay.app';
const appUriScheme = 'lanton';

const paipayPackageName = 'com.newpaipay.app';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

final h5DocBaseURL = switch (const String.fromEnvironment('ENV')) {
  'prod' => '',
  'uat' => 'https://lantonpay-h5-docs.nppuat.com',
  _ => 'https://dev-lantonpay-h5-docs.paiops.com',
};
