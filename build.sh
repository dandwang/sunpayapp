#!/bin/zsh

# 参数校验框架
TYPE=${1:-}
ENV=${2:-dev}

# 输入有效性验证
if [[ $# -lt 1 || $# -gt 2 ]] || \
   ! [[ "$TYPE" =~ ^(ipa|apk)$ ]] || \
   ! [[ "$ENV" =~ ^(dev|uat|prod|lantondev|lantonuat|lantonprod)$ ]]; then
    echo "❌ 参数错误"
    echo "用法: $0 <类型> [环境]"
    echo "必选类型:"
    echo "  ipa - iOS应用包 | apk - Android应用包"
    echo "可选环境 (默认dev):"
    echo "  dev | uat | prod | lantondev | lantonuat | lantonprod"
    exit 1
fi

APP_NAME=""
case $ENV in
    lantondev|lantonuat|lantonprod)
        APP_NAME="LantonPay"
        ;;
    *)
        APP_NAME="SunPay"
        ;;
esac

# 构建信息展示
echo "\n▨ 构建参数组合 ▨"
echo "类型: $TYPE"
echo "环境: $ENV"
echo "▨$(printf '%.0s▨' {1..20})▨"

echo "\n▨ 生成 i18n 文件 ▨"
dart run slang
echo "\n▨ 生成 riverpod 文件 ▨"
dart run build_runner build -d
echo "\n▨ 生成 splash 文件 ▨"
case $ENV in
    lantondev|lantonuat|lantonprod)
        dart run flutter_native_splash:create --path=flutter_native_splash_lanton.yaml
        echo "\n▨ 生成 icon_launcher 文件 ▨"
        dart run flutter_launcher_icons --file flutter_launcher_icons_lanton.yaml
        ;;
    *)
        dart run flutter_native_splash:create
        echo "\n▨ 生成 icon_launcher 文件 ▨"
        dart run flutter_launcher_icons
        ;;
esac

# 分级处理逻辑
case $TYPE in
    ipa)
        echo "\n🤖 执行iOS构建流程"
        BUILD_DIR="build/ios/ipa"
        flutter build ipa --obfuscate --split-debug-info=build/symbol --dart-define=ENV=$ENV
        mv $BUILD_DIR/sunpay.ipa $BUILD_DIR/$APP_NAME-$ENV.ipa
        ;;
    apk)
        echo "\n📱 执行Android构建流程"
        BUILD_DIR="build/app/outputs/apk/release"
        flutter build apk --obfuscate --split-debug-info=build/symbol --dart-define=ENV=$ENV
        mv $BUILD_DIR/app-release.apk $BUILD_DIR/$APP_NAME-$ENV.apk
        ;;
esac

echo "Output: $BUILD_DIR/"
echo "\n✅ 构建流程完成！"
exit 0