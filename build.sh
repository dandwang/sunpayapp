#!/bin/zsh

APP_NAME="Lanton"

# 参数校验框架
TYPE=${1:-}
ENV=${2:-dev}
STORE=${3:-}

# 输入有效性验证
if [[ $# -lt 1 || $# -gt 3 ]] || \
   ! [[ "$TYPE" =~ ^(ipa|apk|aab)$ ]] || \
   ! [[ "$ENV" =~ ^(dev|uat|prod)$ ]] || \
   [[ -n "$STORE" && ! "$STORE" =~ ^(huawei)$ ]]; then
    echo "❌ 参数错误"
    echo "用法: $0 <类型> [环境] [商店]"
    echo "必选类型:"
    echo "ipa - iOS应用包 | apk - Android应用包 | aab - Android Google Play 安装包"
    echo "可选环境 (默认dev):"
    echo "dev | uat | prod"
    echo "可选商店: huawei 或留空"
    exit 1
fi

# 构建信息展示
echo "\n▨ 构建参数组合 ▨"
echo "类型: $TYPE"
echo "环境: $ENV"
echo "商店: $STORE"
echo "▨$(printf '%.0s▨' {1..20})▨"

find lib \( -name "*.g.dart" -o -name "*.freezed.dart" \) -type f -delete
echo "\n▨ 生成 i18n 文件 ▨"
dart run slang
echo "\n▨ 生成 riverpod 文件 ▨"
dart run build_runner build -d

DATE=$(date +"%Y%m%d%H%M")
# 分级处理逻辑
case $TYPE in
    ipa)
        echo "\n🤖 执行iOS构建流程"
        BUILD_DIR="build/ios/ipa"
        flutter build ipa --obfuscate --split-debug-info=build/symbol --dart-define=ENV=$ENV
        mv $BUILD_DIR/lanton.ipa $BUILD_DIR/$APP_NAME-$ENV-$DATE.ipa
        ;;
    apk)
        echo "\n📱 执行 Android apk 构建流程"
        BUILD_DIR="build/app/outputs/apk/release"
        flutter build apk --split-per-abi --obfuscate --split-debug-info=build/symbol --dart-define=ENV=$ENV --dart-define=STORE=$STORE
        mv $BUILD_DIR/app-release.apk $BUILD_DIR/$APP_NAME-$ENV-$DATE.apk
        ;;
    aab)
        echo "\n📱 执行 Android aab 构建流程"
        BUILD_DIR="build/app/outputs/bundle/release"
        flutter build appbundle --obfuscate --split-debug-info=build/symbol --dart-define=ENV=$ENV --dart-define=STORE=$STORE
        mv $BUILD_DIR/app-release.aab $BUILD_DIR/$APP_NAME-$ENV-$DATE.aab
        ;;
esac

echo "Output: $BUILD_DIR/"
DATE=$(date +"%Y-%m-%d %H:%M:%S")
echo "\n✅ 构建完成！$DATE"
exit 0
