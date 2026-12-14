import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsTodoList —— 可交互待办事项清单控件（所属模块：SalonQt）
// 支持：勾选完成自动划线、双击原地修改文字、一键置顶、上下移动排序、左滑操作与批量清理完成项
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var items: []
    property color accentColor: "#2563eb"
    property color borderColor: "#e2e8f0"
    property int rowHeight: 44

    readonly property int totalCount: items ? items.length : 0
    readonly property int completedCount: {
        let cnt = 0
        const arr = items || []
        for (let i = 0; i < arr.length; ++i) {
            if (arr[i] && arr[i].done)
                cnt += 1
        }
        return cnt
    }

    // ---------------- 对外信号 ----------------
    signal todoChanged(string action, string detail)

    // ---------------- 内部状态 ----------------
    property int _editingIndex: -1

    implicitWidth: 380
    implicitHeight: 340

    function _cloneItem(it) {
        return {
            text: String(it && it.text !== undefined ? it.text : ""),
            tag: String(it && it.tag ? it.tag : "日常"),
            done: !!(it && it.done),
            pinned: !!(it && it.pinned)
        }
    }

    function _tagPalette(tag) {
        const t = String(tag || "")
        if (t === "会议" || t === "工作") return { bg: "#dbeafe", fg: "#1d4ed8" }
        if (t === "差旅" || t === "客户") return { bg: "#ede9fe", fg: "#6d28d9" }
        if (t === "财务" || t === "紧急") return { bg: "#ffedd5", fg: "#c2410c" }
        return { bg: "#dcfce7", fg: "#15803d" }
    }

    // ---------------- 对外公开方法 ----------------
    function resetItems(arr) {
        const out = []
        const src = arr || []
        for (let i = 0; i < src.length; ++i)
            out.push(_cloneItem(src[i]))
        _editingIndex = -1
        items = out
    }

    function addTodo(text, tag) {
        const clean = String(text || "").trim()
        if (clean.length === 0)
            return false
        const newItem = {
            text: clean,
            tag: String(tag || "日常"),
            done: false,
            pinned: false
        }
        const next = (items || []).map(_cloneItem)
        let insertPos = 0
        while (insertPos < next.length && next[insertPos].pinned)
            insertPos += 1
        next.splice(insertPos, 0, newItem)
        _editingIndex = -1
        items = next
        todoChanged("add", clean)
        return true
    }

    function removeCompleted() {
        const cur = items || []
        const next = []
        let removed = 0
        for (let i = 0; i < cur.length; ++i) {
            if (cur[i] && cur[i].done)
                removed += 1
            else
                next.push(_cloneItem(cur[i]))
        }
        _editingIndex = -1
        items = next
        todoChanged("removeCompleted", "清理了 " + removed + " 条已完成待办")
        return removed
    }

    function toggleTodo(idx) {
        const cur = items || []
        if (idx < 0 || idx >= cur.length)
            return
        const next = cur.map(_cloneItem)
        next[idx].done = !next[idx].done
        items = next
        todoChanged("toggle", (next[idx].done ? "已完成：" : "设为未完成：") + next[idx].text)
    }

    function updateTodoText(idx, newText) {
        const cur = items || []
        const clean = String(newText || "").trim()
        _editingIndex = -1
        if (idx < 0 || idx >= cur.length || clean.length === 0)
            return
        if (cur[idx].text === clean)
            return
        const next = cur.map(_cloneItem)
        next[idx].text = clean
        items = next
        todoChanged("edit", clean)
    }

    function togglePin(idx) {
        const cur = items || []
        if (idx < 0 || idx >= cur.length)
            return
        const next = cur.map(_cloneItem)
        const target = next.splice(idx, 1)[0]
        target.pinned = !target.pinned
        if (target.pinned) {
            next.unshift(target)
        } else {
            let pos = 0
            while (pos < next.length && next[pos].pinned)
                pos += 1
            next.splice(pos, 0, target)
        }
        _editingIndex = -1
        items = next
        todoChanged("pin", (target.pinned ? "已置顶：" : "取消置顶：") + target.text)
    }

    function moveTodo(idx, delta) {
        const cur = items || []
        const targetIdx = idx + delta
        if (idx < 0 || idx >= cur.length || targetIdx < 0 || targetIdx >= cur.length)
            return
        const next = cur.map(_cloneItem)
        const tmp = next[idx]
        next[idx] = next[targetIdx]
        next[targetIdx] = tmp
        _editingIndex = -1
        items = next
        todoChanged("move", tmp.text)
    }

    function removeTodo(idx) {
        const cur = items || []
        if (idx < 0 || idx >= cur.length)
            return
        const next = cur.map(_cloneItem)
        const removed = next.splice(idx, 1)[0]
        _editingIndex = -1
        items = next
        todoChanged("remove", removed.text)
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        ListView {
            id: listView
            anchors.fill: parent
            anchors.margins: 6
            spacing: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.items
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: SwipeDelegate {
                id: swipeItem
                required property int index
                required property var modelData

                readonly property bool isDone: !!(modelData && modelData.done)
                readonly property bool isPinned: !!(modelData && modelData.pinned)
                readonly property bool isEditing: root._editingIndex === index
                readonly property var tagPal: root._tagPalette(modelData ? modelData.tag : "")

                width: listView.width
                height: root.rowHeight
                padding: 0
                swipe.enabled: !isEditing

                background: Rectangle {
                    radius: 7
                    color: swipeItem.isPinned ? "#fffbeb"
                         : (swipeItem.hovered ? "#f8fafc" : "#ffffff")
                    border.color: swipeItem.isPinned ? "#fde68a"
                                : (swipeItem.hovered ? "#cbd5e1" : "#f1f5f9")
                }

                // 左滑露出的快捷操作区
                swipe.right: Row {
                    anchors.right: parent.right
                    height: parent.height
                    spacing: 4

                    Rectangle {
                        width: 54
                        height: parent.height
                        radius: 6
                        color: "#f59e0b"

                        Text {
                            anchors.centerIn: parent
                            text: swipeItem.isPinned ? "取消顶" : "置顶"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#ffffff"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                swipeItem.swipe.close()
                                root.togglePin(swipeItem.index)
                            }
                        }
                    }

                    Rectangle {
                        width: 54
                        height: parent.height
                        radius: 6
                        color: "#ef4444"

                        Text {
                            anchors.centerIn: parent
                            text: "删除"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#ffffff"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                swipeItem.swipe.close()
                                root.removeTodo(swipeItem.index)
                            }
                        }
                    }
                }

                contentItem: RowLayout {
                    spacing: 8

                    Item { Layout.preferredWidth: 4 }

                    // 1. 勾选圆框
                    Item {
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20

                        Rectangle {
                            anchors.fill: parent
                            radius: 10
                            color: swipeItem.isDone ? "#16a34a" : "#ffffff"
                            border.color: swipeItem.isDone ? "#16a34a" : "#94a3b8"
                            border.width: 1.5

                            Text {
                                anchors.centerIn: parent
                                visible: swipeItem.isDone
                                text: "✓"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#ffffff"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleTodo(swipeItem.index)
                        }
                    }

                    // 2. 置顶标记与分类胶囊
                    Text {
                        visible: swipeItem.isPinned
                        text: "📌"
                        font.pixelSize: 12
                    }

                    Rectangle {
                        Layout.preferredHeight: 20
                        Layout.preferredWidth: tagTxt.implicitWidth + 12
                        radius: 10
                        color: swipeItem.tagPal.bg

                        Text {
                            id: tagTxt
                            anchors.centerIn: parent
                            text: swipeItem.modelData && swipeItem.modelData.tag ? swipeItem.modelData.tag : "日常"
                            font.pixelSize: 11
                            font.bold: true
                            color: swipeItem.tagPal.fg
                        }
                    }

                    // 3. 待办文字（双击原地修改）
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Text {
                            anchors.fill: parent
                            visible: !swipeItem.isEditing
                            text: swipeItem.modelData ? String(swipeItem.modelData.text) : ""
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 13
                            font.strikeout: swipeItem.isDone
                            color: swipeItem.isDone ? "#94a3b8" : "#1e293b"
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            anchors.fill: parent
                            visible: !swipeItem.isEditing
                            cursorShape: Qt.IBeamCursor
                            onDoubleClicked: {
                                root._editingIndex = swipeItem.index
                            }
                        }

                        Loader {
                            anchors.fill: parent
                            anchors.topMargin: 6
                            anchors.bottomMargin: 6
                            active: swipeItem.isEditing
                            sourceComponent: TextField {
                                text: swipeItem.modelData ? String(swipeItem.modelData.text) : ""
                                font.pixelSize: 13
                                selectByMouse: true
                                padding: 4
                                Component.onCompleted: {
                                    forceActiveFocus()
                                    selectAll()
                                }
                                onAccepted: root.updateTodoText(swipeItem.index, text)
                                onActiveFocusChanged: {
                                    if (!activeFocus && swipeItem.isEditing)
                                        root.updateTodoText(swipeItem.index, text)
                                }
                                Keys.onEscapePressed: root._editingIndex = -1
                            }
                        }
                    }

                    // 4. 右侧直观操作小按钮（置顶 / 上移 / 下移 / 删除）
                    Row {
                        spacing: 3
                        Layout.rightMargin: 8

                        ToolButton {
                            implicitWidth: 24
                            implicitHeight: 24
                            text: swipeItem.isPinned ? "★" : "☆"
                            font.pixelSize: 13
                            onClicked: root.togglePin(swipeItem.index)
                        }

                        ToolButton {
                            implicitWidth: 24
                            implicitHeight: 24
                            enabled: swipeItem.index > 0
                            text: "↑"
                            font.pixelSize: 12
                            onClicked: root.moveTodo(swipeItem.index, -1)
                        }

                        ToolButton {
                            implicitWidth: 24
                            implicitHeight: 24
                            enabled: swipeItem.index < root.totalCount - 1
                            text: "↓"
                            font.pixelSize: 12
                            onClicked: root.moveTodo(swipeItem.index, 1)
                        }

                        ToolButton {
                            implicitWidth: 24
                            implicitHeight: 24
                            text: "✕"
                            font.pixelSize: 11
                            onClicked: root.removeTodo(swipeItem.index)
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.totalCount === 0
                text: "🎉 今日待办已全部完成！在上方输入框添加新事项吧"
                font.pixelSize: 13
                color: "#94a3b8"
            }
        }
    }
}
