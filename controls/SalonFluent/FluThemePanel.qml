import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluThemePanel —— 基于 FluentUI FluTheme & FluColors 封装的亮暗模式与 8 大主题色切换面板（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 680
    implicitHeight: 156
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    signal themeChanged(bool isDark, color primary)

    readonly property var accentSwatches: [
        { name: "经典蓝", accent: FluColors.Blue },
        { name: "青碧色", accent: FluColors.Teal },
        { name: "翡翠绿", accent: FluColors.Green },
        { name: "优雅紫", accent: FluColors.Purple },
        { name: "品红色", accent: FluColors.Magenta },
        { name: "珊瑚红", accent: FluColors.Red },
        { name: "活力橙", accent: FluColors.Orange },
        { name: "琥珀黄", accent: FluColors.Yellow }
    ]

    function setDarkMode(enableDark) {
        FluTheme.darkMode = enableDark ? FluThemeType.Dark : FluThemeType.Light
        Qt.callLater(function () {
            root.themeChanged(FluTheme.dark, FluTheme.primaryColor)
        })
    }

    function selectAccent(accentObj) {
        if (!accentObj) return
        FluTheme.accentColor = accentObj
        Qt.callLater(function () {
            root.themeChanged(FluTheme.dark, FluTheme.primaryColor)
        })
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        // ---------------- 第一行：浅色/深色模式切换 + 8 大内置强调色色板 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            FluText {
                text: "外观模式："
                font.pixelSize: 13
                font.bold: true
            }

            FluButton {
                text: "☀️ 浅色模式"
                implicitHeight: 30
                onClicked: root.setDarkMode(false)
            }

            FluButton {
                text: "🌙 深色模式"
                implicitHeight: 30
                onClicked: root.setDarkMode(true)
            }

            FluToggleSwitch {
                text: FluTheme.dark ? "深色已开启" : "浅色已开启"
                checked: FluTheme.dark
                clickListener: function () {
                    root.setDarkMode(!FluTheme.dark)
                }
            }

            Rectangle { width: 1; height: 24; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

            FluText {
                text: "8 大主题强调色："
                font.pixelSize: 13
                font.bold: true
            }

            Row {
                spacing: 8
                Repeater {
                    model: root.accentSwatches
                    delegate: Item {
                        required property var modelData
                        width: 54
                        height: 44

                        readonly property bool isCurrent: FluTheme.accentColor === modelData.accent

                        Column {
                            anchors.centerIn: parent
                            spacing: 3

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 26
                                height: 26
                                radius: 13
                                color: modelData.accent.normal
                                border.width: isCurrent ? 2 : 1
                                border.color: isCurrent ? (FluTheme.dark ? "#ffffff" : "#0f172a") : Qt.rgba(0, 0, 0, 0.18)
                                scale: swatchMouse.containsMouse ? 1.12 : 1.0
                                Behavior on scale { NumberAnimation { duration: 120 } }

                                Text {
                                    anchors.centerIn: parent
                                    visible: isCurrent
                                    text: "✓"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#ffffff"
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.name
                                font.pixelSize: 11
                                font.bold: isCurrent
                                color: isCurrent ? FluTheme.primaryColor : (FluTheme.dark ? "#a1a1aa" : "#64748b")
                            }
                        }

                        MouseArea {
                            id: swatchMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectAccent(modelData.accent)
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        // ---------------- 第二行：实时跟色预览条（直观展示换肤效果） ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 8
            color: FluTheme.dark ? "#28282d" : "#f8fafc"
            border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 14

                FluText {
                    text: "实时换肤预览："
                    font.pixelSize: 12
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }

                FluFilledButton {
                    text: "主题强调色按钮"
                    implicitHeight: 28
                }

                FluCheckBox {
                    text: "已选中复选框"
                    checked: true
                }

                FluToggleSwitch {
                    id: previewToggle
                    text: "跟随主题色开关"
                    checked: true
                    clickListener: function () {
                        previewToggle.checked = !previewToggle.checked
                    }
                }

                FluSlider {
                    Layout.preferredWidth: 130
                    from: 0
                    to: 100
                    value: 72
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    height: 24
                    width: hexLabel.implicitWidth + 16
                    radius: 12
                    color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.15)
                    border.color: FluTheme.primaryColor
                    Text {
                        id: hexLabel
                        anchors.centerIn: parent
                        text: "当前主色 " + String(FluTheme.primaryColor).toUpperCase()
                        font.family: "Consolas"
                        font.pixelSize: 12
                        font.bold: true
                        color: FluTheme.primaryColor
                    }
                }
            }
        }
    }
}
