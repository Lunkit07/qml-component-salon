import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// ============================================================================
// ControlShowcase —— 每个控件演示页统一使用的“交互试用 + 使用说明 + 调用代码 + API 表”外壳
// ============================================================================
Item {
    id: showcase

    property string controlName: ""
    property string moduleUri: "SalonQt"
    property string brief: ""
    property var guidePoints: []
    property string codeExample: ""
    property var apiList: []
    // 工程集成与前置条件元数据（支持按页覆盖；未指定时按所属模块自动生成零踩坑说明）
    property var sourceFiles: []
    property var prerequisites: []
    property string integrationBadge: ""
    property bool hasSpecialPrerequisite: isFluentModule || isLunkitModule
    property string hostSetupCode: ""
    property string lastEvent: "等待操作：请在下方控件中直接点击、输入或修改内容体验效果"
    property real demoHeight: 450
    property bool darkMode: false

    default property alias demoContent: demoBody.data

    readonly property color cardBg: darkMode ? "#27272a" : "#ffffff"
    readonly property color pageBg: darkMode ? "#18181b" : "#f4f6fa"
    readonly property color borderCol: darkMode ? "#3f3f46" : "#e2e8f0"
    readonly property color titleCol: darkMode ? "#f4f4f5" : "#0f172a"
    readonly property color textCol: darkMode ? "#d4d4d8" : "#334155"
    readonly property color subTextCol: darkMode ? "#a1a1aa" : "#64748b"
    readonly property bool isFluentModule: moduleUri === "SalonFluent"
    readonly property bool isLunkitModule: moduleUri.indexOf("LunkitUI") === 0
    readonly property color accentCol: isLunkitModule ? "#0176F6" : (isFluentModule ? "#6d28d9" : "#15803d")
    readonly property string sourceCategoryText: isLunkitModule ? "LunkitUI 自研套件" : (isFluentModule ? "开源控件 · FluentUI" : "Qt 自带控件")

    readonly property var effectiveSourceFiles: {
        if (sourceFiles && sourceFiles.length > 0)
            return sourceFiles
        if (!controlName || controlName.trim() === "")
            return []
        const parts = controlName.split("/")
        const list = []
        for (let i = 0; i < parts.length; ++i) {
            const name = parts[i].trim()
            if (name.length > 0)
                list.push("controls/" + moduleUri + "/" + name + ".qml")
        }
        return list
    }

    readonly property string effectiveIntegrationBadge: {
        if (integrationBadge && integrationBadge.length > 0)
            return integrationBadge
        if (isLunkitModule)
            return "⚠ C++ 资源与模型依赖：需 CMake 链接 LunkitUIplugin 并调用 LunkitUI::registerTypes(&engine)"
        return isFluentModule
               ? "⚠ C++ 静态库依赖：需通过 CMake 链接 SalonFluentplugin（不可仅单拷 .qml）"
               : "✓ 纯 QML 零第三方依赖：支持 单文件直拷 / QML_IMPORT_PATH / CMake 三种方式"
    }

    readonly property var effectivePrerequisites: {
        if (prerequisites && prerequisites.length > 0)
            return prerequisites
        if (isLunkitModule) {
            return [
                "【不可仅复制单个 .qml 或用默认 qml.exe 直接打开】LunkitUI 包含 C++ 树形/模糊筛选代理模型（LkTreeFilterProxyModel / LkVagueFilterProxyModel）、汉字转拼音引擎、CustStyle 全局主题单例以及 qrc:/LunkitUI/assets/... 内嵌矢量图标资源，需通过 CMake 编译集成。",
                "【CMake 一行聚合链接】宿主工程确保已安装 Qt6::Core5Compat，在 CMakeLists.txt 中 add_subdirectory(qml-component-salon) 后只需 target_link_libraries(YourApp PRIVATE LunkitUIplugin) 一行，即自动链接 LunkitUI 主库与 Controls / Components / Popup / Views 全部 5 个子模块、头文件目录及构建期 QML_IMPORT_PATH。",
                "【main.cpp 必配初始化】在创建 QQmlApplicationEngine 后调用一次 LunkitUI::registerTypes(&engine);（用于初始化内嵌图标与拼音词库 QRC 资源并注入 LkBaseChineseToPinyin 上下文实例）；控件内部已显式锁定 QtQuick.Controls.Basic，不受宿主默认外观风格影响。"
            ]
        }
        if (isFluentModule) {
            return [
                "【不可仅复制 .qml 或用默认 qml.exe 直接打开】本控件内部 import FluentUI 并依赖其 C++ 类型（表格/树模型、实时曲线、二维码、水印、全局主题单例等，工程默认静态编译）。",
                "【CMake 一行接入】在主工程 CMakeLists.txt 中 add_subdirectory(qml-component-salon) 后执行 target_link_libraries(YourApp PRIVATE SalonFluentplugin) 即可（已自动传递 fluentuiplugin、头文件目录、FLUENTUI_BUILD_STATIC_LIB、Qt6::Widgets、Qt6::PrintSupport 与 QML_IMPORT_PATH）。",
                "【main.cpp 必配项】宿主程序需使用 QApplication（不可用 QGuiApplication），并在创建引擎前调用 QQuickStyle::setStyle(\"Basic\")；外层窗口推荐使用 ApplicationWindow 以完整支持抽屉/弹窗遮罩。"
            ]
        }
        return [
            "【方式 1 · 直接复制 .qml 文件（最快）】将上方列出的 .qml 文件复制到你项目的 QML 同级目录，删掉示例代码中的 import SalonQt 即可直接调用（控件内部已显式锁定 QtQuick.Controls.Basic，宿主无论何种默认外观风格均零警告）。",
            "【方式 2 · QML_IMPORT_PATH 免编译引入】先执行一次本项目安装，在宿主 C++ 中调用 engine.addImportPath(\"<本项目路径>/install/ninja-release/qml\")，或直接用 qml.exe -I \"<本项目路径>/install/ninja-release/qml\" YourPage.qml 预览，QML 中写 import SalonQt。",
            "【方式 3 · CMake 子目录引入（推荐）】在主工程 CMakeLists.txt 中 add_subdirectory(qml-component-salon) 并 target_link_libraries(YourApp PRIVATE SalonQtplugin)，QML 中直接 import SalonQt。"
        ]
    }

    readonly property string effectiveHostSetupCode: {
        if (hostSetupCode && hostSetupCode.length > 0)
            return hostSetupCode
        if (isLunkitModule) {
            return `# --- 1. CMakeLists.txt ---
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Svg Core5Compat)
add_subdirectory(3rdparty/qml-component-salon)
# 一行链接 LunkitUIplugin 即自动包含 Controls / Components / Popup / Views 全部子模块与头文件：
target_link_libraries(YourApp PRIVATE LunkitUIplugin)

// --- 2. main.cpp ---
#include <QGuiApplication>       // 若同时使用 SalonFluent 或 CsChartView 请改用 QApplication
#include <QQmlApplicationEngine>
#include <LunkitUI/LunkitUI.h>

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    LunkitUI::registerTypes(&engine);   // 必须：初始化 qrc:/LunkitUI 图标/拼音资源与上下文工具
    engine.loadFromModule("YourModule", "Main");
    return app.exec();
}`
        }
        if (isFluentModule) {
            return `# --- 1. CMakeLists.txt ---
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Gui Widgets PrintSupport Qml Quick QuickControls2 Svg)
add_subdirectory(3rdparty/qml-component-salon)
# 在 qt_add_executable / qt_add_qml_module 之后链接（自动传递 FluentUI 静态库、头文件与 QML_IMPORT_PATH）：
target_link_libraries(YourApp PRIVATE SalonFluentplugin)

// --- 2. main.cpp ---
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[]) {
    QQuickStyle::setStyle("Basic");   // 必须：保证 FluentUI 内部派生控件零自定义警告
    QApplication app(argc, argv);     // 必须：FluentUI 依赖 QtWidgets / PrintSupport，不可用 QGuiApplication
    QQmlApplicationEngine engine;
    engine.loadFromModule("YourModule", "Main");
    return app.exec();
}`
        }
        return `# --- 任选一种方式引入 SalonQt 纯 QML 控件 ---
# [方式 A · CMake 子目录编译集成]
add_subdirectory(3rdparty/qml-component-salon)
target_link_libraries(YourApp PRIVATE SalonQtplugin)

# [方式 B · 免编译 QML_IMPORT_PATH / qml.exe 直接运行]
# C++:  engine.addImportPath("<qml-component-salon>/install/ninja-release/qml");
# CLI:  qml.exe -I "<qml-component-salon>/install/ninja-release/qml" YourPage.qml

# [方式 C · 单文件直拷]
# 直接将上方列出的 controls/SalonQt/*.qml 复制到你的 QML 同级目录，去掉 "import SalonQt" 即可使用`
    }

    property bool copiedFlag: false
    property bool hostCopiedFlag: false

    function copyText(str) {
        clipHelper.text = str
        clipHelper.selectAll()
        clipHelper.copy()
        copiedFlag = true
        copiedTimer.restart()
    }

    function copyHostText(str) {
        clipHelper.text = str
        clipHelper.selectAll()
        clipHelper.copy()
        hostCopiedFlag = true
        hostCopiedTimer.restart()
    }

    TextEdit { id: clipHelper; visible: false }
    Timer { id: copiedTimer; interval: 2000; onTriggered: showcase.copiedFlag = false }
    Timer { id: hostCopiedTimer; interval: 2000; onTriggered: showcase.hostCopiedFlag = false }

    Rectangle {
        anchors.fill: parent
        color: showcase.pageBg
    }

    Flickable {
        id: pageFlick
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainCol.implicitHeight + 36
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        Behavior on contentY { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        Column {
            id: mainCol
            x: 18
            y: 14
            width: pageFlick.width - 36
            spacing: 14

            // ---------------- 1. 顶部：模块引入信息 & 快捷按钮栏 ----------------
            Rectangle {
                width: parent.width
                height: topRow.implicitHeight + 22
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                RowLayout {
                    id: topRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: catTxt.implicitWidth + 18
                        radius: 6
                        color: showcase.accentCol
                        Text {
                            id: catTxt
                            anchors.centerIn: parent
                            text: showcase.sourceCategoryText
                            font.pixelSize: 12
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: importTxt.implicitWidth + 20
                        radius: 6
                        color: Qt.rgba(showcase.accentCol.r, showcase.accentCol.g, showcase.accentCol.b, 0.12)
                        border.color: Qt.rgba(showcase.accentCol.r, showcase.accentCol.g, showcase.accentCol.b, 0.35)
                        Text {
                            id: importTxt
                            anchors.centerIn: parent
                            text: "import " + showcase.moduleUri
                            font.family: "Consolas"
                            font.pixelSize: 13
                            font.bold: true
                            color: showcase.accentCol
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: compTxt.implicitWidth + 18
                        radius: 6
                        color: showcase.darkMode ? "#3f3f46" : "#f1f5f9"
                        Text {
                            id: compTxt
                            anchors.centerIn: parent
                            text: "<" + showcase.controlName + " />"
                            font.family: "Consolas"
                            font.pixelSize: 13
                            font.bold: true
                            color: showcase.titleCol
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: showcase.brief
                        font.pixelSize: 13
                        color: showcase.textCol
                        elide: Text.ElideRight
                    }

                    Button {
                        text: showcase.copiedFlag ? "✓ 已复制示例代码" : "📋 复制 QML 调用示例"
                        onClicked: showcase.copyText(showcase.codeExample)
                    }

                    Button {
                        text: pageFlick.contentY > docSection.y - 60 ? "⬆ 回到交互试用" : "📖 说明与 API ⬇"
                        onClicked: {
                            if (pageFlick.contentY > docSection.y - 60)
                                pageFlick.contentY = 0
                            else
                                pageFlick.contentY = Math.min(Math.max(0, pageFlick.contentHeight - pageFlick.height), docSection.y - 12)
                        }
                    }
                }
            }

            // ---------------- 2. 中部：实时交互试用区（真正实例化的可复用控件） ----------------
            Rectangle {
                width: parent.width
                height: demoHeader.height + showcase.demoHeight + eventBar.height + 26
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                RowLayout {
                    id: demoHeader
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 10
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    height: 26
                    spacing: 8

                    Rectangle { width: 4; height: 16; radius: 2; color: showcase.accentCol }
                    Text {
                        text: "实时交互示例（可直接修改内容、添加数据或调整控件属性）"
                        font.pixelSize: 14
                        font.bold: true
                        color: showcase.titleCol
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "控件来自模块：" + showcase.moduleUri + "." + showcase.controlName
                        font.pixelSize: 12
                        color: showcase.subTextCol
                    }
                }

                Item {
                    id: demoBody
                    anchors.top: demoHeader.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 8
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    height: showcase.demoHeight
                    clip: true
                }

                Rectangle {
                    id: eventBar
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    height: 30
                    radius: 6
                    color: showcase.darkMode ? "#1f2937" : "#eff6ff"
                    border.color: showcase.darkMode ? "#374151" : "#bfdbfe"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8
                        Text {
                            text: "⚡ 控件实时状态 / 信号反馈："
                            font.pixelSize: 12
                            font.bold: true
                            color: showcase.accentCol
                        }
                        Text {
                            Layout.fillWidth: true
                            text: showcase.lastEvent
                            font.pixelSize: 12
                            color: showcase.titleCol
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ---------------- 3. 下部：控件使用说明 + 其他项目 QML 调用代码 + API 参数表 ----------------
            Rectangle {
                id: docSection
                width: parent.width
                height: docCol.implicitHeight + 32
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                Column {
                    id: docCol
                    x: 16
                    y: 16
                    width: parent.width - 32
                    spacing: 16

                    // 3.1 使用说明要点
                    Column {
                        width: parent.width
                        spacing: 8

                        Row {
                            spacing: 8
                            Rectangle { width: 4; height: 16; radius: 2; color: "#10b981"; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: "一、控件说明与操作指南"
                                font.pixelSize: 15
                                font.bold: true
                                color: showcase.titleCol
                            }
                        }

                        Repeater {
                            model: showcase.guidePoints
                            delegate: Row {
                                required property int index
                                required property string modelData
                                width: docCol.width
                                spacing: 8
                                Text {
                                    text: (index + 1) + "."
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: showcase.accentCol
                                }
                                Text {
                                    width: parent.width - 24
                                    text: modelData
                                    font.pixelSize: 13
                                    color: showcase.textCol
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }

                    // 3.2 工程接入方式与必看前置条件（零踩坑清单）
                    Column {
                        width: parent.width
                        spacing: 10

                        RowLayout {
                            width: parent.width
                            spacing: 8
                            Row {
                                spacing: 8
                                Rectangle {
                                    width: 4; height: 16; radius: 2
                                    color: showcase.hasSpecialPrerequisite ? "#d97706" : "#0ea5e9"
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: "二、工程接入方式与必看前置条件（按此配置零踩坑）"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: showcase.titleCol
                                }
                            }
                            Rectangle {
                                Layout.preferredHeight: 24
                                Layout.preferredWidth: badgeLbl.implicitWidth + 16
                                radius: 12
                                color: showcase.hasSpecialPrerequisite
                                       ? (showcase.darkMode ? "#422006" : "#fef3c7")
                                       : (showcase.darkMode ? "#052e16" : "#dcfce7")
                                border.color: showcase.hasSpecialPrerequisite ? "#f59e0b" : "#22c55e"
                                Text {
                                    id: badgeLbl
                                    anchors.centerIn: parent
                                    text: showcase.effectiveIntegrationBadge
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: showcase.hasSpecialPrerequisite
                                           ? (showcase.darkMode ? "#fcd34d" : "#b45309")
                                           : (showcase.darkMode ? "#86efac" : "#15803d")
                                }
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                text: showcase.hostCopiedFlag ? "✓ 已复制宿主配置" : "📋 复制宿主 CMake / C++ 配置"
                                onClicked: showcase.copyHostText(showcase.effectiveHostSetupCode)
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: prereqInnerCol.implicitHeight + 24
                            radius: 8
                            color: showcase.hasSpecialPrerequisite
                                   ? (showcase.darkMode ? "#272115" : "#fffbeb")
                                   : (showcase.darkMode ? "#1e293b" : "#f8fafc")
                            border.color: showcase.hasSpecialPrerequisite
                                          ? (showcase.darkMode ? "#854d0e" : "#fcd34d")
                                          : showcase.borderCol

                            Column {
                                id: prereqInnerCol
                                x: 14
                                y: 12
                                width: parent.width - 28
                                spacing: 8

                                Row {
                                    width: parent.width
                                    spacing: 6
                                    visible: showcase.effectiveSourceFiles.length > 0
                                    Text {
                                        text: "📁 对应控件源码文件："
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: showcase.titleCol
                                    }
                                    Text {
                                        width: parent.width - 140
                                        text: showcase.effectiveSourceFiles.join("  、  ")
                                        font.family: "Consolas"
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: showcase.accentCol
                                        wrapMode: Text.Wrap
                                    }
                                }

                                Repeater {
                                    model: showcase.effectivePrerequisites
                                    delegate: Row {
                                        required property int index
                                        required property string modelData
                                        width: prereqInnerCol.width
                                        spacing: 8
                                        Text {
                                            text: "•"
                                            font.pixelSize: 14
                                            font.bold: true
                                            color: showcase.hasSpecialPrerequisite ? "#d97706" : showcase.accentCol
                                        }
                                        Text {
                                            width: parent.width - 18
                                            text: modelData
                                            font.pixelSize: 13
                                            color: showcase.textCol
                                            wrapMode: Text.Wrap
                                        }
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: hostCodeText.implicitHeight + 18
                                    radius: 6
                                    color: "#0f172a"
                                    border.color: "#334155"

                                    TextEdit {
                                        id: hostCodeText
                                        anchors.fill: parent
                                        anchors.margins: 9
                                        text: showcase.effectiveHostSetupCode
                                        readOnly: true
                                        selectByMouse: true
                                        font.family: "Consolas"
                                        font.pixelSize: 12
                                        color: "#cbd5e1"
                                        wrapMode: TextEdit.Wrap
                                    }
                                }
                            }
                        }
                    }

                    // 3.3 其他项目引入代码示例
                    Column {
                        width: parent.width
                        spacing: 8

                        RowLayout {
                            width: parent.width
                            Row {
                                spacing: 8
                                Rectangle { width: 4; height: 16; radius: 2; color: showcase.accentCol; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: "三、在其他 QML 项目中直接使用的 QML 代码示例"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: showcase.titleCol
                                }
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                text: showcase.copiedFlag ? "✓ 已复制到剪贴板" : "📋 一键复制 QML 代码"
                                onClicked: showcase.copyText(showcase.codeExample)
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: codeText.implicitHeight + 24
                            radius: 8
                            color: "#1e293b"
                            border.color: "#334155"

                            TextEdit {
                                id: codeText
                                anchors.fill: parent
                                anchors.margins: 12
                                text: showcase.codeExample
                                readOnly: true
                                selectByMouse: true
                                font.family: "Consolas"
                                font.pixelSize: 13
                                color: "#e2e8f0"
                                wrapMode: TextEdit.Wrap
                            }
                        }
                    }

                    // 3.3 核心 API 属性 / 方法 / 信号速查表
                    Column {
                        width: parent.width
                        spacing: 8
                        visible: showcase.apiList.length > 0

                        Row {
                            spacing: 8
                            Rectangle { width: 4; height: 16; radius: 2; color: "#f59e0b"; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: "四、对外公开属性 / 方法 / 信号（API 说明）"
                                font.pixelSize: 15
                                font.bold: true
                                color: showcase.titleCol
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: apiTableCol.implicitHeight + 2
                            radius: 8
                            color: "transparent"
                            border.color: showcase.borderCol
                            clip: true

                            Column {
                                id: apiTableCol
                                x: 1; y: 1
                                width: parent.width - 2

                                // 表头
                                Rectangle {
                                    width: parent.width
                                    height: 34
                                    color: showcase.darkMode ? "#3f3f46" : "#f1f5f9"
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12; anchors.rightMargin: 12
                                        spacing: 12
                                        Text { Layout.preferredWidth: 230; text: "名称"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                        Text { Layout.preferredWidth: 140; text: "类别 / 类型"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                        Text { Layout.fillWidth: true; text: "用途说明"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                    }
                                }

                                Repeater {
                                    model: showcase.apiList
                                    delegate: Rectangle {
                                        required property int index
                                        required property var modelData
                                        width: apiTableCol.width
                                        height: Math.max(34, descLabel.implicitHeight + 14)
                                        color: index % 2 === 1 ? (showcase.darkMode ? "#2e2e33" : "#f8fafc") : "transparent"

                                        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: showcase.borderCol }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12; anchors.rightMargin: 12
                                            spacing: 12
                                            Text {
                                                Layout.preferredWidth: 230
                                                text: modelData.name || ""
                                                font.family: "Consolas"
                                                font.pixelSize: 13
                                                font.bold: true
                                                color: showcase.accentCol
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                Layout.preferredWidth: 140
                                                text: modelData.kind || ""
                                                font.pixelSize: 12
                                                color: showcase.subTextCol
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                id: descLabel
                                                Layout.fillWidth: true
                                                text: modelData.desc || ""
                                                font.pixelSize: 13
                                                color: showcase.textCol
                                                wrapMode: Text.Wrap
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
