#!/bin/bash
set -e

echo "====== PiggyBank 项目启动脚本 ======"
echo ""

FLUTTER_ZIP="/tmp/flutter_macos.zip"
FLUTTER_DIR="$HOME/flutter"
FLUTTER_BIN="$FLUTTER_DIR/bin/flutter"

# Step 1: Wait for Flutter download
echo "[1/5] 检查 Flutter SDK..."
if [ ! -f "$FLUTTER_BIN" ]; then
    if [ -f "$FLUTTER_ZIP" ]; then
        echo "  解压 Flutter SDK..."
        rm -rf "$FLUTTER_DIR"
        unzip -q "$FLUTTER_ZIP" -d "$HOME"
        echo "  Flutter 解压完成"
    else
        echo "  正在下载 Flutter SDK..."
        curl -L -o "$FLUTTER_ZIP" "https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_3.44.2-stable.zip"
        echo "  解压 Flutter SDK..."
        rm -rf "$FLUTTER_DIR"
        unzip -q "$FLUTTER_ZIP" -d "$HOME"
        echo "  Flutter 安装完成"
    fi
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
echo "  Flutter 版本: $(flutter --version | head -1)"

# Step 2: Create platform projects
cd /Users/lune/Code/PiggyBank
echo ""
echo "[2/5] 创建平台文件 (iOS & macOS)..."
flutter create --platforms=ios,macos --project-name piggy_bank . 2>/dev/null || true

# Step 3: Get dependencies
echo ""
echo "[3/5] 安装依赖..."
flutter pub get

# Step 4: iOS pod install
echo ""
echo "[4/5] iOS 依赖..."
cd ios && pod install 2>/dev/null || echo "  (iOS pods 可稍后手动安装)" && cd ..

# Step 5: Run
echo ""
echo "[5/5] 启动 macOS 版本..."
flutter run -d macos
