const appName = 'LantonPay';
const appPackageName = 'com.lantoncloud.lantonpay';
const appUriScheme = 'lanton';

const paipayPackageName = 'com.newpaipay.app';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

final h5DocBaseURL = switch (const String.fromEnvironment('ENV')) {
  'prod' => 'https://lantonpay-h5-docs.usentus.com',
  'uat' => 'https://lantonpay-h5-docs.nppuat.com',
  _ => 'https://dev-lantonpay-h5-docs.paiops.com',
};

const isEnvProd = String.fromEnvironment('ENV') == 'prod';
const isEnvUat = String.fromEnvironment('ENV') == 'uat';
const isEnvDev = String.fromEnvironment('ENV') == 'dev';