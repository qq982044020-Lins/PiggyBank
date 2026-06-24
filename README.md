# PiggyBank - 个人存钱理财应用

一个跨平台（macOS & iOS）的个人理财应用，帮助你追踪储蓄目标、管理收支、计算 FIRE 财务自由、跟踪净资产。灵感来源于「FIRE进度」小程序。

## 功能

| 模块 | 说明 |
|------|------|
| 📊 总览仪表盘 | 净资产、月度收支、储蓄率一览 |
| 🎯 储蓄目标 | 设定储蓄目标，跟踪进度，支持多个目标并行 |
| 💰 收支记录 | 收入/支出记录，分类管理（18+ 类别），月度统计 |
| 🔥 FIRE 计算器 | 4% 法则退休计算，40 年资产增长预测图表 |
| 💎 净值追踪 | 6 类资产（现金、股票、基金、房产、加密货币等）+ 6 类负债管理 |

## 技术栈

- **框架**：Flutter 3.x
- **数据库**：SQLite (sqflite) - 完全离线，数据不上传
- **状态管理**：Provider
- **图表**：fl_chart
- **国际化**：intl
- **平台**：macOS + iOS

## 截图

> 运行后可见 5 个标签页：总览 / 目标 / 账单 / FIRE / 净值

## 快速开始

### 前置条件

- Flutter SDK 3.2+
- Xcode（macOS & iOS 构建）
- CocoaPods（iOS）

### 安装 & 运行

```bash
# 克隆仓库
git clone git@github.com:qq982044020-Lins/PiggyBank.git
cd PiggyBank

# 安装依赖
flutter pub get

# 安装 iOS 依赖
cd ios && pod install && cd ..

# 运行 macOS
flutter run -d macos

# 运行 iOS（需要连接 iPhone 或模拟器）
flutter run -d ios
```

### 构建发布版本

```bash
# macOS 应用
flutter build macos --release

# iOS（需在 Xcode 中配置签名）
flutter build ios --release
```

## 项目结构

```
lib/
├── main.dart                  # 应用入口 & 底部导航
├── models/
│   ├── savings_goal.dart      # 储蓄目标数据模型
│   ├── transaction.dart       # 交易记录数据模型
│   ├── asset.dart             # 资产数据模型
│   └── debt.dart              # 负债数据模型
├── database/
│   └── database_helper.dart   # SQLite 数据库操作（单例）
├── screens/
│   ├── home_screen.dart       # 仪表盘 - 净资产/月度收支
│   ├── savings_screen.dart    # 储蓄目标 - 进度跟踪
│   ├── transaction_screen.dart # 收支记录 - 分类管理
│   ├── fire_screen.dart       # FIRE 计算器 - 退休预测
│   └── networth_screen.dart   # 净值追踪 - 资产负债
├── providers/
│   └── app_state.dart         # 全局状态管理
└── utils/
    └── theme.dart             # Material 3 主题配置
```

## 数据库设计

4 张表，纯本地 SQLite：

- `savings_goals` - 储蓄目标（名称、目标金额、当前金额、图标、颜色、目标日期）
- `transactions` - 交易记录（类型、金额、分类、备注、日期）
- `assets` - 资产（名称、金额、类别、备注）
- `debts` - 负债（名称、金额、利率、月还款额、类别）

## 数据安全

所有数据存储在本地 SQLite 数据库中，不涉及网络传输，完全离线可用。数据文件位于应用沙盒目录。

## 许可

MIT License
