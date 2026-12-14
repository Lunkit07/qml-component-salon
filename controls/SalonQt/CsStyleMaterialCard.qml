import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Material

// ============================================================================
// CsStyleMaterialCard —— Qt Quick Controls [Material] 内置风格对比卡（所属模块：SalonQt）
// 仅引入 QtQuick.Controls.Material，展示 Google Material 水波纹与投影质感皮肤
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

    Material.theme: darkPreview ? Material.Dark : Material.Light
    Material.accent: Material.Blue

    implicitWidth: 290
    implicitHeight: mainLay.implicitHeight + 22
    radius: 10
    color: darkPreview ? "#1e293b" : "#ffffff"
    border.color: darkPreview ? "#334155" : "#cbd5e1"
    border.width: 1

    ColumnLayout {
        id: mainLay
        anchors.fill: parent
        anchors.margins: 11
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Rectangle {
                Layout.preferredHeight: 20
                Layout.preferredWidth: badgeTxt.implicitWidth + 12
                radius: 4
                color: "#f3e8ff"
                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: "Material"
                    font.family: "Consolas"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#7e22ce"
                }
            }
            Text {
                Layout.fillWidth: true
                text: "Google 水波纹立体卡片风"
                font.pixelSize: 11
                color: card.darkPreview ? "#94a3b8" : "#64748b"
                elide: Text.ElideRight
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                enabled: card.controlsEnabled
                text: "普通按钮"
                onClicked: card.actionTriggered("Material", "点击了普通按钮（带水波纹动画）")
            }
            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                enabled: card.controlsEnabled
                highlighted: true
                text: "高亮按钮"
                onClicked: card.actionTriggered("Material", "点击了高亮按钮 (highlighted)")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            CheckBox {
                Layout.preferredHeight: 32
                enabled: card.controlsEnabled
                checked: true
                text: "自动保存"
                onToggled: card.actionTriggered("Material", "切换复选框 checked = " + checked)
            }
            Item { Layout.fillWidth: true }
            Switch {
                Layout.preferredHeight: 32
                enabled: card.controlsEnabled
                checked: true
                text: "通知"
                onToggled: card.actionTriggered("Material", "切换开关 checked = " + checked)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Slider {
                id: styleSlider
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                enabled: card.controlsEnabled
                from: 0.0
                to: 1.0
                value: 0.64
                Component.onCompleted: value = card.progressValue
                onMoved: {
                    card.progressMoved(value)
                    card.actionTriggered("Material", "拖动滑块进度 = " + Math.round(value * 100) + "%")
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
                color: card.darkPreview ? "#cbd5e1" : "#475569"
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
                Layout.preferredWidth: 102
                Layout.preferredHeight: 36
                enabled: card.controlsEnabled
                model: ["日常办公", "夜间阅读", "专注模式"]
                onActivated: (idx) => card.actionTriggered("Material", "下拉框选择：" + currentText)
            }
            TextField {
                id: styleField
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                enabled: card.controlsEnabled
                selectByMouse: true
                placeholderText: "同步输入..."
                Component.onCompleted: text = card.sampleText
                onTextEdited: {
                    card.sampleTextEdited(text)
                    card.actionTriggered("Material", "输入文字：\"" + text + "\"")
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
