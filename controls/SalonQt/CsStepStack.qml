import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsStepStack —— 带平滑左右推入 + 淡入转场动画的多步向导容器（所属模块：SalonQt）
// 子项直接放入多个 Item 作为各个步骤页，调用 next() / previous() / goTo(index) 切换
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property int currentIndex: 0
    property var stepTitles: []
    property bool showStepHeader: true
    property int animationDuration: 240
    property color accentColor: "#2563eb"
    property color borderColor: "#e2e8f0"

    default property alias pages: stepHost.data

    readonly property int count: stepHost.children.length
    readonly property real pageWidth: viewport.width
    readonly property real pageHeight: viewport.height

    // ---------------- 对外信号 ----------------
    signal stepChanged(int index)

    // ---------------- 内部状态 ----------------
    property int _lastIndex: 0
    property real _slideStartX: 36

    implicitWidth: 460
    implicitHeight: 360

    function _syncChildrenLayout() {
        const kids = stepHost.children
        const n = kids.length
        if (n === 0) return
        const safeIdx = Math.max(0, Math.min(n - 1, root.currentIndex))
        for (let i = 0; i < n; ++i) {
            const pageItem = kids[i]
            pageItem.x = 0
            pageItem.y = 0
            pageItem.width = viewport.width
            pageItem.height = viewport.height
            pageItem.visible = (i === safeIdx)
        }
    }

    function _playTransition(fromIdx, toIdx) {
        _slideStartX = (toIdx >= fromIdx) ? 42 : -42
        transitionAnim.stop()
        transitionAnim.start()
    }

    // ---------------- 对外公开方法 ----------------
    function goTo(idx) {
        const n = stepHost.children.length
        if (n === 0) return
        const target = Math.max(0, Math.min(n - 1, idx))
        if (target === currentIndex) return
        const prev = currentIndex
        _lastIndex = prev
        currentIndex = target
        _syncChildrenLayout()
        _playTransition(prev, target)
        stepChanged(currentIndex)
    }

    function next() {
        if (currentIndex < count - 1)
            goTo(currentIndex + 1)
    }

    function previous() {
        if (currentIndex > 0)
            goTo(currentIndex - 1)
    }

    onCurrentIndexChanged: _syncChildrenLayout()
    Component.onCompleted: _syncChildrenLayout()

    ParallelAnimation {
        id: transitionAnim
        NumberAnimation {
            target: stepHost
            property: "x"
            from: root._slideStartX
            to: 0
            duration: root.animationDuration
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: stepHost
            property: "opacity"
            from: 0.15
            to: 1.0
            duration: root.animationDuration
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // 顶部步骤指示胶囊条（可选）
            Rectangle {
                visible: root.showStepHeader && root.stepTitles && root.stepTitles.length > 0
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                color: "#f8fafc"

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: root.borderColor
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    Repeater {
                        model: root.stepTitles
                        delegate: RowLayout {
                            required property int index
                            required property string modelData

                            readonly property bool isDone: index < root.currentIndex
                            readonly property bool isCur: index === root.currentIndex

                            spacing: 6

                            Rectangle {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                radius: 11
                                color: isDone ? "#16a34a" : (isCur ? root.accentColor : "#e2e8f0")

                                Text {
                                    anchors.centerIn: parent
                                    text: isDone ? "✓" : String(index + 1)
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: (isDone || isCur) ? "#ffffff" : "#64748b"
                                }
                            }

                            Text {
                                text: modelData
                                font.pixelSize: 12
                                font.bold: isCur
                                color: isCur ? root.accentColor : (isDone ? "#1e293b" : "#94a3b8")
                            }

                            Text {
                                visible: index < root.stepTitles.length - 1
                                text: "→"
                                font.pixelSize: 12
                                color: "#cbd5e1"
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            // 步骤页面动画视口
            Item {
                id: viewport
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                onWidthChanged: root._syncChildrenLayout()
                onHeightChanged: root._syncChildrenLayout()

                Item {
                    id: stepHost
                    x: 0
                    y: 0
                    width: viewport.width
                    height: viewport.height
                    onChildrenChanged: root._syncChildrenLayout()
                }
            }
        }
    }
}
