# 微信 Markdown 编辑器 - Android 版本

## 项目说明

这是微信 Markdown 编辑器的 Android 原生应用版本，使用 Capacitor 框架将 Vue.js Web 应用打包为原生 Android 应用。

## 快速开始

### 自动化构建（推荐）

使用提供的自动化脚本：

```bash
cd /home/user/md/apps/web
./build-android.sh
```

该脚本会自动完成：

1. 安装所有依赖
2. 构建 Web 应用
3. 同步到 Android 平台
4. 构建 APK 文件

### 手动构建

详细步骤请参考 [BUILD_GUIDE.md](./BUILD_GUIDE.md)

## 项目结构

```
android/
├── app/                          # Android 应用主模块
│   ├── src/
│   │   ├── main/
│   │   │   ├── assets/public/   # Web 应用资源（自动生成）
│   │   │   ├── java/            # Java/Kotlin 源代码
│   │   │   ├── res/             # Android 资源文件
│   │   │   └── AndroidManifest.xml
│   │   └── build.gradle         # 应用构建配置
│   └── capacitor.config.json    # Capacitor 配置（自动生成）
├── gradle/                       # Gradle wrapper
├── build.gradle                  # 项目构建配置
├── settings.gradle               # Gradle 设置
├── BUILD_GUIDE.md               # 详细构建指南
└── README_ANDROID.md            # 本文件
```

## 应用配置

### 应用信息

- **应用 ID**: `com.doocs.md`
- **应用名称**: 微信Markdown编辑器
- **版本号**: 1.0.0
- **最小 SDK**: 22 (Android 5.1 Lollipop)
- **目标 SDK**: 34 (Android 14)

### Capacitor 配置

配置文件位于 `/home/user/md/apps/web/capacitor.config.ts`:

```typescript
import type { CapacitorConfig } from '@capacitor/cli'

const config: CapacitorConfig = {
  appId: 'com.doocs.md',
  appName: '微信Markdown编辑器',
  webDir: 'dist'
}

export default config
```

## 开发工作流

### 1. 修改 Web 代码

```bash
cd /home/user/md/apps/web
# 编辑 src/ 目录下的文件
```

### 2. 实时预览（Web 开发模式）

```bash
pnpm web dev
# 访问 http://localhost:5173/md/
```

### 3. 构建并更新 Android

```bash
# 构建 Web 应用
pnpm web build:h5-netlify

# 同步到 Android
npx cap sync android
```

### 4. 在 Android Studio 中调试

```bash
# 打开 Android Studio
npx cap open android
```

### 5. 在设备上实时调试

```bash
# 运行应用（需要连接 Android 设备或启动模拟器）
npx cap run android
```

## 功能特性

Android 应用完整保留了 Web 版的所有功能：

- ✅ 完整 Markdown 语法支持
- ✅ 代码高亮
- ✅ 数学公式渲染 (KaTeX)
- ✅ Mermaid 图表
- ✅ PlantUML 支持
- ✅ 自定义主题样式
- ✅ 草稿本地保存
- ✅ 图片上传（支持多种图床）
- ✅ AI 助手集成
- ✅ 文件导入导出
- ✅ Ruby 注音扩展

## 权限说明

应用需要以下权限（在 `AndroidManifest.xml` 中配置）：

- `INTERNET`: 访问网络（上传图片、AI 功能等）
- `READ_EXTERNAL_STORAGE`: 读取文件（导入 Markdown 文件）
- `WRITE_EXTERNAL_STORAGE`: 写入文件（导出 Markdown 文件）

## 性能优化

### WebView 配置

应用使用 Capacitor 的优化 WebView：

- 启用硬件加速
- JavaScript 性能优化
- 本地资源缓存

### 应用大小优化

当前构建配置：

- 未启用代码混淆（调试版）
- 未启用资源压缩（调试版）

发布版可通过以下方式优化：

```gradle
buildTypes {
    release {
        minifyEnabled true
        shrinkResources true
        proguardFiles getDefaultProguardFile('proguard-android.txt')
    }
}
```

## 在微信中使用

### 场景 1: 独立应用

1. 在手机上安装 APK
2. 打开"微信Markdown编辑器"应用
3. 编辑内容
4. 复制或分享到微信

### 场景 2: 与微信集成

应用支持：

- 接收微信分享的文本
- 导出内容到微信
- 从微信图床上传图片

## 发布准备

### 1. 生成签名密钥

```bash
keytool -genkey -v -keystore md-release.keystore \
  -alias md-key -keyalg RSA -keysize 2048 -validity 10000
```

### 2. 配置签名（编辑 `app/build.gradle`）

```gradle
android {
    signingConfigs {
        release {
            storeFile file("../md-release.keystore")
            storePassword "your_store_password"
            keyAlias "md-key"
            keyPassword "your_key_password"
        }
    }
}
```

### 3. 构建发布版

```bash
./gradlew assembleRelease
```

### 4. 生成 AAB（推荐上架 Google Play）

```bash
./gradlew bundleRelease
```

## 故障排除

### Gradle 构建失败

**问题**: 网络连接错误

```
Exception in thread "main" java.net.UnknownHostException: services.gradle.org
```

**解决方案**: 配置国内镜像（编辑 `build.gradle`）

```gradle
repositories {
    maven { url 'https://maven.aliyun.com/repository/public/' }
    maven { url 'https://maven.aliyun.com/repository/google/' }
    google()
    mavenCentral()
}
```

### WebView 白屏

**问题**: 应用启动后显示白屏

**解决方案**:

1. 检查 `dist` 目录是否存在
2. 运行 `npx cap sync android`
3. 检查 `assets/public` 目录是否有内容

### 应用崩溃

**问题**: 应用启动即崩溃

**解决方案**:

1. 检查 logcat 日志: `adb logcat`
2. 确保最小 SDK 版本兼容
3. 检查权限配置

## 技术支持

- 项目主页: https://github.com/doocs/md
- Issues: https://github.com/doocs/md/issues
- Capacitor 文档: https://capacitorjs.com/docs
- Android 开发文档: https://developer.android.com

## 更新日志

### v1.0.0 (2025-11-16)

- ✨ 首次发布 Android 版本
- ✅ 集成 Capacitor 7.4.4
- ✅ 支持所有 Web 版功能
- ✅ 优化移动端体验
- ✅ 添加自动化构建脚本

## 许可证

本项目遵循原项目的开源许可证。详见主项目的 LICENSE 文件。
