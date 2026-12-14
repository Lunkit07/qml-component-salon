import QtQuick

// ============================================================================
// CsTagFlow —— 随容器宽度自动换行的彩色标签管理组件（所属模块：SalonQt）
// 暴露 tags 字符串数组、editable、selectable、selectedTag，
// 方法 addTag(text)、removeTag(index)，信号 tagAdded、tagRemoved、tagClicked
// ============================================================================
Item {
    id: root

    property var tags: []
    property bool editable: true
    property bool selectable: true
    property string selectedTag: ""
    property real spacing: 8

    implicitWidth: 360
    implicitHeight: Math.max(34, flowBox.implicitHeight)

    signal tagAdded(string tag)
    signal tagRemoved(string tag, int index)
    signal tagClicked(string tag, int index)

    readonly property var _palettes: [
        { bg: "#eff6ff", border: "#93c5fd", fg: "#1d4ed8", activeBg: "#2563eb" },
        { bg: "#ecfdf5", border: "#6ee7b7", fg: "#047857", activeBg: "#059669" },
        { bg: "#fff7ed", border: "#fdba74", fg: "#c2410c", activeBg: "#ea580c" },
        { bg: "#f5f3ff", border: "#c4b5fd", fg: "#6d28d9", activeBg: "#7c3aed" },
        { bg: "#fdf2f8", border: "#f9a8d4", fg: "#be185d", activeBg: "#db2777" },
        { bg: "#ecfeff", border: "#67e8f9", fg: "#0e7490", activeBg: "#0891b2" },
        { bg: "#fefce8", border: "#fde047", fg: "#a16207", activeBg: "#ca8a04" }
    ]

    function addTag(text) {
        const clean = String(text === undefined || text === null ? "" : text).trim()
        if (clean === "")
            return false
        const cur = root.tags ? root.tags.slice() : []
        if (cur.indexOf(clean) >= 0)
            return false
        cur.push(clean)
        root.tags = cur
        root.tagAdded(clean)
        return true
    }

    function removeTag(index) {
        const cur = root.tags ? root.tags.slice() : []
        if (index < 0 || index >= cur.length)
            return false
        const removed = cur[index]
        cur.splice(index, 1)
        root.tags = cur
        if (root.selectedTag === removed)
            root.selectedTag = ""
        root.tagRemoved(removed, index)
        return true
    }

    function clearTags() {
        root.tags = []
        root.selectedTag = ""
    }

    Flow {
        id: flowBox
        width: parent.width
        spacing: root.spacing

        add: Transition {
            NumberAnimation { properties: "opacity,scale"; from: 0.2; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
        }
        move: Transition {
            NumberAnimation { properties: "x,y"; duration: 150; easing.type: Easing.OutCubic }
        }

        Repeater {
            model: root.tags
            delegate: Rectangle {
                id: chip
                required property int index
                required property string modelData

                readonly property var pal: root._palettes[index % root._palettes.length]
                readonly property bool isSelected: root.selectable && root.selectedTag === modelData

                height: 30
                width: chipRow.implicitWidth + 20
                radius: 15
                color: isSelected ? pal.activeBg : pal.bg
                border.color: isSelected ? pal.activeBg : (chipHover.containsMouse ? pal.activeBg : pal.border)
                border.width: 1.2

                MouseArea {
                    id: chipHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.selectable) {
                            root.selectedTag = (root.selectedTag === chip.modelData) ? "" : chip.modelData
                        }
                        root.tagClicked(chip.modelData, chip.index)
                    }
                }

                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (chip.isSelected ? "✓ " : "# ") + chip.modelData
                        font.pixelSize: 12
                        font.bold: true
                        color: chip.isSelected ? "#ffffff" : chip.pal.fg
                    }

                    Rectangle {
                        visible: root.editable
                        width: 17
                        height: 17
                        radius: 8.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: delArea.containsMouse
                               ? (chip.isSelected ? "#44ffffff" : Qt.rgba(0, 0, 0, 0.12))
                               : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            font.pixelSize: 13
                            font.bold: true
                            color: chip.isSelected ? "#ffffff" : chip.pal.fg
                        }

                        MouseArea {
                            id: delArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.removeTag(chip.index)
                        }
                    }
                }
            }
        }
    }

    Text {
        visible: !root.tags || root.tags.length === 0
        anchors.verticalCenter: parent.verticalCenter
        text: "暂无标签，请在上方输入新标签后点击添加"
        font.pixelSize: 12
        color: "#94a3b8"
    }
}
