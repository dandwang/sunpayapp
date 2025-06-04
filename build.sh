#!/bin/zsh

APP_NAME="Sunpay"

# 参数校验框架
TYPE=${1:-}
ENV=${2:-dev}

# 输入有效性验证
if [[ $# -lt 1 || $# -gt 2 ]] || \
   ! [[ "$TYPE" =~ ^(ipa|apk)$ ]] || \
   ! [[ "$ENV" =~ ^(dev|uat|prod|pai)$ ]]; then
    echo "❌ 参数错误"
    echo "用法: $0 <类型> [环境]"
    echo "必选类型:"
    echo "  ipa - iOS应用包 | apk - Android应用包"
    echo "可选环境 (默认dev):"
    echo "  dev | uat | prod | pai"
    exit 1
fi

# 构建信息展示
echo "\n▨ 构建参数组合 ▨"
echo "类型: $TYPE"
echo "环境: $ENV"
echo "▨$(printf '%.0s▨' {1..20})▨"

echo "\n▨ 生成 i18n 文件 ▨"
dart run slang
echo "\n▨ 生成 riverpod 文件 ▨"
dart run build_runner build -d

# 分级处理逻辑
case $TYPE in
    ipa)
        echo "\n🤖 执行iOS构建流程"
        BUILD_DIR="build/ios/ipa"
        flutter build ipa --dart-define=ENV=$ENV
        mv $BUILD_DIR/app.ipa $BUILD_DIR/$APP_NAME-$ENV.ipa
        ;;
    apk)
        echo "\n📱 执行Android构建流程"
        BUILD_DIR="build/app/outputs/apk/release"
        flutter build apk --dart-define=ENV=$ENV
        mv $BUILD_DIR/app-release.apk $BUILD_DIR/$APP_NAME-$ENV.apk
        ;;
esac

echo "Output: $BUILD_DIR/"
echo "\n✅ 构建流程完成！"
exit 0