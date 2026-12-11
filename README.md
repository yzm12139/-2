# HarmonyDaily · 每日资讯助手

> 基于 HarmonyOS NEXT（API 12）的原生应用，鸿蒙开发技术综合实验项目。
> 采用规范的 SDLC 流程与 Git 协作方式管理，可直接导入 DevEco Studio 运行。

## 一、项目简介

HarmonyDaily 是一款面向在校学生的鸿蒙原生「每日资讯助手」：打开即见天气、每日一言与精选内容，支持分类浏览、详情阅读、收藏与智能问答，弱网下仍可离线浏览已缓存内容。

项目以最小工程量完整覆盖课程要求的五项技术能力：

- ArkUI 组件与 UI
- 页面数据传递与跳转、组件导航
- 状态管理
- 动画
- HTTP 网络请求

## 二、技术栈

| 项目 | 选型 |
|------|------|
| 操作系统 | HarmonyOS NEXT（API 12） |
| 开发语言 | ArkTS |
| UI 框架 | ArkUI（声明式） |
| 架构模式 | MVVM 四层架构 |
| 网络 | @ohos.net.http（超时 + 重试 + 降级） |
| 本地存储 | @ohos.data.preferences |
| 数据源 | Open-Meteo / hitokoto 公开接口 + 本地 Mock |
| 构建工具 | Hvigor |
| IDE | DevEco Studio |

## 三、目录结构

```
HarmonyDaily/
├── AppScope/                       应用全局配置
│   └── app.json5                   包名、版本、应用图标
├── entry/                          主模块
│   └── src/main/
│       ├── module.json5            模块配置、INTERNET 权限
│       ├── resources/              字符串、颜色、媒体、页面路由
│       └── ets/
│           ├── entryability/       EntryAbility 应用入口
│           ├── common/             常量、日志、持久化工具
│           ├── model/              数据模型
│           ├── service/            HttpUtil、ApiService、MockData
│           ├── components/         自定义组件
│           └── pages/              五大页面
├── docs/                           需求、方案、架构、测试文档
├── build-profile.json5             构建配置
├── oh-package.json5                包依赖声明
└── hvigorfile.ts                   构建脚本
```

## 四、快速开始

1. 安装 DevEco Studio（5.0 及以上），配置 HarmonyOS NEXT SDK（API 12）。
2. 克隆或下载本仓库：`git clone <repository-url>`
3. 用 DevEco Studio 打开项目根目录，等待依赖同步完成。
4. 连接真机或启动模拟器，点击 Run 运行。
5. 首次运行需登录华为开发者账号完成自动签名。

## 五、版本与分支

- `main`：稳定版本，仅通过合并 develop 更新。
- `develop`：开发主分支，集成各功能分支。
- `feature/*`：功能分支，如 `feature/home-page`。
- `docs/*`：文档分支/提交，如 `docs/srs-v1`。

提交信息遵循 Conventional Commits 规范：`type(scope): description`。

详见 [docs/分支与协作规范.md](docs/分支与协作规范.md)。

## 六、文档索引

| 文档 | 说明 |
|------|------|
| docs/01-软件需求规格说明书.md | IEEE 830 标准 SRS |
| docs/02-技术方案书.md | 正式技术方案 |
| docs/架构设计说明.md | 系统架构说明 |
| docs/测试用例与演示脚本.md | 测试与演示 |
| docs/实验报告.md | 最终实验报告 |

## 七、演示说明

未配置服务器或 API Key 时，应用自动降级为本地 Mock 数据与 FAQ 知识库，所有核心功能均可离线演示，不影响课堂展示。
