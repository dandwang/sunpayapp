const appName = 'LantonPay';
const appAppleID = '6749543288';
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

const iosAppStoreURL = 'https://apps.apple.com/app/id$appAppleID';
const androidMarketURL =
    'https://play.google.com/store/apps/details?id=$appPackageName';

const isEnvProd = String.fromEnvironment('ENV') == 'prod';
const isEnvUat = String.fromEnvironment('ENV') == 'uat';
const isEnvDev = String.fromEnvironment('ENV') == 'dev';
