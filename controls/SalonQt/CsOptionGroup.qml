import QtQuick
import QtQuick.Controls.Basic

// ============================================================================
// CsOptionGroup —— 胶囊单选 / 多选标签组控件（所属模块：SalonQt）
// 支持：单选模式 (selectedValue) 与多选模式 (selectedValues)，自动换行 Flow 排布
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var options: []
    property bool multiSelect: false
    property string selectedValue: ""
    property var selectedValues: []
    property bool pill: true
    property color accentColor: "#2563eb"
    property int itemHeight: 32
    property int spacing: 8

    // ---------------- 对外信号 ----------------
    signal selectionChanged(var current)

    implicitWidth: 320
    implicitHeight: optionFlow.implicitHeight

    function _labelOf(item) {
        if (item !== null && typeof item === "object")
            return String(item.label !== undefined ? item.label : item.value)
        return String(item)
    }

    function _valueOf(item) {
        if (item !== null && typeof item === "object")
            return String(item.value !== undefined ? item.value : item.label)
        return String(item)
    }

    function _isSelected(val) {
        if (multiSelect)
            return (selectedValues || []).indexOf(val) >= 0
        return selectedValue === val
    }

    // ---------------- 对外公开方法 ----------------
    function toggleOption(val) {
        const sVal = String(val)
        if (multiSelect) {
            const cur = (selectedValues || []).slice()
            const idx = cur.indexOf(sVal)
            if (idx >= 0)
                cur.splice(idx, 1)
            else
                cur.push(sVal)
            selectedValues = cur
            selectedValue = cur.length > 0 ? cur[0] : ""
            selectionChanged(cur)
        } else {
            if (selectedValue !== sVal) {
                selectedValue = sVal
                selectedValues = [sVal]
                selectionChanged(sVal)
            }
        }
    }

    function clearSelection() {
        selectedValues = []
        if (!multiSelect && options && options.length > 0)
            selectedValue = _valueOf(options[0])
        else
            selectedValue = ""
        selectionChanged(multiSelect ? selectedValues : selectedValue)
    }

    Component.onCompleted: {
        if (!multiSelect && selectedValue === "" && options && options.length > 0) {
            selectedValue = _valueOf(options[0])
            selectedValues = [selectedValue]
        }
    }

    Flow {
        id: optionFlow
        width: parent.width
        spacing: root.spacing

        Repeater {
            model: root.options
            delegate: Rectangle {
                id: chip
                required property int index
                required property var modelData

                readonly property string optLabel: root._labelOf(modelData)
                readonly property string optVal: root._valueOf(modelData)
                readonly property bool chosen: {
                    root.selectedValue
                    root.selectedValues
                    return root._isSelected(optVal)
                }

                width: chipRow.implicitWidth + 24
                height: root.itemHeight
                radius: root.pill ? height / 2 : 6
                color: chosen ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.14)
                              : (chipMouse.containsMouse ? "#f1f5f9" : "#ffffff")
                border.color: chosen ? root.accentColor : (chipMouse.containsMouse ? "#94a3b8" : "#cbd5e1")
                border.width: chosen ? 1.5 : 1

                Behavior on color { ColorAnimation { duration: 120 } }

                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        visible: chip.chosen
                        text: root.multiSelect ? "✓" : "●"
                        font.pixelSize: root.multiSelect ? 12 : 9
                        font.bold: true
                        color: root.accentColor
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: chip.optLabel
                        font.pixelSize: 13
                        font.bold: chip.chosen
                        color: chip.chosen ? root.accentColor : "#334155"
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleOption(chip.optVal)
                }
            }
        }
    }
}
