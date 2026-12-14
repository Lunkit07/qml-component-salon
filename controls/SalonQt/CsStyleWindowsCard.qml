import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Windows

// ============================================================================
// CsStyleWindowsCard —— Qt Quick Controls [Windows] 内置风格对比卡（所属模块：SalonQt）
// 仅引入 QtQuick.Controls.Windows，调用 Windows 系统原生主题绘制传统桌面控件
// ============================================================================
Rectangle {
    id: card

    property string sampleText: "你好，Qt 6 外观对比"
    property real progressValue: 0.64
    property bool controlsEnabled: true
    property bool darkPreview: false

    signal sampleTextEdited(string newText)
    signal progressMoved(real newValue)
    signal actionTriggered(string styleName, string detail)

    implicitWidth: 290
    implicitHeight: mainLay.implicitHeight + 22
    radius: 10
    color: darkPreview ? "#cbd5e1" : "#ffffff"
    border.color: darkPreview ? "#475569" : "#cbd5e1"
    border.width: 1

    ColumnLayout {
        id: mainLay
        anchors.fill: parent
        anchors.margins: 11
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Rectangle {
                Layout.preferredHeight: 20
                Layout.preferredWidth: badgeTxt.implicitWidth + 12
                radius: 4
                color: "#e0f2fe"
                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: "Windows"
                    font.family: "Consolas"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#0369a1"
                }
            }
            Text {
                Layout.fillWidth: true
                text: "Windows 系统原生桌面主题风"
                font.pixelSize: 11
                color: card.darkPreview ? "#334155" : "#64748b"
                elide: Text.ElideRight
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Button {
                Layout.fillWidth: true
                enabled: card.controlsEnabled
                text: "普通按钮"
                onClicked: card.actionTriggered("Windows", "点击了普通按钮")
            }
            Button {
                Layout.fillWidth: true
                enabled: card.controlsEnabled
                highlighted: true
                text: "高亮按钮"
                onClicked: card.actionTriggered("Windows", "点击了高亮按钮 (highlighted)")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            CheckBox {
                enabled: card.controlsEnabled
                checked: true
                text: "自动保存"
                onToggled: card.actionTriggered("Windows", "切换复选框 checked = " + checked)
            }
            Item { Layout.fillWidth: true }
            Switch {
                enabled: card.controlsEnabled
                checked: true
                text: "通知"
                onToggled: card.actionTriggered("Windows", "切换开关 checked = " + checked)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Slider {
                id: styleSlider
                Layout.fillWidth: true
                enabled: card.controlsEnabled
                from: 0.0
                to: 1.0
                value: 0.64
                Component.onCompleted: value = card.progressValue
                onMoved: {
                    card.progressMoved(value)
                    card.actionTriggered("Windows", "拖动滑块进度 = " + Math.round(value * 100) + "%")
                }
                Connections {
                    target: card
                    function onProgressValueChanged() {
                        if (!styleSlider.pressed && Math.abs(styleSlider.value - card.progressValue) > 0.0005)
                            styleSlider.value = card.progressValue
                    }
                }
            }
            Text {
                text: Math.round(card.progressValue * 100) + "%"
                font.family: "Consolas"
                font.pixelSize: 11
                color: "#334155"
            }
        }

        ProgressBar {
            Layout.fillWidth: true
            enabled: card.controlsEnabled
            from: 0.0
            to: 1.0
            value: card.progressValue
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            ComboBox {
                Layout.preferredWidth: 100
                enabled: card.controlsEnabled
                model: ["日常办公", "夜间阅读", "专注模式"]
                onActivated: (idx) => card.actionTriggered("Windows", "下拉框选择：" + currentText)
            }
            TextField {
                id: styleField
                Layout.fillWidth: true
                enabled: card.controlsEnabled
                selectByMouse: true
                placeholderText: "同步输入..."
                Component.onCompleted: text = card.sampleText
                onTextEdited: {
                    card.sampleTextEdited(text)
                    card.actionTriggered("Windows", "输入文字：\"" + text + "\"")
                }
                Connections {
                    target: card
                    function onSampleTextChanged() {
                        if (styleField.text !== card.sampleText)
                            styleField.text = card.sampleText
                    }
                }
            }
        }
    }
}
