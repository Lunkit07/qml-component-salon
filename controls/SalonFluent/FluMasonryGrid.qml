import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluMasonryGrid —— 基于 FluentUI FluStaggeredLayout 封装的自适应多列瀑布流卡片墙（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 360
    radius: 8
    color: FluTheme.dark ? "#202023" : "#f8fafc"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    property int columnWidth: 185
    // 卡片数组：[{ title: "城市骑行路线", summary: "...", tag: "户外运动", colorHex: "#0ea5e9" }]
    property var cards: []

    readonly property int cardCount: _cardsData.length

    signal cardAdded(var card)
    signal cardRemoved(int index, var card)
    signal cardClicked(int index, var card)

    property var _cardsData: []
    property bool _ready: false

    readonly property var _palette: [
        "#0ea5e9", "#10b981", "#f59e0b", "#8b5cf6", "#ef4444", "#ec4899", "#14b8a6", "#3b82f6"
    ]

    ListModel {
        id: waterfallModel
    }

    onCardsChanged: {
        if (_ready) {
            _loadFromArray(cards)
        }
    }

    onColumnWidthChanged: {
        if (_ready) {
            relayoutTimer.restart()
        }
    }

    onWidthChanged: {
        if (_ready) {
            relayoutTimer.restart()
        }
    }

    Timer {
        id: relayoutTimer
        interval: 25
        onTriggered: root._rebuildStaggered()
    }

    Component.onCompleted: {
        _ready = true
        _loadFromArray(cards)
    }

    function _normalizeCard(obj, idx) {
        const fallbackColor = _palette[idx % _palette.length]
        const summaryStr = obj && obj.summary !== undefined ? String(obj.summary) : ""
        // 根据内容长度生成自然的封面高度差异，让瀑布流错落有致
        const coverH = (obj && obj.coverHeight) ? Number(obj.coverHeight) : (48 + ((summaryStr.length * 13 + idx * 23) % 46))
        return {
            title: obj && obj.title ? String(obj.title) : "生活灵感卡片",
            summary: summaryStr,
            tag: obj && obj.tag ? String(obj.tag) : "周末灵感",
            colorHex: obj && obj.colorHex ? String(obj.colorHex) : fallbackColor,
            likes: obj && obj.likes !== undefined ? Number(obj.likes) : (18 + (idx * 17) % 80),
            coverHeight: coverH
        }
    }

    function _loadFromArray(list) {
        const arr = []
        if (list) {
            for (let i = 0; i < list.length; ++i) {
                arr.push(_normalizeCard(list[i], i))
            }
        }
        _cardsData = arr
        _rebuildStaggered()
    }

    function _rebuildStaggered() {
        if (!_ready) return
        staggeredView.clear()
        for (let i = 0; i < _cardsData.length; ++i) {
            waterfallModel.append(_cardsData[i])
        }
    }

    function addCard(title, summary, tag, colorHex) {
        const t = String(title || "").trim() || "周末新灵感"
        const s = String(summary || "").trim() || "记录生活中的美好瞬间与实用心得分享。"
        const tg = String(tag || "").trim() || "新发布"
        const col = String(colorHex || "").trim() || _palette[_cardsData.length % _palette.length]
        const card = _normalizeCard({
            title: t,
            summary: s,
            tag: tg,
            colorHex: col,
            likes: 1
        }, _cardsData.length)
        _cardsData = [card].concat(_cardsData)
        _rebuildStaggered()
        masonryFlick.contentY = 0
        cardAdded(card)
    }

    function removeCard(idx) {
        if (idx < 0 || idx >= _cardsData.length) return
        const removed = _cardsData[idx]
        const next = []
        for (let i = 0; i < _cardsData.length; ++i) {
            if (i !== idx) next.push(_cardsData[i])
        }
        _cardsData = next
        _rebuildStaggered()
        cardRemoved(idx, removed)
    }

    function resetCards(list) {
        _loadFromArray(list !== undefined ? list : cards)
        masonryFlick.contentY = 0
    }

    Flickable {
        id: masonryFlick
        anchors.fill: parent
        anchors.margins: 10
        contentWidth: width
        contentHeight: Math.max(height, staggeredView.implicitHeight + 12)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        FluStaggeredLayout {
            id: staggeredView
            width: Math.max(root.columnWidth, masonryFlick.width - 8)
            itemWidth: root.columnWidth
            rowSpacing: 10
            colSpacing: 10
            model: waterfallModel

            delegate: Rectangle {
                id: cardBox
                // 必须在实例化时预先给定宽度，确保 FluStaggeredLayout.onItemAdded 读取 item.height 时多行文本高度已算准
                width: root.columnWidth
                height: coverBanner.height + bodyCol.implicitHeight + 22
                radius: 8
                color: FluTheme.dark ? "#2b2b30" : "#ffffff"
                border.color: cardHover.hovered ? accentColor : (FluTheme.dark ? "#3f3f46" : "#e2e8f0")
                clip: true

                readonly property color accentColor: colorHex || "#0ea5e9"

                HoverHandler { id: cardHover }

                // 顶部彩色渐变封面条（纯 QML 绘制，无外部图片依赖）
                Rectangle {
                    id: coverBanner
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: coverHeight
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: cardBox.accentColor }
                        GradientStop { position: 1.0; color: Qt.lighter(cardBox.accentColor, 1.25) }
                    }

                    // 装饰半透明圆环
                    Rectangle {
                        width: 56; height: 56; radius: 28
                        x: parent.width - 42; y: -16
                        color: Qt.rgba(1, 1, 1, 0.16)
                    }

                    // 分类胶囊标签
                    Rectangle {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: 8
                        width: tagTxt.implicitWidth + 14
                        height: 20
                        radius: 10
                        color: Qt.rgba(0, 0, 0, 0.28)
                        Text {
                            id: tagTxt
                            anchors.centerIn: parent
                            text: tag
                            font.pixelSize: 11
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    // 右上角删除小按钮
                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 6
                        width: 20; height: 20; radius: 10
                        color: delArea.containsMouse ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(0, 0, 0, 0.25)
                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: delArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.removeCard(index)
                        }
                    }
                }

                Column {
                    id: bodyCol
                    anchors.top: coverBanner.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    spacing: 6

                    Text {
                        width: parent.width
                        text: title
                        font.pixelSize: 13
                        font.bold: true
                        color: FluTheme.dark ? "#f4f4f5" : "#0f172a"
                        wrapMode: Text.Wrap
                    }

                    Text {
                        width: parent.width
                        text: summary
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#a1a1aa" : "#475569"
                        wrapMode: Text.Wrap
                    }

                    RowLayout {
                        width: parent.width
                        Text {
                            text: "♥ " + likes + " 人喜欢"
                            font.pixelSize: 11
                            color: cardBox.accentColor
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "点击查看"
                            font.pixelSize: 11
                            color: FluTheme.dark ? "#71717a" : "#94a3b8"
                        }
                    }
                }

                MouseArea {
                    anchors.top: coverBanner.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (index >= 0 && index < root._cardsData.length) {
                            root._cardsData[index].likes += 1
                            const picked = root._cardsData[index]
                            waterfallModel.setProperty(index, "likes", picked.likes)
                            root.cardClicked(index, picked)
                        }
                    }
                }
            }
        }

        FluText {
            anchors.centerIn: parent
            visible: waterfallModel.count === 0
            text: "暂无卡片，请在上方发布一张新卡片"
            color: FluTheme.dark ? "#71717a" : "#94a3b8"
        }
    }
}
