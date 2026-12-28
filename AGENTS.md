# Agents Guide

This document provides context for AI agents modifying this repository.

## 🧠 Project Context
This project supports dual build pipelines: a raw SDK pipeline (via \`build.sh\`) and a standard Gradle pipeline (via \`gradlew\`).

## 🛠 Modification Workflow

## 🏗 Build Options
- **Raw Build**: Run \`./build.sh\` for a lightweight, no-dependency build.
- **Gradle Build**: Run \`./gradlew assembleDebug\` for a standard Android build.
1. **Java Changes**: Edit files in `src/com/antigravity/remote/`.
2. **UI Changes**: Edit XML files in `res/layout/` or `res/values/`.
3. **Manifest Changes**: Edit `AndroidManifest.xml` for permissions or activity config.
4. **Build**: Execute `./build.sh` to generate the `Antigravity-Remote.apk`.

## ⚠️ Critical Constraints
- **SDK Versions**: Min SDK 24, Target SDK 35.
- **Java Version**: Use Java 11 for compilation.
- **Resource IDs**: Since `R.java` is generated during the build, always run `./build.sh` after modifying resources to ensure ID synchronization.
- **Build Tooling**: Ensure `ANDROID_HOME` and `BUILD_TOOLS` environment variables are set correctly in the environment.
