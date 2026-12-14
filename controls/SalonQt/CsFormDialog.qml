import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsFormDialog —— 通用表单录入弹窗（所属模块：SalonQt）
// 暴露 dialogTitle、fields 数组 [{ key, label, value, placeholder }]、
// openWithValues(obj) 方法、submitted(var values) 信号
// ============================================================================
Popup {
    id: dlg

    property string dialogTitle: "编辑表单信息"
    property string confirmText: "确认保存"
    property string cancelText: "取消"
    property color accentColor: "#2563eb"

    // fields 格式：[{ key: "name", label: "收件人", value: "王小明", placeholder: "请输入姓名" }, ...]
    property var fields: []

    property var _draft: ({})
    property int syncTicket: 0
    property bool _openedByMethod: false

    signal submitted(var values)
    signal canceled()

    parent: Overlay.overlay
    modal: true
    focus: true
    padding: 0
    closePolicy: Popup.CloseOnEscape

    width: Math.min(460, parent ? parent.width - 40 : 460)
    height: cardCol.implicitHeight + 36
    x: Math.round(((parent ? parent.width : width) - width) / 2)
    y: Math.round(((parent ? parent.height : height) - height) / 2)

    Overlay.modal: Rectangle {
        color: "#550f172a"
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: 180; easing.type: Easing.OutCubic }
        }
    }

    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 120; easing.type: Easing.InCubic }
    }

    function openWithValues(obj) {
        const nextDraft = {}
        const list = dlg.fields || []
        for (let i = 0; i < list.length; ++i) {
            const f = list[i]
            if (!f || !f.key)
                continue
            if (obj && obj[f.key] !== undefined && obj[f.key] !== null)
                nextDraft[f.key] = String(obj[f.key])
            else if (f.value !== undefined && f.value !== null)
                nextDraft[f.key] = String(f.value)
            else
                nextDraft[f.key] = ""
        }
        dlg._draft = nextDraft
        dlg._openedByMethod = true
        dlg.syncTicket += 1
        dlg.open()
    }

    function submitForm() {
        const result = {}
        const list = dlg.fields || []
        for (let i = 0; i < list.length; ++i) {
            const f = list[i]
            if (!f || !f.key)
                continue
            const val = dlg._draft[f.key] !== undefined ? String(dlg._draft[f.key]) : (f.value !== undefined ? String(f.value) : "")
            result[f.key] = val
        }
        dlg.submitted(result)
        dlg.close()
    }

    onAboutToShow: {
        if (!dlg._openedByMethod) {
            const nextDraft = {}
            const list = dlg.fields || []
            for (let i = 0; i < list.length; ++i) {
                const f = list[i]
                if (f && f.key)
                    nextDraft[f.key] = f.value !== undefined && f.value !== null ? String(f.value) : ""
            }
            dlg._draft = nextDraft
            dlg.syncTicket += 1
        }
        dlg._openedByMethod = false
    }

    background: Rectangle {
        radius: 12
        color: "#ffffff"
        border.color: "#cbd5e1"
        border.width: 1
    }

    contentItem: Item {
        ColumnLayout {
            id: cardCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 14

            // 1. 标题栏
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.preferredWidth: 4
                    Layout.preferredHeight: 18
                    radius: 2
                    color: dlg.accentColor
                }

                Text {
                    Layout.fillWidth: true
                    text: dlg.dialogTitle
                    font.pixelSize: 16
                    font.bold: true
                    color: "#0f172a"
                    elide: Text.ElideRight
                }

                ToolButton {
                    text: "✕"
                    implicitWidth: 28
                    implicitHeight: 28
                    onClicked: {
                        dlg.canceled()
                        dlg.close()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#e2e8f0"
            }

            // 2. 动态表单项列表
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: dlg.fields
                    delegate: ColumnLayout {
                        id: fieldRow
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 4

                        readonly property string fieldKey: modelData && modelData.key ? String(modelData.key) : ("field_" + index)

                        function syncFromDraft() {
                            const v = dlg._draft[fieldKey] !== undefined
                                      ? String(dlg._draft[fieldKey])
                                      : (modelData && modelData.value !== undefined ? String(modelData.value) : "")
                            if (fieldInput.text !== v)
                                fieldInput.text = v
                            if (index === 0 && dlg.visible)
                                fieldInput.forceActiveFocus()
                        }

                        Text {
                            text: (fieldRow.modelData && fieldRow.modelData.label) ? fieldRow.modelData.label : fieldRow.fieldKey
                            font.pixelSize: 13
                            font.bold: true
                            color: "#334155"
                        }

                        TextField {
                            id: fieldInput
                            Layout.fillWidth: true
                            implicitHeight: 34
                            font.pixelSize: 13
                            selectByMouse: true
                            placeholderText: (fieldRow.modelData && fieldRow.modelData.placeholder) ? fieldRow.modelData.placeholder : "请输入内容..."
                            Component.onCompleted: fieldRow.syncFromDraft()
                            onTextChanged: {
                                dlg._draft[fieldRow.fieldKey] = text
                            }
                            onAccepted: {
                                if (fieldRow.index === dlg.fields.length - 1)
                                    dlg.submitForm()
                            }

                            Connections {
                                target: dlg
                                function onSyncTicketChanged() {
                                    fieldRow.syncFromDraft()
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#e2e8f0"
            }

            // 3. 底部操作按钮
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Item { Layout.fillWidth: true }

                Button {
                    text: dlg.cancelText
                    implicitWidth: 88
                    implicitHeight: 34
                    onClicked: {
                        dlg.canceled()
                        dlg.close()
                    }
                }

                Button {
                    text: dlg.confirmText
                    highlighted: true
                    implicitWidth: 104
                    implicitHeight: 34
                    onClicked: dlg.submitForm()
                }
            }
        }
    }
}
