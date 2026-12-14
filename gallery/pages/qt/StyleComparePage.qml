import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsStyleCompareBoard Qt 六种内置外观同屏对比演示与说明页
ControlShowcase {
    id: page
    controlName: "CsStyleCompareBoard"
    moduleUri: "SalonQt"
    brief: "同屏横向对比 Qt Quick 自带的 6 套内置控件皮肤（Basic / Fusion / Material / Universal / Imagine / Windows）"
    demoHeight: 590

    guidePoints: [
        "【6 套官方皮肤同屏真控件渲染】利用 QML 编译期风格导入（import QtQuick.Controls.Material 等），在同一个窗口内同时真实渲染 Basic、Fusion、Material、Universal、Imagine、Windows 六套皮肤！",
        "【7 处输入框与滑块全双向联动】无论你在顶部『共享输入框 / 共享进度滑块』修改，还是直接在任意一张风格卡片内部的输入框打字、拖动滑块，6 张卡片的文字、滑块与进度条全部毫秒级同步变化！",
        "【亮暗色底色与禁用态对比】切换右上角『暗色预览底板』与『启用全部控件』开关，可直观评估不同皮肤在深色模式（如 Material.Dark / Universal.Dark）及禁用置灰状态下的视觉表现。"
    ]

    hasSpecialPrerequisite: true
    integrationBadge: "⚠ 多文件组合控件：单拷 .qml 时需连同 6 张 CsStyle*Card.qml 子文件一起复制"
    sourceFiles: [
        "controls/SalonQt/CsStyleCompareBoard.qml",
        "controls/SalonQt/CsStyleBasicCard.qml",
        "controls/SalonQt/CsStyleFusionCard.qml",
        "controls/SalonQt/CsStyleMaterialCard.qml",
        "controls/SalonQt/CsStyleUniversalCard.qml",
        "controls/SalonQt/CsStyleImagineCard.qml",
        "controls/SalonQt/CsStyleWindowsCard.qml"
    ]
    prerequisites: [
        "【若采用直接复制 .qml 文件方式】CsStyleCompareBoard 内部同时实例化了 6 套内置外观子卡片，因此必须将上方列出的全部 7 个 .qml 文件一起复制到你工程的同一 QML 目录下（若只单独使用某一种风格卡片，如 CsStyleMaterialCard，则只复制该单个文件即可）。",
        "【若采用 CMake SalonQtplugin 或 QML_IMPORT_PATH 整模块 import SalonQt】模块内已打包全部 7 个组件，直接 import SalonQt 即可一行代码使用，无任何额外 C++ 配置要求。",
        "【打包部署提示】windeployqt 扫描包含该控件的 QML 目录时，会自动部署 QtQuick/Controls 下的 Basic、Fusion、Material、Universal、Imagine、Windows 六套官方样式插件。"
    ]

    codeExample: `import QtQuick
import SalonQt   // 若复制上方全部 7 个 .qml 到同目录使用，删掉本行即可

// 一行代码嵌入 3×2 六大内置外观实时对比看板（也可单独使用 CsStyleMaterialCard 等单卡）
CsStyleCompareBoard {
    width: 880; height: 530   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    sampleText: "你好，Qt 6 六种内置外观！"
    progressValue: 0.64
    controlsEnabled: true
    darkPreview: false

    onActionTriggered: (styleName, detail) => {
        console.log("[" + styleName + "]", detail)
    }
}`

    apiList: [
        { name: "CsStyleCompareBoard.sampleText", kind: "属性 (string)", desc: "双向同步到 6 套风格卡片 TextField 的共享示例文字" },
        { name: "CsStyleCompareBoard.progressValue", kind: "属性 (real)", desc: "双向同步到 6 套风格卡片 Slider 与 ProgressBar 的进度值（0.0 ~ 1.0）" },
        { name: "CsStyleCompareBoard.controlsEnabled", kind: "属性 (bool)", desc: "一键切换全部 6 张卡片内控件的启用 (enabled) / 禁用置灰状态" },
        { name: "CsStyleCompareBoard.darkPreview", kind: "属性 (bool)", desc: "切换亮色 / 暗色对比预览模式（自动联动 Material.Dark 与 Universal.Dark）" },
        { name: "CsStyleBasicCard / CsStyleFusionCard", kind: "独立子组件", desc: "单独封装的 Basic 纯平风与 Fusion 经典跨平台桌面立体风卡片" },
        { name: "CsStyleMaterialCard / UniversalCard", kind: "独立子组件", desc: "单独封装的 Google Material 水波纹风与微软 Universal 扁平线框风卡片" },
        { name: "CsStyleImagineCard / WindowsCard", kind: "独立子组件", desc: "单独封装的 Imagine 9-Patch 位图贴图风与 Windows 原生桌面主题风卡片" },
        { name: "actionTriggered(styleName, detail)", kind: "信号", desc: "用户在任意风格卡片内点击按钮、切换开关或输入内容时触发" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 顶部：共享文字输入、共享进度滑块、亮/暗色与启用/禁用总控栏 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            radius: 8
            color: "#f8fafc"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Text {
                    text: "共享输入文字："
                    font.pixelSize: 12
                    font.bold: true
                    color: "#0f172a"
                }

                TextField {
                    id: sharedTextField
                    Layout.preferredWidth: 195
                    implicitHeight: 30
                    selectByMouse: true
                    placeholderText: "修改此处，6 套风格同步变化"
                    Component.onCompleted: text = compareBoard.sampleText
                    onTextEdited: {
                        compareBoard.sampleText = text
                        page.lastEvent = "顶部共享输入框更新 sampleText = \"" + text + "\"（6 套风格已同步刷新）"
                    }
                    Connections {
                        target: compareBoard
                        function onSampleTextChanged() {
                            if (sharedTextField.text !== compareBoard.sampleText)
                                sharedTextField.text = compareBoard.sampleText
                        }
                    }
                }

                Rectangle { width: 1; height: 22; color: "#cbd5e1" }

                Text {
                    text: "共享进度 (" + Math.round(compareBoard.progressValue * 100) + "%)："
                    font.pixelSize: 12
                    font.bold: true
                    color: "#0f172a"
                }

                Slider {
                    id: sharedProgressSlider
                    Layout.fillWidth: true
                    from: 0.0
                    to: 1.0
                    value: 0.64
                    Component.onCompleted: value = compareBoard.progressValue
                    onMoved: {
                        compareBoard.progressValue = value
                        page.lastEvent = "顶部共享滑块调节 progressValue = " + Math.round(value * 100) + "%（6 套风格滑块与进度条已同步）"
                    }
                    Connections {
                        target: compareBoard
                        function onProgressValueChanged() {
                            if (!sharedProgressSlider.pressed && Math.abs(sharedProgressSlider.value - compareBoard.progressValue) > 0.0005)
                                sharedProgressSlider.value = compareBoard.progressValue
                        }
                    }
                }

                Rectangle { width: 1; height: 22; color: "#cbd5e1" }

                Switch {
                    text: "暗色底板"
                    checked: compareBoard.darkPreview
                    onToggled: {
                        compareBoard.darkPreview = checked
                        page.lastEvent = "切换亮色/暗色预览底色：darkPreview = " + checked
                    }
                }

                Switch {
                    text: "启用控件"
                    checked: compareBoard.controlsEnabled
                    onToggled: {
                        compareBoard.controlsEnabled = checked
                        page.lastEvent = "切换 6 套风格全部控件启用/禁用态：controlsEnabled = " + checked
                    }
                }
            }
        }

        // ---------------- 主体：3×2 六种内置外观对比看板 ----------------
        CsStyleCompareBoard {
            id: compareBoard
            Layout.fillWidth: true
            Layout.fillHeight: true
            sampleText: "你好，Qt 6 六种内置外观！"
            progressValue: 0.64
            controlsEnabled: true
            darkPreview: false

            onActionTriggered: (styleName, detail) => {
                page.lastEvent = "[" + styleName + " 风格卡] " + detail
            }
        }
    }
}
