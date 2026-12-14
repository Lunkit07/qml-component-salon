import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsLabeledInput —— 带标题、必填星号、实时格式校验、密码显隐与一键清空的表单输入控件
// 所属模块：SalonQt
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property string label: ""
    property alias text: inputField.text
    property string placeholder: ""
    property bool required: false
    property string validationMode: "none"   // "none" | "phone" | "email" | "number"
    property bool passwordMode: false
    property bool horizontalLabel: false
    property int labelWidth: 84
    property color accentColor: "#2563eb"

    readonly property string errorText: {
        const raw = inputField.text
        const trimmed = raw.trim()
        if (trimmed.length === 0) {
            return root.required ? ("请填写" + (root.label || "此必填项")) : ""
        }
        if (root.validationMode === "phone") {
            const cleanPhone = trimmed.replace(/[\s-]/g, "")
            if (!/^1[3-9]\d{9}$/.test(cleanPhone))
                return "手机号格式有误，请输入 11 位有效手机号"
        } else if (root.validationMode === "email") {
            if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmed))
                return "邮箱格式有误，示例：name@company.com"
        } else if (root.validationMode === "number") {
            if (!/^-?\d+(\.\d+)?$/.test(trimmed))
                return "请输入有效的数字内容"
        }
        return ""
    }

    readonly property bool valid: errorText.length === 0

    // ---------------- 对外信号 ----------------
    signal accepted()
    signal textEditedByUser(string currentText)

    // ---------------- 内部状态 ----------------
    property bool _showPassword: false

    implicitWidth: 320
    implicitHeight: mainLayout.implicitHeight

    function clear() {
        inputField.text = ""
        root.textEditedByUser("")
    }

    ColumnLayout {
        id: mainLayout
        width: parent.width
        spacing: 3

        // 顶部标题行（当 horizontalLabel === false 时显示）
        RowLayout {
            Layout.fillWidth: true
            visible: !root.horizontalLabel && root.label.length > 0
            spacing: 4

            Text {
                visible: root.required
                text: "*"
                font.pixelSize: 13
                font.bold: true
                color: "#dc2626"
            }

            Text {
                text: root.label
                font.pixelSize: 12
                font.bold: true
                color: "#334155"
            }

            Item { Layout.fillWidth: true }

            Text {
                visible: root.validationMode !== "none" && inputField.text.trim().length > 0 && root.valid
                text: "✓ 格式正确"
                font.pixelSize: 11
                font.bold: true
                color: "#16a34a"
            }
        }

        // 输入框行（支持左侧标题或纯输入框）
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Row {
                visible: root.horizontalLabel && root.label.length > 0
                Layout.preferredWidth: root.labelWidth
                spacing: 3

                Text {
                    visible: root.required
                    text: "*"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#dc2626"
                }

                Text {
                    text: root.label
                    font.pixelSize: 12
                    font.bold: true
                    color: "#334155"
                }
            }

            Rectangle {
                id: fieldBox
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                radius: 6
                color: root.enabled ? "#ffffff" : "#f8fafc"
                border.width: inputField.activeFocus ? 1.5 : 1
                border.color: !root.valid ? "#dc2626"
                            : (inputField.activeFocus ? root.accentColor : "#cbd5e1")

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    spacing: 4

                    TextInput {
                        id: inputField
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        font.pixelSize: 13
                        color: "#0f172a"
                        selectByMouse: true
                        clip: true
                        echoMode: (root.passwordMode && !root._showPassword) ? TextInput.Password : TextInput.Normal
                        onAccepted: root.accepted()
                        onTextEdited: root.textEditedByUser(text)

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: inputField.text.length === 0
                            text: root.placeholder
                            font.pixelSize: 12
                            color: "#94a3b8"
                        }
                    }

                    // 一键清空小按钮
                    Rectangle {
                        visible: inputField.text.length > 0 && root.enabled
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        radius: 10
                        color: clearMa.containsMouse ? "#e2e8f0" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            font.pixelSize: 10
                            color: "#64748b"
                        }

                        MouseArea {
                            id: clearMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.clear()
                                inputField.forceActiveFocus()
                            }
                        }
                    }

                    // 密码小眼睛显隐切换按钮
                    Rectangle {
                        visible: root.passwordMode
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 22
                        radius: 4
                        color: eyeMa.containsMouse ? "#f1f5f9" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: root._showPassword ? "🙈" : "👁"
                            font.pixelSize: 13
                        }

                        MouseArea {
                            id: eyeMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root._showPassword = !root._showPassword
                        }
                    }
                }
            }
        }

        // 错误红字提示栏
        Text {
            Layout.fillWidth: true
            Layout.leftMargin: (root.horizontalLabel && root.label.length > 0) ? (root.labelWidth + 8) : 2
            visible: !root.valid
            text: "⚠ " + root.errorText
            font.pixelSize: 11
            color: "#dc2626"
            elide: Text.ElideRight
        }
    }
}
