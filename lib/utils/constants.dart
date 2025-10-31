const appName = 'SunPay';
const appPackageName = 'net.sunpay.plc';
const appUriScheme = 'sunpay';

const paipayPackageName = 'com.newpaipay.app';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

const overlayAnimationDuration = Duration(milliseconds: 300);
const overlayAnimationWaitingDuration = Duration(milliseconds: 500);

final h5DocBaseURL = switch (const String.fromEnvironment('ENV')) {
  'prod' => 'https://sunpay-h5-docs.usentus.com',
  'uat' => 'https://sunpay-h5-docs.nppuat.com',
  _ => 'https://dev-sunpay-h5-docs.paiops.com',
};
