# 微信 Markdown 编辑器 - Android APK 构建指南

## 前提条件

1. **安装 JDK** (Java Development Kit)
   - 需要 JDK 17 或更高版本
   - 下载地址: https://adoptium.net/

2. **安装 Android Studio** (推荐)
   - 下载地址: https://developer.android.com/studio
   - 或者只安装 Android SDK 命令行工具

3. **配置环境变量**
   ```bash
   export ANDROID_HOME=$HOME/Android/Sdk
   export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools
   ```

## 构建步骤

### 方法1: 使用 Android Studio (推荐)

1. 打开 Android Studio
2. 选择 "Open an Existing Project"
3. 选择项目路径: `/home/user/md/apps/web/android`
4. 等待 Gradle 同步完成
5. 点击 Build > Build Bundle(s) / APK(s) > Build APK(s)
6. APK 文件将生成在: `app/build/outputs/apk/debug/app-debug.apk`

### 方法2: 使用命令行

```bash
# 进入 Android 项目目录
cd /home/user/md/apps/web/android

# 构建调试版 APK
./gradlew assembleDebug

# 构建发布版 APK (需要签名配置)
./gradlew assembleRelease
```

构建成功后，APK 文件位置：

- **调试版**: `app/build/outputs/apk/debug/app-debug.apk`
- **发布版**: `app/build/outputs/apk/release/app-release.apk`

## 签名配置 (发布版本)

发布到应用商店或正式使用前，需要对 APK 进行签名：

1. **生成密钥库**

```bash
keytool -genkey -v -keystore md-release.keystore -alias md-key -keyalg RSA -keysize 2048 -validity 10000
```

2. **配置签名** (编辑 `android/app/build.gradle`)

```gradle
android {
    ...
    signingConfigs {
        release {
            storeFile file("md-release.keystore")
            storePassword "你的密钥库密码"
            keyAlias "md-key"
            keyPassword "你的密钥密码"
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

## 更新 Web 内容

每次修改 Web 应用后，需要重新构建和同步：

```bash
# 1. 构建 Web 应用
cd /home/user/md
pnpm web build:h5-netlify

# 2. 同步到 Android
cd apps/web
npx cap sync android

# 3. 构建 APK
cd android
./gradlew assembleDebug
```

## 安装 APK

### 通过 USB 连接设备

```bash
# 安装调试版
adb install app/build/outputs/apk/debug/app-debug.apk

# 卸载已安装的应用
adb uninstall com.doocs.md
```

### 直接在手机上安装

1. 将 APK 文件传输到手机
2. 在手机上打开文件管理器
3. 找到 APK 文件并点击安装
4. 可能需要在设置中允许"安装未知来源的应用"

## 在微信中使用

1. 安装 APK 后，在手机上打开"微信 Markdown 编辑器"应用
2. 应用提供了完整的 Markdown 编辑功能
3. 可以在微信中分享编辑好的内容

## 常见问题

### Gradle 下载慢或失败

如果在中国大陆，可能需要配置镜像：

编辑 `android/build.gradle`:

```gradle
allprojects {
    repositories {
        maven { url 'https://maven.aliyun.com/repository/public/' }
        maven { url 'https://maven.aliyun.com/repository/google/' }
        google()
        mavenCentral()
    }
}
```

### 内存不足

编辑 `android/gradle.properties`:

```properties
org.gradle.jvmargs=-Xmx2048m -XX:MaxPermSize=512m
```

## 应用信息

- **应用名称**: 微信Markdown编辑器
- **包名**: com.doocs.md
- **最小 SDK**: 22 (Android 5.1)
- **目标 SDK**: 34 (Android 14)

## 技术栈

- **框架**: Capacitor (将 Web 应用打包为原生应用)
- **Web 框架**: Vue.js
- **构建工具**: Vite
- **原生平台**: Android (基于 WebView)
