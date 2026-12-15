import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 文本、数值与 IP 输入控件演示页
ControlShowcase {
    id: page
    controlName: "LkTextEdit / LkTextArea / LkIntSpinbox / LkDoubleSpinbox / LkIpAddrInput"
    moduleUri: "LunkitUI.Controls"
    brief: "带图标与异常校验边框的输入框、防抖搜索框、字数统计多行文本域、整数/高精度浮点步进器与四段 IPv4 输入框"
    demoHeight: 450
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkTextEdit.ui.qml",
        "controls/LunkitUI/qml/Components/LkTextArea.qml",
        "controls/LunkitUI/qml/Controls/LkIntSpinbox.qml",
        "controls/LunkitUI/qml/Controls/LkDoubleSpinbox.qml",
        "controls/LunkitUI/qml/Components/LkIpAddrInput.qml"
    ]


    guidePoints: [
        "【校验异常态与防抖搜索框】勾选左侧『触发校验异常边框 (isFailText)』可查看 LkTextEdit 橙红色告警态；在 LkSearchTextField 中打字会自动 150ms 防抖触发 sig_doSearchHandle 并提供一键清空按钮。",
        "【整数与高精度浮点步进器】右侧 LkIntSpinbox 与 LkDoubleSpinbox 支持上下微调按钮、范围限制（from / to）与小数位精度（decimals）控制。",
        "【四段式 IPv4 地址输入控件 LkIpAddrInput】内置逐段范围限制与自动焦点跳转，自动校验 0~255 网段数值，输入满三位或按句点 `.` / 空格 / 回车自动跳入下一网段。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI.Components

ColumnLayout {
    spacing: 12

    // 1. 带前置图标输入框与 150ms 防抖搜索框
    LkTextEdit {
        width: 240; height: 32
        iconUrl: "qrc:/LunkitUI/assets/icons/rename.svg"
        placeholderText: "请输入工位名称..."
    }
    LkSearchTextField {
        width: 240; height: 32
        placeholderText: "输入关键字检索日志..."
        onSig_doSearchHandle: console.log("执行检索:", text)
    }

    // 2. 整数/浮点步进器与四段式 IPv4 输入框
    LkIntSpinbox    { width: 160; height: 32; from: 0; to: 5000; value: 250 }
    LkDoubleSpinbox { width: 160; height: 32; from: 0.0; to: 10.0; decimals: 3; value: 0.85 }
    LkIpAddrInput   { width: 200; height: 32; ip: "192.168.2.16" }
}`

    apiList: [
        { name: "LkTextEdit.iconUrl / isFailText", kind: "属性 (url / bool)", desc: "单行文本输入框：支持左侧图标与校验失败橙红高亮边框（isFailText = true）" },
        { name: "LkSearchTextField.editInterval", kind: "属性 (int) & 信号", desc: "内置搜索图标与清空按钮，输入停顿 editInterval（默认 150ms）后触发 sig_doSearchHandle()" },
        { name: "LkTextArea.text / readOnly", kind: "属性 (string / bool)", desc: "多行滚动文本输入域（LunkitUI.Components），内置右上角清空按钮与右下角实时字数统计" },
        { name: "LkIntSpinbox.from / to / value", kind: "属性 (int) & 信号", desc: "整数步进输入框，变更时触发 signalValueChanged(text) 及 sig_increase / sig_decrease" },
        { name: "LkDoubleSpinbox.decimals / value", kind: "属性 (int / double)", desc: "浮点步进输入框，支持自定义小数位数（默认 6 位）与上下微调" },
        { name: "LkIpAddrInput.ip", kind: "属性 (string)", desc: "四段式 IPv4 专用输入框（0~255 正则约束，按 `.` 或输满 3 位自动跳段），双向绑定标准 IP 字符串" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：文本输入、防抖搜索与多行文本域 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 490
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "⌨️ 文本框、防抖搜索框与多行文本域"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkCheckBox {
                        id: failBorderChk
                        text: "校验异常边框"
                        checked: false
                        onClicked: page.lastEvent = "设置 LkTextEdit.isFailText = " + checked
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    LkTextEdit {
                        id: stationInput
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        iconUrl: "qrc:/LunkitUI/assets/icons/defaultIcon.png"
                        placeholderText: "请输入检测工位名称..."
                        text: "涂布正反面检测工位-01"
                        isFailText: failBorderChk.checked
                        onTextEdited: page.lastEvent = "LkTextEdit 输入变更为：「" + text + "」"
                    }
                    LkTextEdit {
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: 32
                        text: "只读禁用态"
                        enabled: false
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text { text: "防抖搜索："; font.pixelSize: 12; color: "#475569" }
                    LkSearchTextField {
                        id: searchBox
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        placeholderText: "输入关键字体验 150ms 防抖触发..."
                        onSig_doSearchHandle: {
                            page.lastEvent = "触发 sig_doSearchHandle() -> 搜索关键字：「" + text + "」"
                        }
                    }
                }

                Text {
                    text: "多行备注文本域 (LkTextArea，自带清空与字数统计)："
                    font.pixelSize: 12
                    color: "#475569"
                }

                LkTextArea {
                    id: noteArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    placeholderText: "请输入工位标定说明或多行备注..."
                    text: "相机曝光时间建议固定为 250us，光源亮度通道 CH1=180；更换卷料批次后请重新校验极耳宽度基准。"
                }
            }
        }

        // ================ 右侧：整数/浮点步进器与四段式 IPv4 地址输入 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 490
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🔢 数值步进器与工业相机 IPv4 地址输入"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "1. 整数步进器 (LkIntSpinbox：如相机曝光时间 us)"
                    RowLayout {
                        spacing: 12
                        LkIntSpinbox {
                            id: exposureSpin
                            Layout.preferredWidth: 180
                            Layout.preferredHeight: 32
                            from: 10
                            to: 10000
                            value: 250
                            stepSize: 10
                            onSignalValueChanged: function(val) {
                                page.lastEvent = "LkIntSpinbox 曝光时间修改为: " + val + " us"
                            }
                        }
                        LkIntSpinbox {
                            Layout.preferredWidth: 140
                            Layout.preferredHeight: 32
                            from: 0; to: 100; value: 50
                            enabled: false
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "2. 浮点步进器 (LkDoubleSpinbox：如 AI 置信度阈值)"
                    RowLayout {
                        spacing: 12
                        LkDoubleSpinbox {
                            id: scoreSpin
                            Layout.preferredWidth: 180
                            Layout.preferredHeight: 32
                            from: 0.0
                            to: 1.0
                            decimals: 3
                            stepSize: 0.05
                            value: 0.750
                            onSignalValueChanged: function(currentText, type) {
                                page.lastEvent = "LkDoubleSpinbox 阈值变更 (" + type + "): " + currentText
                            }
                        }
                        LkDoubleSpinbox {
                            Layout.preferredWidth: 140
                            Layout.preferredHeight: 32
                            from: 0.0; to: 10.0; decimals: 2; value: 5.50
                            enabled: false
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "3. 四段式 IPv4 地址输入控件 (LkIpAddrInput)"
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        RowLayout {
                            spacing: 10
                            LkIpAddrInput {
                                id: camIpInput
                                Layout.preferredWidth: 200
                                Layout.preferredHeight: 32
                                ip: "192.168.2.16"
                                onIpChanged: page.lastEvent = "相机 IP 地址更新为: " + ip
                            }
                            LkSecondBtn {
                                height: 32
                                text: "设为本机回环"
                                onClicked: camIpInput.ip = "127.0.0.1"
                            }
                            LkSecondBtn {
                                height: 32
                                text: "设为 PLC 网段"
                                onClicked: camIpInput.ip = "192.168.10.100"
                            }
                        }
                        Text {
                            text: "当前绑定 IP 字符串：" + camIpInput.ip + "（输入 `.` 或满 3 位数字自动跳至下一段）"
                            font.pixelSize: 12
                            color: "#0176F6"
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
