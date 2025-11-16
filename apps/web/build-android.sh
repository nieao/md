#!/bin/bash

# 微信 Markdown 编辑器 - Android APK 自动构建脚本

set -e

echo "========================================"
echo "微信 Markdown 编辑器 - Android APK 构建"
echo "========================================"
echo ""

# 检查 Node.js
if ! command -v node &> /dev/null; then
    echo "错误: 未找到 Node.js，请先安装 Node.js"
    exit 1
fi

# 检查 pnpm
if ! command -v pnpm &> /dev/null; then
    echo "错误: 未找到 pnpm，正在安装..."
    npm install -g pnpm
fi

# 检查 Java
if ! command -v java &> /dev/null; then
    echo "警告: 未找到 Java，构建 APK 需要 JDK 17+"
    echo "请访问 https://adoptium.net/ 下载安装"
    read -p "是否继续? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo "步骤 1/4: 安装依赖..."
cd /home/user/md
pnpm install

echo ""
echo "步骤 2/4: 构建 Web 应用..."
pnpm web build:h5-netlify

echo ""
echo "步骤 3/4: 同步到 Android 平台..."
cd apps/web
npx cap sync android

echo ""
echo "步骤 4/4: 构建 Android APK..."
cd android

if [ ! -f "./gradlew" ]; then
    echo "错误: 未找到 gradlew"
    exit 1
fi

chmod +x ./gradlew

# 构建调试版 APK
./gradlew assembleDebug

echo ""
echo "========================================"
echo "构建完成！"
echo "========================================"
echo ""
echo "APK 文件位置:"
echo "  调试版: apps/web/android/app/build/outputs/apk/debug/app-debug.apk"
echo ""
echo "安装方法:"
echo "  1. 通过 USB: adb install app/build/outputs/apk/debug/app-debug.apk"
echo "  2. 直接安装: 将 APK 传输到手机后点击安装"
echo ""
echo "注意: 调试版 APK 仅用于测试，正式发布需要构建签名的发布版"
echo "详细说明请查看: apps/web/android/BUILD_GUIDE.md"
echo ""
