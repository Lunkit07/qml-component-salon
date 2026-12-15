import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 日期时间、路径选择器与取色器演示页
ControlShowcase {
    id: page
    controlName: "LkDateTimePicker / LkFileSelector / LkFolderSelector / LkColorPicker"
    moduleUri: "LunkitUI.Components"
    brief: "三种精度弹出式日历时间选择器、实时时钟标签、文件/文件夹路径选择框、颜色预览块与 HSV+Alpha 调色面板"
    demoHeight: 470
    sourceFiles: [
        "controls/LunkitUI/qml/Components/LkDateTimePicker.qml",
        "controls/LunkitUI/qml/Components/LkFileSelector.qml",
        "controls/LunkitUI/qml/Components/LkFolderSelector.qml",
        "controls/LunkitUI/qml/Components/LkColorPicker.qml"
    ]


    guidePoints: [
        "【三种日期时间精度模式】左侧 LkDateTimePicker 通过 dateTimeFormat 切换 0（仅年月日）、1（年月日+时分秒）、2（仅时分秒），支持弹出月历与滚轮设定当前时间。",
        "【三类本地路径选择器】LkFileSelector（按后缀过滤选文件）、LkFolderSelector（选目录）与 LkFileDirSelector（支持动态切换文件/目录模式及异常橙框提示）。",
        "【颜色块与交互式 HSV+Alpha 调色盘】右侧点击 LkColorBlock 可呼出系统取色器，点击『打开自研 HSV 调色盘』可体验 LkColorPicker 的色相/饱和度/透明度拖拽与 ARGB 十六进制编辑。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Window
import LunkitUI.Components

Column {
    spacing: 12

    // 1. 日期时间选择器 (0: 仅日期, 1: 日期+时间, 2: 仅时间)
    LkDateTimePicker {
        dateTimeFormat: 1
        rootWindowContent: Window.window ? Window.window.contentItem : null
        onSig_selectDateTime: (dt) => console.log("已选时间:", dt)
    }

    // 2. 文件与目录路径选择器
    LkFileSelector   { width: 260; projectDialog.nameFilters: ["工程文件 (*.tsapp *.json)"] }
    LkFolderSelector { width: 260 }

    // 3. 颜色显示与选择块
    LkColorBlock {
        width: 180; height: 32
        showColor: "#0176F6"
        onSig_colorChange: (col) => showColor = col
    }
}`

    apiList: [
        { name: "LkDateTimePicker.dateTimeFormat", kind: "属性 (int)", desc: "时间精度模式：0 = yyyy-MM-dd（仅日期），1 = yyyy-MM-dd hh:mm:ss（日期+时间），2 = hh:mm:ss（仅时间）" },
        { name: "LkDateTimePicker.sig_selectDateTime", kind: "信号 (var newDateTime)", desc: "用户在弹出面板确认选择日期或时间后触发" },
        { name: "LkFileSelector / LkFolderSelector", kind: "控件 (Components)", desc: "带右侧文件夹按钮与悬浮完整路径气泡的文件/目录路径输入框" },
        { name: "LkFileDirSelector.selectFolder", kind: "属性 (bool)", desc: "通用路径选择框：false 时选择单个文件，true 时选择文件夹，支持 showErrorBorder 错误红框" },
        { name: "LkColorBlock.showColor", kind: "属性 (string) & 信号", desc: "显示当前色块与 #HEX 编码，点击选择新颜色后触发 sig_colorChange(color)" },
        { name: "LkColorPicker.open() / currentColor", kind: "方法 & 属性 (color)", desc: "自研可拖拽 HSV + Alpha 透明棋盘格调色面板，确认时触发 accepted() 信号" }
    ]

    property color pickedCustomColor: "#0176F6"

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：日期时间与文件/目录路径选择器 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 500
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "📅 日期时间选择器与文件/文件夹路径选择"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "1. 三种时间精度选择器 (LkDateTimePicker)"
                    GridLayout {
                        columns: 2
                        columnSpacing: 14
                        rowSpacing: 8

                        Text { text: "仅年月日 (format=0)："; font.pixelSize: 12; color: "#475569" }
                        LkDateTimePicker {
                            dateTimeFormat: 0
                            rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                            onSig_selectDateTime: function(dt) {
                                page.lastEvent = "LkDateTimePicker(0) 选择日期: " + dt
                            }
                        }

                        Text { text: "日期 + 时间 (format=1)："; font.pixelSize: 12; color: "#475569" }
                        LkDateTimePicker {
                            dateTimeFormat: 1
                            rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                            onSig_selectDateTime: function(dt) {
                                page.lastEvent = "LkDateTimePicker(1) 选择日期时间: " + dt
                            }
                        }

                        Text { text: "仅时分秒 (format=2)："; font.pixelSize: 12; color: "#475569" }
                        LkDateTimePicker {
                            dateTimeFormat: 2
                            rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                            onSig_selectDateTime: function(dt) {
                                page.lastEvent = "LkDateTimePicker(2) 选择时间: " + dt
                            }
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "2. 文件 / 文件夹路径选择框 (LkFileSelector / LkFolderSelector)"
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text { Layout.preferredWidth: 82; text: "选择工程文件："; font.pixelSize: 12; color: "#475569" }
                            LkFileSelector {
                                id: fileSel
                                Layout.fillWidth: true
                                projectDialog.title: "选择工程或配置文件"
                                projectDialog.nameFilters: ["配置文件 (*.json *.qml *.tsapp)", "所有文件 (*)"]
                                onEditingFinished: page.lastEvent = "LkFileSelector 路径更新: " + text
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text { Layout.preferredWidth: 82; text: "存图输出目录："; font.pixelSize: 12; color: "#475569" }
                            LkFolderSelector {
                                id: folderSel
                                Layout.fillWidth: true
                                onEditingFinished: page.lastEvent = "LkFolderSelector 目录更新: " + text
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text { Layout.preferredWidth: 82; text: "通用路径框："; font.pixelSize: 12; color: "#475569" }
                            LkFileDirSelector {
                                id: fileDirSel
                                Layout.fillWidth: true
                                selectFolder: dirModeChk.checked
                                showErrorBorder: errBorderChk.checked
                                onEditingFinished: page.lastEvent = "LkFileDirSelector 路径: " + text
                            }
                            LkCheckBox { id: dirModeChk; text: "选目录" }
                            LkCheckBox { id: errBorderChk; text: "异常态" }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：颜色块与自研 HSV+Alpha 调色盘 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 480
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🎨 ROI 标注颜色块与 HSV 透明度取色面板"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text { text: "颜色选择块 (LkColorBlock)："; font.pixelSize: 12; color: "#475569" }
                    LkColorBlock {
                        id: roiColorBlock
                        width: 170
                        height: 32
                        showColor: page.pickedCustomColor.toString()
                        onSig_colorChange: function(col) {
                            showColor = col
                            page.pickedCustomColor = col
                            page.lastEvent = "LkColorBlock 已更新颜色 -> " + col
                        }
                    }
                    LkPrimaryBtn {
                        height: 32
                        text: customPicker.enabled ? "关闭调色面板" : "打开 HSV 调色面板"
                        onClicked: {
                            if (customPicker.enabled) {
                                customPicker.hide()
                            } else {
                                customPicker.initColor = page.pickedCustomColor
                                customPicker.open()
                            }
                        }
                    }
                }

                // 实时标注配色效果预览区 + 弹出式 LkColorPicker 容器
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#f8fafc"
                    border.color: "#e2e8f0"
                    clip: true

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12
                        visible: !customPicker.enabled

                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            width: 240
                            height: 110
                            radius: 8
                            color: Qt.rgba(page.pickedCustomColor.r, page.pickedCustomColor.g, page.pickedCustomColor.b, 0.16)
                            border.color: page.pickedCustomColor
                            border.width: 3

                            Text {
                                anchors.centerIn: parent
                                text: "缺陷检测框配色预览\n" + page.pickedCustomColor.toString().toUpperCase()
                                horizontalAlignment: Text.AlignHCenter
                                font.family: "Consolas"
                                font.pixelSize: 14
                                font.bold: true
                                color: "#0f172a"
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "点击上方『打开 HSV 调色面板』体验内嵌 LkColorPicker 交互"
                            font.pixelSize: 12
                            color: "#64748b"
                        }
                    }

                    Item {
                        anchors.centerIn: parent
                        width: 500 * 0.66
                        height: 530 * 0.66
                        LkColorPicker {
                            id: customPicker
                            x: 0; y: 0
                            movable: false
                            transformOrigin: Item.TopLeft
                            transform: Scale { xScale: 0.66; yScale: 0.66 }
                            title: "选择 ROI 标注颜色 (支持 Alpha 透明度)"
                            initColor: "#0176F6"
                            onAccepted: {
                                page.pickedCustomColor = currentColor
                                roiColorBlock.showColor = currentColor.toString()
                                page.lastEvent = "LkColorPicker 确认新颜色: " + currentColor.toString()
                            }
                            onRejected: {
                                page.lastEvent = "LkColorPicker 已取消颜色修改"
                            }
                        }
                    }
                }
            }
        }
    }
}
