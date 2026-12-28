# Antigravity Remote

A lightweight, high-performance Android application wrapper based on WebView. This project bypasses traditional heavy build systems (like Gradle) in favor of a streamlined raw SDK build pipeline for maximum transparency and speed.

## 🚀 Features
- **Minimalist Footprint**: Zero overhead from build-system plugins.
- **Modern WebView**: Targeted for Android API 35 with support back to API 24.
- **Raw SDK Build**: Uses `aapt2`, `d8`, and `apksigner` directly.
- **Custom UI**: Custom resource definitions for a polished look and feel.

## 🛠 Build Process
The project uses a custom `build.sh` script to compile the APK:
1. **Resource Compilation**: `aapt2 compile` processed assets.
2. **Linking**: `aapt2 link` generates the unsigned APK and `R.java`.
3. **Java Compilation**: `javac` compiles sources to bytecode.
4. **Dexing**: `d8` converts `.class` files to `classes.dex`.
5. **Packaging**: `classes.dex` is injected into the APK.
6. **Optimization**: `zipalign` optimizes the binary layout.
7. **Signing**: `apksigner` applies the debug signature.


## 🛠 Build Philosophy: Raw vs Gradle

This project provides two distinct ways to compile the APK, catering to different needs:

### ⚡ Raw SDK Build (`build.sh`)
A minimalist pipeline that calls Android SDK tools directly.
- **Pros**: Extremely fast, zero overhead, no Gradle daemon, total transparency.
- **Cons**: Manual dependency management (requires manual `.jar` handling).
- **Best for**: Fast iterations on core logic, minimal environments, and learning the Android build internals.

### 📦 Gradle Build (`build.gradle`)
A standard automated build system.
- **Pros**: Automatic dependency resolution via Maven/Google, industry standard, supports complex build variants.
- **Cons**: Slower startup, higher RAM usage, abstract build process.
- **Best for**: Adding external libraries, CI/CD integration, and scaling the project.


## 📋 Requirements
- Android SDK Build-Tools
- Java JDK 11
- Python 3 (for DEX injection)
- `keytool` (for keystore management)

## 📂 Structure
- `src/`: Java source code.
- `res/`: Android resources (layouts, strings, drawables).
- `AndroidManifest.xml`: Application manifest.
- `build.sh`: The core build automation script.
