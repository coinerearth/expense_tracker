# Expense Tracker - 日常消费统计

一款基于 Flutter 开发的个人记账应用，支持收支记录、统计分析与数据可视化。

## 功能特性

| 模块 | 功能 |
|------|------|
| 用户认证 | 注册、登录、Token 自动续期与失效处理 |
| 支出管理 | 添加、编辑、删除支出记录；按分类筛选 |
| 收入管理 | 添加、编辑、删除收入记录 |
| 收支对比 | 收入与支出的多维度对比统计 |
| 历史记录 | 完整交易流水查询与管理 |
| 趋势图表 | 基于 fl_chart 的收支趋势可视化 |
| 天气展示 | 基于定位的实时天气信息 |
| 个人中心 | 用户信息管理与账户退出 |

## 技术栈

- **框架**: Flutter 3.x (SDK >=3.0.0)
- **状态管理**: Provider
- **网络请求**: Dio + RESTful API
- **本地存储**: SharedPreferences
- **图表**: fl_chart
- **定位/天气**: geolocator + geocoding
- **屏幕适配**: flutter_screenutil
- **UI 规范**: Material Design 3

## 项目结构

```
lib/
├── main.dart                 # 应用入口 & 主题配置
├── models/                   # 数据模型
│   ├── expense.dart          # 支出模型
│   ├── transaction.dart      # 交易模型（统一收支）
│   ├── statistics.dart       # 统计数据模型
│   ├── user.dart             # 用户模型
│   ├── weather.dart          # 天气数据模型
│   └── ...
├── pages/                    # 页面
│   ├── splash_page.dart      # 启动页
│   ├── login_page.dart       # 登录页
│   ├── register_page.dart    # 注册页
│   ├── main_shell_page.dart  # 主框架（底部导航）
│   ├── expense_page.dart     # 支出页
│   ├── income_page.dart      # 收入页
│   ├── comparison_page.dart  # 收支对比页
│   ├── history_page.dart     # 历史记录页
│   ├── trend_chart_page.dart # 趋势图表页
│   ├── me_page.dart          # 个人中心
│   └── ...
├── providers/                # 状态管理
│   ├── auth_provider.dart    # 用户认证状态
│   └── weather_provider.dart # 天气状态
├── services/                 # 网络服务
│   ├── api_service.dart      # API 封装（Dio）
│   └── weather_service.dart  # 天气服务
└── widgets/                  # 公共组件
    └── weather_widget.dart   # 天气展示组件
```

## 运行环境

- Flutter SDK: `>=3.0.0 <4.0.0`
- Dart SDK: 随 Flutter 配套
- 支持平台: Android / iOS / Web

## 快速开始

```bash
# 1. 克隆项目并进入目录
cd expense_tracker

# 2. 安装依赖
flutter pub get

# 3. 运行应用
flutter run
```

## 主题风格

采用绿色系配色方案（`#10B981`），支持 Material Design 3 组件规范：

- **主色**: 翠绿 `#10B981`
- **收入色**: 翠绿 `#10B981`
- **支出色**: 红色 `#EF4444`
- **背景色**: 浅灰 `#F8FAFC`
- **卡片圆角**: 16px
- **按钮圆角**: 14px

## 后端接口

应用通过 Dio 与后端 REST API 通信，主要接口涵盖：

- `POST /auth/login` — 登录
- `POST /auth/register` — 注册
- `GET/POST/PUT/DELETE /expenses` — 支出记录 CRUD
- `GET/POST/PUT/DELETE /incomes` — 收入记录 CRUD
- `GET /statistics` — 统计数据
- `GET /statistics/comparison` — 收支对比

## 许可证

本项目仅供学习参考使用。

## 联系方式
接Flutter开发、AI应用落地、技术架构咨询。
微信：asdfg02149
