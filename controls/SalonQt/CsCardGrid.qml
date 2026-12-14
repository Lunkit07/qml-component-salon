import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsCardGrid —— 自适应办公应用/书签卡片网格控件（所属模块：SalonQt）
// 支持：动态调整每行列数、按分类过滤、动态新增/删除卡片、悬停高亮与点击回调
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var cards: []
    property int columnsCount: 3
    property string categoryFilter: ""
    property bool removable: true
    property int cardHeight: 98
    property int gridSpacing: 10
    property color borderColor: "#e2e8f0"

    readonly property var _filteredCards: {
        const filter = (categoryFilter || "").trim()
        const src = cards || []
        const list = []
        for (let i = 0; i < src.length; ++i) {
            const c = src[i]
            if (!c) continue
            if (filter.length > 0 && filter !== "全部" && String(c.category || "") !== filter)
                continue
            list.push({ sourceIndex: i, data: c })
        }
        return list
    }

    // ---------------- 对外信号 ----------------
    signal cardClicked(int index, var card)

    implicitWidth: 460
    implicitHeight: 340

    function _cloneCard(c) {
        return {
            title: String(c && c.title !== undefined ? c.title : "未命名卡片"),
            subtitle: String(c && c.subtitle !== undefined ? c.subtitle : ""),
            category: String(c && c.category ? c.category : "工具"),
            accentColor: String(c && c.accentColor ? c.accentColor : "#2563eb"),
            icon: String(c && c.icon ? c.icon : "📌")
        }
    }

    // ---------------- 对外公开方法 ----------------
    function resetCards(arr) {
        const src = arr || []
        const out = []
        for (let i = 0; i < src.length; ++i)
            out.push(_cloneCard(src[i]))
        cards = out
    }

    function addCard(title, subtitle, category, accentColor) {
        const cleanTitle = String(title || "").trim()
        if (cleanTitle.length === 0)
            return false
        const newCard = {
            title: cleanTitle,
            subtitle: String(subtitle || "点击打开此常用办公入口"),
            category: String(category || "工具"),
            accentColor: String(accentColor || "#2563eb"),
            icon: "🚀"
        }
        const next = [newCard].concat((cards || []).map(_cloneCard))
        cards = next
        return true
    }

    function removeCard(idx) {
        const cur = cards || []
        if (idx < 0 || idx >= cur.length)
            return false
        const next = cur.map(_cloneCard)
        next.splice(idx, 1)
        cards = next
        return true
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#f8fafc"
        border.color: root.borderColor
        clip: true

        Flickable {
            id: gridFlick
            anchors.fill: parent
            anchors.margins: 10
            contentWidth: width
            contentHeight: cardGrid.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            Grid {
                id: cardGrid
                width: gridFlick.width
                columns: Math.max(1, root.columnsCount)
                spacing: root.gridSpacing

                readonly property real cellWidth: Math.max(110, Math.floor((width - (columns - 1) * spacing) / columns))

                Repeater {
                    model: root._filteredCards
                    delegate: Rectangle {
                        id: cardBox
                        required property int index
                        required property var modelData

                        readonly property int srcIndex: modelData.sourceIndex
                        readonly property var cardObj: modelData.data
                        readonly property color accent: cardObj && cardObj.accentColor ? cardObj.accentColor : "#2563eb"

                        width: cardGrid.cellWidth
                        height: root.cardHeight
                        radius: 8
                        color: "#ffffff"
                        border.color: cardMouse.containsMouse ? accent : "#e2e8f0"
                        border.width: cardMouse.containsMouse ? 1.5 : 1
                        clip: true

                        // 左侧主题装饰色条
                        Rectangle {
                            x: 0
                            y: 0
                            width: 5
                            height: parent.height
                            color: cardBox.accent
                        }

                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.cardClicked(cardBox.srcIndex, cardBox.cardObj)
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            anchors.topMargin: 10
                            anchors.bottomMargin: 10
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    text: cardBox.cardObj && cardBox.cardObj.icon ? cardBox.cardObj.icon : "📌"
                                    font.pixelSize: 16
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: cardBox.cardObj ? cardBox.cardObj.title : ""
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#0f172a"
                                    elide: Text.ElideRight
                                }

                                Rectangle {
                                    Layout.preferredHeight: 20
                                    Layout.preferredWidth: catTxt.implicitWidth + 12
                                    radius: 10
                                    color: Qt.rgba(cardBox.accent.r, cardBox.accent.g, cardBox.accent.b, 0.12)

                                    Text {
                                        id: catTxt
                                        anchors.centerIn: parent
                                        text: cardBox.cardObj ? cardBox.cardObj.category : ""
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: cardBox.accent
                                    }
                                }

                                Rectangle {
                                    visible: root.removable
                                    Layout.preferredWidth: 20
                                    Layout.preferredHeight: 20
                                    radius: 10
                                    color: rmMouse.containsMouse ? "#fee2e2" : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "✕"
                                        font.pixelSize: 10
                                        color: rmMouse.containsMouse ? "#dc2626" : "#94a3b8"
                                    }

                                    MouseArea {
                                        id: rmMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.removeCard(cardBox.srcIndex)
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: cardBox.cardObj ? cardBox.cardObj.subtitle : ""
                                font.pixelSize: 12
                                color: "#64748b"
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                maximumLineCount: 2
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root._filteredCards.length === 0
                text: "该分类下暂无办公应用卡片"
                font.pixelSize: 13
                color: "#94a3b8"
            }
        }
    }
}
