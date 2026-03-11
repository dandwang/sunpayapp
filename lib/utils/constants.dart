const appName = 'LantonPay';
const appAppleID = '6749543288';
const appPackageName = 'com.lantoncloud.lantonpay';
const appUriScheme = 'lanton';

const paipayPackageName = 'com.newpaipay.app';
const paipayUrlScheme = 'paipay';
const paipayAppName = 'PaiPay';

/// 编译时环境，打包时通过 -d ENV=prod 等传入，运行时不变。
const buildEnv = String.fromEnvironment('ENV', defaultValue: 'dev');
const isEnvProd = buildEnv == 'prod';
const isEnvUat = buildEnv == 'uat';
const isEnvDev = buildEnv == 'dev';

const buildStore = String.fromEnvironment('STORE');
const isBuildingForHuaweiStore = buildStore == 'huawei';

/// 运行时可选环境枚举，与 [buildEnv] 区分：当前请求发往哪由 provider 决定。
enum AppEnv {
  dev,
  uat,
  prod,
}

/// 按环境返回 API 根地址（用于派生 baseUrl 等）。
String apiBaseUrlForEnv(String env) {
  return switch (env) {
    'prod' => 'https://lantonpay-api.usentus.com/app/wallet-app',
    'uat' => 'https://lantonpay-api.nppuat.com/app/wallet-app',
    _ => 'https://dev-lantonpay-api.paiops.com/app/wallet-app',
  };
}

/// 按环境返回 H5 文档根地址。
String h5DocBaseUrlForEnv(String env) {
  return switch (env) {
    'prod' => 'https://lantonpay-h5-docs.usentus.com',
    'uat' => 'https://lantonpay-h5-docs.nppuat.com',
    _ => 'https://dev-lantonpay-h5-docs.paiops.com',
  };
}

const iosAppStoreURL = 'https://apps.apple.com/app/id$appAppleID';
const androidMarketURL =
    'https://play.google.com/store/apps/details?id=$appPackageName';

const chinaUnionPayWithdrawWayId = isEnvProd ? '2136' : '2067';
