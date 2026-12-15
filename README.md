# qml-component-salon

[![Release](https://img.shields.io/github/v/release/Lunkit07/qml-component-salon?label=Release&color=0176F6)](https://github.com/Lunkit07/qml-component-salon/releases/latest)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20x64-0f172a)](https://github.com/Lunkit07/qml-component-salon/releases/latest)
[![Qt](https://img.shields.io/badge/Qt-6.6.2%20MSVC%20x64-15803d)](https://www.qt.io/)

**QML 可复用业务控件库与交互式演示沙龙** —— 将 **Qt 6 原生控件能力（`SalonQt`）**、**开源 [FluentUI](https://github.com/zhuzichu520/FluentUI)（`SalonFluent`）** 与 **个人自研专业桌面工作台套件（`LunkitUI`）** 封装为业务工程可直接 `import` 复用的标准 QML 模块，并提供配套的可视化交互沙龙程序（集 **实时可编辑交互试用 + 操作指南 + 必看前置条件 + 一键复制调用代码 + API 参数速查表** 于一体）。

---

## 目录

- [下载与快速开始](#下载与快速开始)
- [一、核心特性](#一核心特性)
- [二、界面与控件效果预览](#二界面与控件效果预览)
- [三、工程目录结构](#三工程目录结构)
- [四、环境要求与技术栈](#四环境要求与技术栈)
- [五、快速构建、运行与安装包制作](#五快速构建运行与安装包制作)
- [六、在其他 QML 项目中直接集成使用（零踩坑指南）](#六在其他-qml-项目中直接集成使用零踩坑指南)
- [七、导出的可复用控件一览](#七导出的可复用控件一览)
- [八、开源致谢与第三方许可证声明](#八开源致谢与第三方许可证声明)

---

## 下载与快速开始

无需在本机安装 Qt / Visual Studio 开发环境，直接下载预编译安装包或免安装压缩包，即可完整体验 **三大控件库页签（`SalonQt` / `SalonFluent` / `LunkitUI`）** 的实时交互试用、参数调节与调用代码一键复制：

- **GitHub Releases 快捷入口**：[v1.0.0 发布页](https://github.com/Lunkit07/qml-component-salon/releases/tag/v1.0.0) · [安装版 (`Setup.exe`)](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/qml-component-salon-Setup-1.0.0.exe) · [免安装版 (`Portable.zip`)](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/qml-component-salon-Portable-1.0.0.zip) · [SHA256SUMS.txt](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/SHA256SUMS.txt) · [全部历史版本](https://github.com/Lunkit07/qml-component-salon/releases)

| 分发包类型 | 文件名 | 大小 | 适用场景与特点说明 | 下载直链 |
| :--- | :--- | :---: | :--- | :---: |
| **安装版（推荐）** | `qml-component-salon-Setup-1.0.0.exe` | ~31 MB | 按当前用户自动安装至 `%LOCALAPPDATA%\Programs\qml-component-salon`，**无需管理员权限**，可选桌面快捷方式并支持系统「设置 → 应用」标准卸载 | [下载安装版](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/qml-component-salon-Setup-1.0.0.exe) |
| **免安装便携版** | `qml-component-salon-Portable-1.0.0.zip` | ~44 MB | 纯绿色免安装压缩包，解压后双击目录内的 `qml-component-salon.exe` 即可直接运行，适合随拷随用 | [下载免安装版](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/qml-component-salon-Portable-1.0.0.zip) |
| **完整性校验文件** | `SHA256SUMS.txt` | < 1 KB | 记录上述安装版与免安装版文件的标准 SHA-256 校验值，供下载后核验文件完整性 | [查看校验值](https://github.com/Lunkit07/qml-component-salon/releases/download/v1.0.0/SHA256SUMS.txt) |

1. **安装或解压**：安装版与免安装版均已内置完整的 Qt 6.6.2 模块与 MSVC C++ 运行库；由于尚未加入商业代码签名证书，首次运行如遇 Windows SmartScreen 提示拦截，请点击提示框中的「**更多信息 → 仍要运行**」放行。
2. **更新与卸载**：安装版升级新版本时可直接运行新版 `Setup.exe` 原地覆盖安装（会自动提示并关闭正在运行的旧进程），卸载可在 Windows「设置 → 应用 → 已安装的应用」或开始菜单完成；免安装版退出程序后直接删除解压目录即可干净卸载。
3. **本地日志与隐私边界**：纯本地离线运行，无任何后台联网或遥测上报；安装版运行日志保存在 `%LOCALAPPDATA%\Lunkit\qml-component-salon\logs\qml-component-salon.log`，免安装版保存在解压目录下的 `logs\` 文件夹。
4. **SHA-256 校验（可选）**：下载后可在 PowerShell 中执行 `Get-FileHash .\qml-component-salon-Setup-1.0.0.exe -Algorithm SHA256`，与 `SHA256SUMS.txt` 中的哈希值进行核对。

系统要求：推荐 Windows 10（版本 1903 及以上）/ Windows 11 x64；三维柱状/曲面图与 3D PBR 预览需显卡驱动支持 OpenGL 2.1+（包内已附带 `opengl32sw.dll` 软件渲染兜底）。

---

## 一、核心特性

- **控件库与演示程序彻底解耦**：`controls/` 下封装独立标准 QML 模块，`gallery/` 作为真实调用方通过 `import SalonQt`、`import SalonFluent` 与 `import LunkitUI.*` 加载所有控件；被其他 CMake 工程作为子目录引入时自动只编译控件库，不编译演示主程序。
- **三轨模块按需选用**：
  - **`import SalonQt`**：基于 Qt 6 官方模块纯 QML 封装的通用业务控件库（零第三方依赖），涵盖 Excel 电子表格、可编辑数据表、三态树、日程月历、2D/3D 图表、3D 材质预览、仪表盘、手写画板及六套内置风格同屏对比等。
  - **`import SalonFluent`**：基于开源 **FluentUI** 封装的现代 Fluent Design 业务复合控件库（同时支持直接 `import FluentUI` 调用底层原子组件），涵盖分页数据表、多列组织树、动态多标签页、聚光灯新手引导、瀑布流、Chart.js 动态图表、高频实时监控曲线、二维码/验证码/水印及全局亮暗换肤等。
  - **`import LunkitUI.*`**：个人迭代沉淀的专业桌面工作台 UI 套件（含 `Controls` / `Components` / `Popup` / `Views` 子模块，共 70+ 原子与复合组件），涵盖多态按钮与悬浮气泡、对齐标签参数表单、「上层绑定 ⇄ 手动输入」双模参数行、拼音/简拼模糊高亮搜索下拉、多条件逻辑表达式编辑器、四态弹窗体系及支持叶子递归筛选的多级树与虚拟化表格。
- **所见即所得的交互式文档**：演示沙龙中的每一页均统一采用 `ControlShowcase` 容器，支持在界面上直接增删改数据进行实时交互、查看底部信号事件反馈、一键复制最小可用 QML 调用代码及查阅公开属性/方法/信号表。
- **开箱即用的构建与自动化支持**：内置 VSCode 全量/增量构建、自动 `windeployqt` 依赖打包与一键调试配置，主程序支持命令行直达指定页面、自动截图与定时退出。

---

## 二、界面与控件效果预览

主程序采用清晰的**三色文件夹页签导航**，将 **页签一：`SalonQt`（绿色 · Qt 官方原生）**、**页签二：`SalonFluent`（紫色 · 开源 FluentUI）** 与 **页签三：`LunkitUI`（蓝色 · 个人自研桌面工作台套件）** 同屏组织，点击任意截图可查看高清大图：

### 三大模块页签核心表格控件同屏对比（`SalonQt` vs `SalonFluent` vs `LunkitUI`）

| 页签一：`SalonQt` · Excel 电子表格 (`CsExcelTable`) | 页签二：`SalonFluent` · Fluent 高级数据表 (`FluSheetTable`) | 页签三：`LunkitUI` · 规则配置表与虚拟化表格 (`LkDataTable` / `LkTableView`) |
| :---: | :---: | :---: |
| ![CsExcelTable 电子表格控件](docs/screenshots/qt-excel-table.png) | ![FluSheetTable Fluent 数据表控件](docs/screenshots/fluent-sheet-table.png) | ![LkTableViewsPage 规则表与虚拟化表格控件](docs/screenshots/lunkit-table-views.png) |

### 页签一：`import SalonQt` —— Qt 官方原生扩展控件精选

| 2D 统计图表 (`CsChartView`) | 3D 立体柱状与曲面图 (`CsBars3DView`) |
| :---: | :---: |
| ![CsChartView 2D 统计图表](docs/screenshots/qt-2d-charts.png) | ![CsBars3DView 3D 柱状图](docs/screenshots/qt-3d-datavis.png) |
| **3D PBR 材质与光影预览台 (`CsModel3DViewer`)** | **Qt 6 六套内置控件风格同屏对比 (`CsStyleCompareBoard`)** |
| ![CsModel3DViewer 3D 材质预览](docs/screenshots/qt-3d-model.png) | ![CsStyleCompareBoard 六套风格对比](docs/screenshots/qt-style-compare.png) |

### 页签二：`import SalonFluent` —— 开源 FluentUI 现代风格控件精选

| Chart.js 动态统计图表 (`FluBizChart`) | 双通道高频实时性能监控曲线 (`FluLiveMonitor`) |
| :---: | :---: |
| ![FluBizChart 动态统计图表](docs/screenshots/fluent-biz-charts.png) | ![FluLiveMonitor 实时性能监控曲线](docs/screenshots/fluent-live-monitor.png) |
| **二维码 / 验证码 / 防截屏水印 / 轮播 (`FluQrCard` 等)** | **全局亮暗换肤与 1400+ 矢量图标选择器 (`FluThemePanel` / `FluIconPicker`)** |
| ![FluMediaPage 二维码验证码水印轮播](docs/screenshots/fluent-media-tools.png) | ![FluThemePage 换肤与图标选择器](docs/screenshots/fluent-theme-icons.png) |

### 页签三：`import LunkitUI.*` —— LunkitUI 专业桌面工作台套件精选

| 流程节点「上层绑定 ⇄ 手动输入」双模参数行 (`LkUpperInputRow`) | 多选、三级参数级联与拼音/简拼模糊高亮搜索下拉 (`LkCascadeComboBox` / `LkSearchComboBox`) |
| :---: | :---: |
| ![LkUpperInputPage 双模参数行](docs/screenshots/lunkit-upper-input.png) | ![LkComboSearchPage 级联与拼音搜索下拉](docs/screenshots/lunkit-combo-search.png) |
| **折叠抽屉分栏与多条件规则逻辑表达式编辑器 (`LkDrawerRect` / `LkLogicEditor`)** | **支持叶子关键字递归过滤的多级工具树与列表 (`LkTreeView` / `LkListView`)** |
| ![LkLayoutSettingsPage 抽屉分栏与逻辑表达式编辑器](docs/screenshots/lunkit-layout-logic.png) | ![LkTreeListViewsPage 多级树与列表](docs/screenshots/lunkit-tree-list.png) |

---

## 三、工程目录结构

```text
qml-component-salon/
├── CMakeLists.txt                 # 顶层 CMake 构建配置（自动识别顶层构建 / 子目录引入）
├── README.md                      # 项目说明文档与开源声明
├── docs/
│   └── screenshots/               # README 控件效果预览高清截图
├── src/
│   ├── main.cpp                   # 演示沙龙主程序入口（日志、CLI 参数、FluentUI / LunkitUI 注册）
│   ├── version.h                  # 全局唯一版本号与产品元数据配置（CMake / C++ / RC / 安装包共用）
│   ├── version.rc                 # Windows EXE 图标与右键「属性 -> 详细信息」资源文件
│   └── app.ico                    # 多分辨率高清应用程序与安装包图标
├── packaging/
│   └── installer.iss              # Inno Setup 6 安装包脚本（当前用户免权限安装 + LZMA2 固实压缩）
├── controls/                      # 【核心产出】可被外部项目直接复用的标准 QML 模块
│   ├── SalonQt/                   # 模块 1：import SalonQt（基于 Qt 官方模块封装）
│   │   ├── CMakeLists.txt
│   │   └── Cs*.qml                # Excel 表格、数据表、树、日历、图表、3D 等业务控件
│   ├── SalonFluent/               # 模块 2：import SalonFluent（基于开源 FluentUI 封装）
│   │   ├── CMakeLists.txt
│   │   └── Flu*.qml               # Fluent 表格、部门树、多标签导航、实时曲线、水印等控件
│   └── LunkitUI/                  # 模块 3：import LunkitUI.*（专业桌面工作台 UI 套件）
│       ├── CMakeLists.txt
│       ├── assets/                # 内嵌矢量图标与汉字转拼音词库资源
│       ├── include/ & src/        # C++ 树形/模糊筛选代理模型与拼音转换引擎
│       └── qml/                   # CustStyle 单例及 Controls / Components / Popup / Views 四大子模块
├── gallery/                       # 交互式控件沙龙演示界面（URI: ComponentSalon）
│   ├── Main.qml                   # 主窗口（三色分页切换 SalonQt / SalonFluent / LunkitUI）
│   ├── GalleryTab.qml             # 分组导航栏 + 关键字实时搜索 + 异步页面加载器
│   ├── ControlShowcase.qml        # 统一演示外壳（交互试用区 + 说明 + 前置条件 + 代码复制 + API 表）
│   └── pages/
│       ├── qt/                    # SalonQt 模块 17 个分类交互演示页
│       ├── fluent/                # SalonFluent 模块 12 个分类交互演示页
│       └── lunkit/                # LunkitUI 模块 12 个分类交互演示页
├── 3rdparty/
│   └── FluentUI/                  # 第三方开源库 QML FluentUI (MIT License)
│       ├── License                # FluentUI MIT 许可证原文
│       ├── THIRD_PARTY_COPYRIGHT.txt
│       └── src/                   # FluentUI C++/QML 源码（静态库方式编译集成）
├── .github/
│   └── workflows/
│       └── release.yml            # GitHub Actions 云端自动构建与推送 v* 标签自动发布 Release 工作流
└── .vscode/
    ├── launch.json                # F5 调试配置（qml-component-salon Release）
    ├── tasks.json                 # 全量构建 / 增量构建 / 清理 / 运行任务
    └── scripts/                   # PowerShell 自动化构建与部署脚本
        ├── env.ps1                # 集中式工具链路径与版本号读取配置（换机仅需修改此文件）
        ├── build.ps1              # CMake 配置 + Ninja 并行编译
        ├── install.ps1            # cmake --install + windeployqt + MSVC CRT 部署
        ├── package.ps1            # 一键生成 Setup.exe 安装包、Portable.zip 免安装包与 SHA256SUMS.txt
        └── clean.ps1              # 构建、安装与打包目录清理
```

---

## 四、环境要求与技术栈

| 项目 | 当前工程配置 | 说明 |
| --- | --- | --- |
| **操作系统** | Windows 10 / 11 x64 | 跨平台源码结构，`.vscode/scripts` 部署脚本针对 Windows 定制 |
| **Qt 版本** | `Qt 6.6.2 msvc2019_64`（最低要求 `Qt 6.6`） | 控件库依赖 `Core` `Gui` `Widgets` `Qml` `Quick` `QuickControls2` `Svg` `PrintSupport` `Core5Compat`；演示程序及 2D/3D 图表额外需要 `Charts` `DataVisualization` `Quick3D` |
| **C++ 编译器** | `MSVC 2019 v142 x64`（C++17，`/utf-8`） | 兼容 MSVC 2019 / 2022（需与所安装的 Qt 6 MSVC 套件匹配） |
| **构建工具** | `CMake ≥ 3.21` + `Ninja` | 默认使用 Qt Creator 自带 CMake 与 Ninja |
| **默认渲染与控件风格** | `QQuickStyle("Basic")` + `OpenGL` | 使用 `Basic` 风格保证自定义外观一致性；启用 OpenGL 渲染后端以支持 `Qt DataVisualization` 三维图表 |

---

## 五、快速构建、运行与安装包制作

### 1. 使用 VSCode 一键构建与运行（推荐）

1. 使用 VSCode 打开本项目根目录 `qml-component-salon`。
2. 如本机 Qt / Visual Studio / CMake / Ninja 安装路径与默认配置不同，打开 [`.vscode/scripts/env.ps1`](.vscode/scripts/env.ps1) 修改顶部的路径变量（全工程仅此一处硬编码路径）：
   - `$Cmake`、`$Ninja`、`$QtDir`、`$VsDevCmd`、`$ClExe`、`$Vs2019CrtDir`
3. 常用快捷键与任务（`Ctrl+Shift+P` → `Tasks: Run Task`）：
   - **按 `F5`**：默认执行 `qml-component-salon (Release)`，自动增量构建后启动程序。
   - **按 `Ctrl+Shift+B`**（`构建: 增量构建 (Release)`）：首次自动完成 CMake 配置，之后仅编译改动文件并增量更新部署目录。
   - **`构建: 全量构建 (Release)`**：清空 `build-ninja/release` 与 `install/ninja-release`，完整执行配置、编译、安装及 `windeployqt` 依赖打包。
   - **`构建: 清理 (Release)`**：清理 Release 构建缓存与安装产物。
   - **`运行: qml-component-salon (Release)`**：增量构建后直接运行独立部署包 `install/ninja-release/bin/qml-component-salon.exe`（不挂载调试器）。
   - **`打包: 生成发布安装包 (Release)`**：全量构建并一键在 `dist/` 目录产出 `Setup.exe` 安装版、`Portable.zip` 免安装版与 `SHA256SUMS.txt`。

### 2. 使用命令行（CMake + Ninja）构建

在已加载 MSVC x64 环境的终端（如 *x64 Native Tools Command Prompt for VS 2019/2022*）中执行：

```powershell
# 1. 配置工程
cmake -S . -B build-ninja/release -G Ninja `
  -DCMAKE_BUILD_TYPE=Release `
  -DCMAKE_PREFIX_PATH="E:/soft/QtCreator/6.6.2/msvc2019_64" `
  -DCMAKE_INSTALL_PREFIX="install/ninja-release"

# 2. 并行编译
cmake --build build-ninja/release --parallel

# 3. 安装（输出可执行文件至 install/ninja-release/bin，输出 QML 模块至 install/ninja-release/qml）
cmake --install build-ninja/release
```

### 3. 演示程序命令行参数

`qml-component-salon.exe` 支持以下可选启动参数（便于自动化巡检、页面直达测试与截图归档）：

| 参数 | 示例 | 说明 |
| --- | --- | --- |
| `--version` / `-v` | `--version` | 输出当前程序版本号（与 `src/version.h` 及安装包版本严格一致） |
| `--page <相对路径>` | `--page pages/qt/ExcelTablePage.qml` | 启动后自动切换到对应模块页签并打开指定演示页 |
| `--quit-after <毫秒>` | `--quit-after 3000` | 启动指定毫秒数后自动退出程序 |
| `--screenshot <PNG路径>` | `--screenshot ./preview.png` | 配合 `--quit-after` 在退出前将主窗口画面保存为 PNG |
| `--log <文件路径>` | `--log ./run.log` | 指定日志输出路径（便携版默认 `<exe目录>/logs/`，安装版默认 `%LOCALAPPDATA%/Lunkit/qml-component-salon/logs/`） |

### 4. 一键制作发布安装包（`Setup.exe` + `Portable.zip`）

打包依赖 **Inno Setup 6**（可通过 `winget install --id JRSoftware.InnoSetup -e` 安装），执行以下命令（或在 VSCode 中运行任务 `打包: 生成发布安装包 (Release)`）：

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\.vscode\scripts\package.ps1
```

打包完成后将在 `dist/` 目录下生成可直接上传至 GitHub Releases 的三个标准发布文件：

- `qml-component-salon-Setup-1.0.0.exe`（Inno Setup 单文件安装包，LZMA2 极限压缩）
- `qml-component-salon-Portable-1.0.0.zip`（免安装绿色压缩包，内含 `portable.flag`）
- `SHA256SUMS.txt`（所有发布文件的 SHA-256 哈希清单）

> **版本升级与自动发版说明**：全工程采用单一版本源，后续发布新版本只需修改 [`src/version.h`](src/version.h) 中的 `APP_VER_MAJOR / MINOR / PATCH`（并同步更新 README 下载链接版本号）：
> - **本地发版**：运行 `package.ps1` 一键生成 `dist/` 下的三个文件并上传至 GitHub Releases。
> - **云端自动发版**：推送匹配的 Git 标签（如 `git tag v1.0.0 && git push origin v1.0.0`），[`.github/workflows/release.yml`](.github/workflows/release.yml) 会自动在云端完成 Qt 6.6.2 编译、打包并创建附带全部安装包的 GitHub Release。

---

## 六、在其他 QML 项目中直接集成使用（零踩坑指南）

本仓库对外导出三大业务控件模块体系（以及底层 `FluentUI` 模块）：

- **`import SalonQt`**：基于 Qt 6 官方原生模块纯 QML 封装的通用控件库（内部已显式锁定 `QtQuick.Controls.Basic`，不受宿主默认外观风格影响）。
- **`import SalonFluent`**：基于开源 `FluentUI`（C++ 静态库 + QML）封装的现代 Fluent Design 风格业务控件库（同时也可 `import FluentUI` 直接使用底层原子组件）。
- **`import LunkitUI.*`**：专业桌面工作台 UI 控件套件（含 `LunkitUI`、`LunkitUI.Controls`、`LunkitUI.Components`、`LunkitUI.Popup`、`LunkitUI.Views` 五个子模块，内部同样已显式锁定 `QtQuick.Controls.Basic`）。

### 0. 三种集成方式适用范围速览

| 集成方式 | `SalonQt`（22 个常规控件） | `SalonQt`（4 个特殊控件） | `SalonFluent`（17 个控件） | `LunkitUI.*`（70+ 控件） |
| --- | :---: | :---: | :---: | :---: |
| **方式 A：CMake `add_subdirectory`** | ✅ 直接可用 | ✅ 按需补充对应 Qt 模块与 `main.cpp` 配置 | ✅ **唯一推荐**（一行链接 `SalonFluentplugin`） | ✅ **唯一推荐**（一行链接 `LunkitUIplugin` + `LunkitUI::registerTypes`） |
| **方式 B：`QML_IMPORT_PATH` / `qml.exe -I`** | ✅ 免编译直接可用 | ✅ 需加对应启动参数（见下方表） | ❌ 不适用（`FluentUI` 默认静态编译） | ❌ 不适用（含 C++ 代理模型与静态 QRC 资源） |
| **方式 C：直接复制 `.qml` 源文件** | ✅ 单文件直拷即用 | ✅ `CsStyleCompareBoard` 需拷 7 个文件；图表/3D 需满足宿主配置 | ❌ 不适用（依赖 `FluentUI` C++ 类型） | ❌ 不适用（依赖 C++ 模型/拼音工具与 `CustStyle` 单例） |

---

### 方式 A：作为 CMake 子目录引入（推荐 · 支持全部控件）

当本仓库通过 `add_subdirectory` 被主项目引入时，`CMakeLists.txt` 会自动检测到 `PROJECT_IS_TOP_LEVEL=OFF`（即 `COMPONENT_SALON_BUILD_GALLERY=OFF`），**仅构建控件库模块，不会编译演示主程序 `qml-component-salon.exe`**，并自动将模块路径注入父工程 `QML_IMPORT_PATH`。

**1. 主工程 `CMakeLists.txt` 完整最小模板：**

```cmake
cmake_minimum_required(VERSION 3.21)
project(YourApp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.6 REQUIRED COMPONENTS
    Core Gui Widgets PrintSupport Qml Quick QuickControls2 Svg Core5Compat
    # 若使用 SalonQt 中的 CsChartView / CsBars3DView / CsModel3DViewer，按需取消下方对应模块注释：
    # Charts DataVisualization Quick3D
)
qt_standard_project_setup(REQUIRES 6.6)

# 1) 引入 qml-component-salon（自动导出 QML_IMPORT_PATH 到当前作用域，必须放在 qt_add_qml_module 之前）
add_subdirectory(3rdparty/qml-component-salon)

qt_add_executable(YourApp src/main.cpp)
qt_add_qml_module(YourApp
    URI YourModule
    VERSION 1.0
    QML_FILES Main.qml
)

# 2) 按需链接控件模块（静态插件、全部子模块、头文件目录与宏定义均自动传递）
target_link_libraries(YourApp PRIVATE
    SalonQtplugin        # 使用 import SalonQt 控件时链接
    SalonFluentplugin    # 使用 import SalonFluent / import FluentUI 控件时链接（已自动包含 fluentuiplugin）
    LunkitUIplugin       # 使用 import LunkitUI.* 控件时链接（已自动包含 Controls/Components/Popup/Views 全部子模块与 Core5Compat）

    # 若使用了以下三个可视化/3D 控件，按需补充链接对应官方模块：
    # Qt6::Widgets Qt6::Charts          # CsChartView 必配
    # Qt6::DataVisualization            # CsBars3DView 必配
    # Qt6::Quick3D                      # CsModel3DViewer 必配
)
```

**2. 主工程 `src/main.cpp` 零踩坑标准模板：**

```cpp
#include <QApplication>          // 使用 SalonFluent 或 CsChartView 时必须用 QApplication（不可用 QGuiApplication！）
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <LunkitUI/LunkitUI.h>   // 若链接了 LunkitUIplugin，引入此头文件以初始化内嵌图标与拼音词库

int main(int argc, char *argv[])
{
    // [必配 1] 使用 SalonFluent / FluentUI 时必须设置为 Basic 风格，避免 Windows 原生风格报自定义背景警告
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    // [按需 2] 仅在使用 CsBars3DView（QtDataVisualization 3D 柱状/曲面图）时必须开启 OpenGL 后端
    QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL);

    QApplication app(argc, argv);
    QQmlApplicationEngine engine;

    // [必配 3] 若使用了 LunkitUI.* 模块，调用一次以挂载 qrc:/LunkitUI 图标/拼音资源并注入上下文工具
    LunkitUI::registerTypes(&engine);

    engine.loadFromModule("YourModule", "Main");
    if (engine.rootObjects().isEmpty())
        return -1;
    return app.exec();
}
```

**3. 在主工程 `Main.qml` 中直接 `import` 使用（推荐使用 `ApplicationWindow` 作为根窗口以完整支持弹窗/抽屉遮罩）：**

```qml
import QtQuick
import QtQuick.Controls.Basic
import SalonQt
import SalonFluent

ApplicationWindow {
    width: 960
    height: 600
    visible: true

    CsExcelTable {
        anchors.fill: parent
        rows: 20
        columns: 8
    }
}
```

---

### 方式 B：通过 `QML_IMPORT_PATH` 免编译加载（适用于 `SalonQt` 模块）

执行一次本项目构建安装后，`install/ninja-release/qml/SalonQt/` 已自动转换为纯 QML 目录模块，外部项目无需编译本仓库 C++ 代码即可加载：

```cpp
// C++ 宿主程序中添加 QML 模块搜索路径
engine.addImportPath("D:/code/demo/qml-component-salon/install/ninja-release/qml");
```

也可在命令行直接使用 Qt 自带的 `qml.exe` 运行任意复制出的 `SalonQt` 示例代码（所有演示页示例代码均已预设默认宽高，保存为独立 `.qml` 文件即可直接预览）：

```powershell
# 1) 预览常规 SalonQt 控件（以及已安装 Quick3D 时的 CsModel3DViewer）：
E:\soft\QtCreator\6.6.2\msvc2019_64\bin\qml.exe -I D:\code\demo\qml-component-salon\install\ninja-release\qml YourPage.qml

# 2) 预览 CsChartView（必须加 --apptype widget 启用 QApplication）：
E:\soft\QtCreator\6.6.2\msvc2019_64\bin\qml.exe --apptype widget -I D:\code\demo\qml-component-salon\install\ninja-release\qml YourChartPage.qml

# 3) 预览 CsBars3DView（必须设 QSG_RHI_BACKEND=opengl 启用 OpenGL 渲染）：
$env:QSG_RHI_BACKEND = "opengl"
E:\soft\QtCreator\6.6.2\msvc2019_64\bin\qml.exe -I D:\code\demo\qml-component-salon\install\ninja-release\qml Your3DPage.qml
```

---

### 方式 C：直接复制 `.qml` 源文件到外部工程（适用于 `SalonQt` 模块）

如果你只想取用 `SalonQt` 中的某几个控件、不想引入整个仓库：
1. 从 `controls/SalonQt/` 下复制对应控件的 `.qml` 文件到你项目的 QML 同级目录（每个控件演示页的**“二、工程接入方式与必看前置条件”**卡片中均列出了精确的源文件路径）。
2. 将演示页复制出的 QML 示例代码顶部的 `import SalonQt` 一行删掉即可直接运行。
3. **唯一多文件例外**：复制 `CsStyleCompareBoard.qml` 时，需将同目录下的 6 张子风格卡片（`CsStyleBasicCard.qml`、`CsStyleFusionCard.qml`、`CsStyleMaterialCard.qml`、`CsStyleUniversalCard.qml`、`CsStyleImagineCard.qml`、`CsStyleWindowsCard.qml`）共 **7 个文件**一起复制到同一目录。

---

### 特殊控件硬性前置条件速查表（避坑必看）

除下表列出的特殊项外，`SalonQt` 其余 **22 个常规业务控件**均无任何特殊 `main.cpp` 或扩展模块要求，三种方式均可零配置即插即用：

| 控件 / 模块 | 硬性前置条件 | 未满足时的现象 | 解决方案 |
| --- | --- | --- | --- |
| **`CsChartView`** (`SalonQt`) | ① 链接 `Qt6::Widgets` `Qt6::Charts`<br>② `main.cpp` 必须用 **`QApplication`** | 使用默认 `QGuiApplication` 时创建图表直接崩溃 | `main.cpp` 改用 `QApplication`；`qml.exe` 加 `--apptype widget` |
| **`CsBars3DView`** (`SalonQt`) | ① 安装并链接 `Qt6::DataVisualization`<br>② 窗口创建前强制开启 **OpenGL** | Windows 默认 D3D11 后端下直接崩溃或黑屏 | `QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL)` 或 `QSG_RHI_BACKEND=opengl` |
| **`CsModel3DViewer`** (`SalonQt`) | 安装并链接/部署 **`Qt6::Quick3D`** | 报 `module "QtQuick3D" is not installed` | Qt 安装器勾选 `Qt Quick 3D`，打包时由 `windeployqt` 扫描部署 |
| **`CsStyleCompareBoard`** (`SalonQt`) | 单拷 `.qml` 时需连同 **6 个 `CsStyle*Card.qml`** 共 7 个文件一起复制 | 只拷单文件报 `CsStyleBasicCard is not a type` | 拷齐 7 个文件，或整模块 `import SalonQt` |
| **`Flu*` 全部 17 个控件** (`SalonFluent`) | ① CMake 链接 **`SalonFluentplugin`**<br>② `main.cpp` 用 **`QApplication`** + **`QQuickStyle::setStyle("Basic")`** | 单拷 `.qml` 或 `qml.exe` 报 `FluentUI is not installed`；未设 `Basic` 报原生样式自定义警告 | 按上方**方式 A** CMake 模板接入 |
| **`Lk*` 全部 70+ 控件** (`LunkitUI.*`) | ① 安装 `Qt6::Core5Compat` 并链接 **`LunkitUIplugin`**<br>② `main.cpp` 调用 **`LunkitUI::registerTypes(&engine)`** | 未调用 `registerTypes` 时图标资源 `qrc:/LunkitUI/...` 与拼音检索不可用 | 按上方**方式 A** CMake 模板一行链接并初始化 |

---

## 七、导出的可复用控件一览

### 1. `import SalonQt` 模块（`controls/SalonQt/`，仅依赖 Qt 官方模块）

| 分类 | 控件名称 | 核心功能说明 | 对应交互演示与文档页 |
| --- | --- | --- | --- |
| **表格 / 数据** | `CsExcelTable` | Excel 电子表格：单击/双击/按键直接编辑、行列增删、单元格配色、合并拆分、求和公式、CSV 导出 | `gallery/pages/qt/ExcelTablePage.qml` |
| **表格 / 数据** | `CsDataTable` | 可编辑业务数据表：新增行、双击或弹窗修改、彩色状态胶囊点击切换、表头排序、关键字过滤 | `gallery/pages/qt/DataTablePage.qml` |
| **表格 / 数据** | `CsTreeView` | 多级树形控件：新增子节点、重命名、删除节点、父子三态复选框双向级联、关键字搜索 | `gallery/pages/qt/TreeViewPage.qml` |
| **表格 / 数据** | `CsTodoList` / `CsCardGrid` | 待办事项列表（新增、双击改字、勾选划线、置顶/删除）与自适应分类卡片网格 | `gallery/pages/qt/ListGridPage.qml` |
| **基础控件** | `CsStyledButton` / `CsOptionGroup` | 多语义主题色按钮（支持异步转圈加载、长按防误触确认）与单选/多选胶囊选择组 | `gallery/pages/qt/ButtonsPage.qml` |
| **基础控件** | `CsLabeledInput` / `CsRangeBar` | 带手机号/邮箱/必填实时校验提示的表单输入框与双滑块数值区间选择器 | `gallery/pages/qt/FormInputsPage.qml` |
| **基础控件** | `CsRingProgress` / `CsStepBar` | 平滑动画圆环进度仪表与横向流程步骤条（支持步骤跳转与动态改名） | `gallery/pages/qt/ProgressStepsPage.qml` |
| **基础控件** | `CsScheduleCalendar` | 月历日程表：按日期增删改日程事项，自动渲染彩色日程圆点标记 | `gallery/pages/qt/CalendarPage.qml` |
| **容器 / 导航** | `CsSideNavView` / `CsStepStack` | 可折叠左侧图标导航栏（支持动态增删菜单）与分步引导平滑转场向导栈容器 | `gallery/pages/qt/NavigationPage.qml` |
| **容器 / 导航** | `CsToast` / `CsFormDialog` | 顶部自动消失轻提示消息条与通用表单输入模态对话框 | `gallery/pages/qt/PopupsPage.qml` |
| **容器 / 导航** | `CsSplitWorkspace` / `CsTagFlow` | 三栏可拖拽调宽分割工作区容器与可动态增删的流式自动换行标签云 | `gallery/pages/qt/LayoutsPage.qml` |
| **图表 / 可视化** | `CsChartView` | 2D 统计图表（柱状图 / 折线图 / 面积图 / 饼图一键切换）**【需 `QApplication` + `Qt6::Charts`】** | `gallery/pages/qt/ChartsPage.qml` |
| **图表 / 可视化** | `CsBars3DView` | 3D 立体柱状图与 3D 曲面图（360° 旋转缩放与实时改数）**【需 `OpenGL` + `Qt6::DataVisualization`】** | `gallery/pages/qt/DataVis3DPage.qml` |
| **图表 / 可视化** | `CsModel3DViewer` | 3D 几何体与 PBR 金属/粗糙度材质灯光交互预览台 **【需 `Qt6::Quick3D`】** | `gallery/pages/qt/Model3DPage.qml` |
| **图表 / 可视化** | `CsSpeedGauge` / `CsSketchPad` | 平滑摆针圆弧仪表盘（超限变红预警）与支持多色画笔、逐笔撤销的电子手写签名画板 | `gallery/pages/qt/GaugeSketchPage.qml` |
| **效果 / 风格** | `CsEffectCard` / `CsConfettiBox` | 实时阴影/毛玻璃模糊/色调滤镜特效卡片与庆祝彩纸粒子发射盒 | `gallery/pages/qt/EffectsPage.qml` |
| **效果 / 风格** | `CsStyleCompareBoard` | `Basic` / `Fusion` / `Material` / `Universal` / `Imagine` / `Windows` 六套内置控件风格同屏对比看板 **【单拷需含 6 个 `CsStyle*Card.qml`】** | `gallery/pages/qt/StyleComparePage.qml` |

### 2. `import SalonFluent` 模块（`controls/SalonFluent/`，需 CMake 链接 `SalonFluentplugin` + `QApplication` + `Basic` 风格）

| 分类 | 控件名称 | 核心功能说明 | 对应交互演示与文档页 |
| --- | --- | --- | --- |
| **表格 / 数据** | `FluSheetTable` | Fluent 可编辑高级数据表：双击/弹窗修改、状态胶囊切换、勾选批量删除、搜索排序与分页 | `gallery/pages/fluent/FluTablePage.qml` |
| **表格 / 数据** | `FluOrgTree` | Fluent 多列部门组织树：动态新增部门/成员、父子复选框级联联动、展开折叠 | `gallery/pages/fluent/FluTreePage.qml` |
| **基础控件** | `FluActionButtons` | Fluent 按钮组面板：主题按钮、异步加载按钮、下载进度按钮、下拉菜单按钮、开关与三态复选 | `gallery/pages/fluent/FluButtonsPage.qml` |
| **基础控件** | `FluProfileForm` | Fluent 个人资料表单：含输入联想框、密码显隐框、下拉选择、区间滑块与星级评分 | `gallery/pages/fluent/FluInputsPage.qml` |
| **基础控件** | `FluDateTimeColorCard` | Fluent 弹出式月历、滚轮日期选择器、12/24 小时时间选择器与带透明度取色器一体化卡片 | `gallery/pages/fluent/FluPickersPage.qml` |
| **容器 / 导航** | `FluWorkspaceNav` | 浏览器式动态多标签页（支持新建/编辑/关闭/拖拽排序）与路径面包屑导航 | `gallery/pages/fluent/FluNavigationPage.qml` |
| **容器 / 导航** | `FluFeedbackCenter` | 顶部消息条、模态确认弹窗、侧滑抽屉、聚光灯分步新手引导、未读角标与页面四态切换 | `gallery/pages/fluent/FluFeedbackPage.qml` |
| **容器 / 导航** | `FluOrderTimeline` / `FluMasonryGrid` | 多对齐物流/动态时间轴（支持追加节点）与不等高图文卡片自适应瀑布流 | `gallery/pages/fluent/FluLayoutPage.qml` |
| **图表 / 可视化** | `FluBizChart` | 基于 Chart.js 的动态统计图表（环形/饼图/柱状/折线/雷达图，支持实时改数平滑动画重绘） | `gallery/pages/fluent/FluChartsPage.qml` |
| **图表 / 可视化** | `FluLiveMonitor` | 任务管理器式双通道高频实时监控曲线（支持模拟波峰、暂停/继续与刷新率调节） | `gallery/pages/fluent/FluRealtimePlotPage.qml` |
| **效果 / 风格** | `FluQrCard` / `FluVerifyCaptcha` / `FluWatermarkBox` / `FluBannerCarousel` | 实时二维码生成器、图形验证码校验、斜向平铺防截屏水印容器与海报轮播图 | `gallery/pages/fluent/FluMediaPage.qml` |
| **效果 / 风格** | `FluThemePanel` / `FluIconPicker` | 全局浅色/深色模式与主题色换肤面板、1400+ Fluent 矢量图标实时搜索与一键复制选择器 | `gallery/pages/fluent/FluThemePage.qml` |

### 3. `import LunkitUI.*` 模块族（`controls/LunkitUI/`，需 CMake 链接 `LunkitUIplugin` + `LunkitUI::registerTypes(&engine)`）

| 分类 | 控件名称 | 核心功能说明 | 对应交互演示与文档页 |
| --- | --- | --- | --- |
| **基础控件** | `LkPrimaryBtn` / `LkSecondBtn` / `LkDangerBtn` / `LkToolBtn` / `LkImageBtn` / `LkPrimaryTextBtn` / `LkDeleteTextBtn` | 桌面工作台全套多态按钮家族与 `tipText` 悬浮气泡提示体系 | `gallery/pages/lunkit/LkButtonsPage.qml` |
| **基础控件** | `LkCheckBox` / `LkRadioButton` / `LkSwitch` / `LkSegmentedButton` | 父子三态联动矢量复选框、互斥单选组、滑动开关与双态分段切换按钮 | `gallery/pages/lunkit/LkSelectionPage.qml` |
| **基础控件** | `LkTextEdit` / `LkSearchTextField` / `LkTextArea` / `LkIntSpinbox` / `LkDoubleSpinbox` / `LkIpAddrInput` | 校验态输入框、150ms 防抖搜索框、字数统计文本域、整数/浮点步进器与四段式 IPv4 输入框 | `gallery/pages/lunkit/LkInputsPage.qml` |
| **基础控件** | `LkLabelTextField` / `LkLabelComBobox` / `LkLabelIntSpinbox` / `LkLabelDoubleSpinbox` / `LkLabelSelectFile` | 左标签右输入统一列宽对齐的参数配置复合表单行家族 | `gallery/pages/lunkit/LkLabeledFormsPage.qml` |
| **基础控件** | `LkUpperInputSwitchBtn` / `LkUpperInputRow` / `LkLinkButton` | 流程节点参数「上层绑定 ⇄ 手动输入」二态切换按钮与双模复合参数行 | `gallery/pages/lunkit/LkUpperInputPage.qml` |
| **选择器控件** | `LkComboBox` / `LkMultiComboBox` / `LkCascadeComboBox` / `LkSearchComboBox` / `LkBranchSelector` | 可清空/图标下拉框、多选下拉、多级参数级联选择器及全拼/简拼模糊高亮搜索下拉（含 `LkVagueFilterProxyModel`） | `gallery/pages/lunkit/LkComboSearchPage.qml` |
| **选择器控件** | `LkDateTimePicker` / `LkFileSelector` / `LkFolderSelector` / `LkFileDirSelector` / `LkColorBlock` / `LkColorPicker` | 三种时间精度选择器、文件/目录路径选择器、颜色预览块与 HSV+Alpha 透明度取色面板 | `gallery/pages/lunkit/LkDateFileColorPage.qml` |
| **容器 / 导航** | `LkTabBar` / `LkMenu` / `LkMenuItem` / `LkMenuCheckedItem` / `LkTurnPageItem` | 可关闭带图标动态多标签栏、多级勾选上下文菜单（含 `LkBaseChineseToPinyin` 汉字转拼音）与分页跳转条 | `gallery/pages/lunkit/LkNavMenuPage.qml` |
| **容器 / 导航** | `LkSplitViewBase` / `LkScrollView` / `LkDrawerRect` / `LkLogicEditor` / `ProjectSettingsHelpTip` | 可拖拽分栏视图、滚动容器、折叠抽屉容器、问号帮助气泡与多条件规则逻辑表达式弹窗编辑器 | `gallery/pages/lunkit/LkLayoutSettingsPage.qml` |
| **弹窗与反馈** | `LkMessagePopup` / `LkConfirmPopup` / `LkPopup` / `LkWindowPopup` / `LkHoverPopup` / `LkLoadingPopup` / `LkBusyIndicator` | 信息/警告/错误/二次确认弹窗、带应用按钮模态配置窗、非模态独立窗、四态自动消失悬浮提示与加载遮罩 | `gallery/pages/lunkit/LkPopupsPage.qml` |
| **表格 / 数据** | `LkDataTable` / `LkTableView` / `LkTableItemDelegate` | 列定义驱动自定义行代理数据表与支持整行悬浮高亮及气泡提示的二维虚拟化表格 | `gallery/pages/lunkit/LkTableViewsPage.qml` |
| **表格 / 数据** | `LkTreeView` / `LkTreeFilterProxyModel` / `LkSampleTreeModel` / `LkListView` / `LkListItemDelegate` | 支持叶子关键字递归筛选与动态增删节点的多级树视图及斑马纹单选列表视图 | `gallery/pages/lunkit/LkTreeListViewsPage.qml` |

---

## 八、开源致谢与第三方许可证声明

### 1. QML FluentUI 开源组件声明

本项目中的 `3rdparty/FluentUI` 目录及 `SalonFluent` 模块基于开源项目 **[zhuzichu520/FluentUI](https://github.com/zhuzichu520/FluentUI)** 构建，特此向原作者及社区贡献者致谢：

- **上游项目**：[https://github.com/zhuzichu520/FluentUI](https://github.com/zhuzichu520/FluentUI)（v1.7.7.0，Commit `7e33a2f6`）
- **版权所有**：`Copyright (c) 2023 zhuzichu`
- **开源协议**：**MIT License**（完整许可证原文见 [`3rdparty/FluentUI/License`](3rdparty/FluentUI/License)）

```text
MIT License

Copyright (c) 2023 zhuzichu

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### 2. Qt 框架与 FluentUI 内置第三方依赖许可证说明

除 `FluentUI` 本体（MIT）外，本项目依赖 **Qt 6 框架**，且 `3rdparty/FluentUI` 内部集成了若干第三方开源子库（完整版权声明与许可证全文见 [`3rdparty/FluentUI/THIRD_PARTY_COPYRIGHT.txt`](3rdparty/FluentUI/THIRD_PARTY_COPYRIGHT.txt)）：

| 组件 / 库名称 | 版权方 / 作者 | 许可证类型 | 在本项目中的作用与路径 |
| --- | --- | --- | --- |
| **Qt 6 基础与兼容模块**（Core / Gui / Widgets / Qml / Quick / QuickControls2 / Svg / PrintSupport / Core5Compat） | The Qt Company Ltd. | LGPL v3 / GPL v2+ / 商业许可 | `SalonQt`、`SalonFluent`、`LunkitUI` 与主程序基础运行时 |
| **Qt 6 扩展可视化模块**（Charts / DataVisualization / Quick3D） | The Qt Company Ltd. | GPL v3 / 商业许可 | 演示沙龙及 `CsChartView`、`CsBars3DView`、`CsModel3DViewer` 使用 |
| **QML FluentUI** | Copyright (c) 2023 zhuzichu | MIT License | `3rdparty/FluentUI/`（`FluentUI` 与 `SalonFluent` 核心支撑库） |
| **QHotkey** | Copyright (c) 2016 Felix Barz | BSD 3-Clause License | `3rdparty/FluentUI/src/qhotkey/`（全局快捷键支持） |
| **ChartJs2QML** | Copyright (c) 2020 ChartJs2QML contributors | MIT License | `FluentUI` 图表控件（`FluChart` / `FluBizChart`）底层实现 |
| **qml-colorpicker** | Copyright (c) 2022 Ruslan Shestopalyuk | MIT License | `FluentUI` 颜色选择器底层实现 |
| **watermark-dom**（FluWatermark） | Copyright (c) 2022-present zh-lx | MIT License | `FluentUI` 防截屏水印组件参考实现 |
| **libqrencode** | Copyright (C) 2006-2017 Kentaro Fukuchi | LGPL v2.1+ | `3rdparty/FluentUI/src/qrcode/`（二维码生成底层） |
| **QCustomPlot / QmlQCustomPlot** | Copyright (C) 2011-2022 Emanuel Eichhammer | GPL v3 | `3rdparty/FluentUI/src/qmlcustomplot/`（高频实时监控曲线底层） |
| **framelesshelper / zxing-cpp**（上游致谢条目） | wangwenx190 / ZXing authors | MIT / Apache-2.0 | 详见 `3rdparty/FluentUI/THIRD_PARTY_COPYRIGHT.txt` |

> **下游项目集成与分发合规提示：**
> 1. 若下游项目仅集成 `SalonQt` 中的通用控件（不使用 `Charts` / `DataVisualization` / `Quick3D` 对应的三个图表/3D 控件），仅依赖 Qt LGPL v3 基础模块，无任何第三方库依赖。
> 2. 若下游项目集成或分发包含 `SalonFluent` / `FluentUI` 的软件，请随软件保留 [`3rdparty/FluentUI/License`](3rdparty/FluentUI/License) 与 [`3rdparty/FluentUI/THIRD_PARTY_COPYRIGHT.txt`](3rdparty/FluentUI/THIRD_PARTY_COPYRIGHT.txt) 中的版权与许可声明；若在闭源商业产品中使用，请特别留意其中采用 **GPL v3** 许可的子模块（如 `qmlcustomplot` 以及 Qt `Charts` / `DataVisualization` / `Quick3D`）的开源传染性要求或取得相应商业授权。
