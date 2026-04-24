const appName = 'LantonPay';
const appAppleID = '6749543288';
const appPackageName = 'com.lantoncloud.lantonpay';
const appUriScheme = 'lanton';

const oldPaiAppScheme = 'paipay';
const oldPaiAppName = 'PAI';
const paiAppName = 'PAIEX';

/// 运行时可选环境枚举，与 [buildEnv] 区分：当前请求发往哪由 provider 决定。
class AppEnv {
  static const dev = 'dev';
  static const uat = 'uat';
  static const prod = 'prod';

  static List<String> values = [dev, uat, prod];
}

/// 编译时环境，打包时通过 -d ENV=prod 等传入，运行时不变。
const buildEnv = String.fromEnvironment('ENV', defaultValue: 'dev');
const isEnvProd = buildEnv == AppEnv.prod;
const isEnvUat = buildEnv == AppEnv.uat;
const isEnvDev = buildEnv == AppEnv.dev;

/// 按环境返回 API 根地址（用于派生 baseUrl 等）。
String apiHostForEnv(String env) => switch (env) {
  AppEnv.prod => 'https://lantonpay-api.usentus.com',
  AppEnv.uat => 'https://lantonpay-api.nppuat.com',
  _ => 'https://dev-lantonpay-api.paiops.com',
};

String h5DocBaseURLForEnv(String env) => switch (env) {
  AppEnv.prod => 'https://lantonpay-h5-docs.usentus.com',
  AppEnv.uat => 'https://lantonpay-h5-docs.nppuat.com',
  _ => 'https://dev-lantonpay-h5-docs.paiops.com',
};

const iosAppStoreURL = 'https://apps.apple.com/app/id$appAppleID';
const androidMarketURL =
    'https://play.google.com/store/apps/details?id=$appPackageName';

const chinaUnionPayWithdrawWayId = isEnvProd ? '2136' : '2067';

const aesKey = 'J03n4I0okY8cJpdE42tC8oNps2eN08cv';
const aesIV = 'V3wtaYC3WsE9AoUZ';
const builtInHosts = [
  'https://lantonpay-api.lantonpay.com',
  'https://lantonpay-api.usentus.com',
];
