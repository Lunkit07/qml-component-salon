import QtQuick
import QtQuick.Controls.Basic

// ============================================================================
// CsRangeBar —— 带左右实时数值气泡的双滑块区间选择器（所属模块：SalonQt）
// 暴露：from、to、firstValue、secondValue、stepSize、unit
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property real from: 0
    property real to: 10000
    property real firstValue: 2000
    property real secondValue: 5500
    property real stepSize: 100
    property string unit: "元"
    property color accentColor: "#2563eb"

    // ---------------- 对外信号 ----------------
    signal rangeModified(real firstVal, real secondVal)

    implicitWidth: 320
    implicitHeight: 68

    readonly property real _span: Math.max(0.0001, to - from)
    readonly property real _clampedFirst: Math.max(from, Math.min(to, Math.min(firstValue, secondValue)))
    readonly property real _clampedSecond: Math.max(from, Math.min(to, Math.max(firstValue, secondValue)))
    readonly property real _ratio1: (_clampedFirst - from) / _span
    readonly property real _ratio2: (_clampedSecond - from) / _span

    function _snapValue(rawVal) {
        let v = Math.max(from, Math.min(to, rawVal))
        if (stepSize > 0) {
            v = from + Math.round((v - from) / stepSize) * stepSize
            v = Math.max(from, Math.min(to, v))
        }
        return Math.abs(v - Math.round(v)) < 1e-6 ? Math.round(v) : Number(v.toFixed(2))
    }

    function _formatVal(v) {
        const clean = Math.abs(v - Math.round(v)) < 1e-6 ? String(Math.round(v)) : v.toFixed(1)
        return clean + unit
    }

    function setRange(v1, v2) {
        const a = _snapValue(Math.min(v1, v2))
        const b = _snapValue(Math.max(v1, v2))
        firstValue = a
        secondValue = b
        rangeModified(firstValue, secondValue)
    }

    Item {
        id: trackZone
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        y: 30
        height: 20

        readonly property real px1: width * root._ratio1
        readonly property real px2: width * root._ratio2

        // 1. 左侧数值气泡
        Rectangle {
            id: bubble1
            width: bTxt1.implicitWidth + 14
            height: 22
            radius: 6
            x: Math.max(-10, Math.min(trackZone.px2 - width - 4, trackZone.px1 - width / 2))
            y: -26
            color: root.accentColor

            Text {
                id: bTxt1
                anchors.centerIn: parent
                text: root._formatVal(root._clampedFirst)
                font.pixelSize: 11
                font.bold: true
                color: "#ffffff"
            }
        }

        // 2. 右侧数值气泡
        Rectangle {
            id: bubble2
            width: bTxt2.implicitWidth + 14
            height: 22
            radius: 6
            x: Math.min(trackZone.width - width + 10, Math.max(bubble1.x + bubble1.width + 4, trackZone.px2 - width / 2))
            y: -26
            color: root.accentColor

            Text {
                id: bTxt2
                anchors.centerIn: parent
                text: root._formatVal(root._clampedSecond)
                font.pixelSize: 11
                font.bold: true
                color: "#ffffff"
            }
        }

        // 3. 底部灰槽轨道
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 8
            radius: 4
            color: "#e2e8f0"
        }

        // 4. 选中区间高亮色槽
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: trackZone.px1
            width: Math.max(0, trackZone.px2 - trackZone.px1)
            height: 8
            radius: 4
            color: root.accentColor
        }

        // 点击轨道快速把最近滑块移过去
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: (mouse) => {
                const ratio = Math.max(0, Math.min(1, mouse.x / Math.max(1, trackZone.width)))
                const clickedVal = root._snapValue(root.from + ratio * root._span)
                if (Math.abs(clickedVal - root._clampedFirst) <= Math.abs(clickedVal - root._clampedSecond)) {
                    root.firstValue = Math.min(clickedVal, root._clampedSecond)
                } else {
                    root.secondValue = Math.max(clickedVal, root._clampedFirst)
                }
                root.rangeModified(root.firstValue, root.secondValue)
            }
        }

        // 5. 左滑块手柄
        Rectangle {
            id: thumb1
            width: 20
            height: 20
            radius: 10
            x: trackZone.px1 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: "#ffffff"
            border.color: root.accentColor
            border.width: dragMa1.pressed || dragMa1.containsMouse ? 4 : 3
            z: root._ratio1 > 0.9 ? 3 : 2

            MouseArea {
                id: dragMa1
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.SizeHorCursor
                onPositionChanged: (mouse) => {
                    if (!pressed) return
                    const pt = mapToItem(trackZone, mouse.x, 0).x
                    const ratio = Math.max(0, Math.min(1, pt / Math.max(1, trackZone.width)))
                    const candidate = root._snapValue(root.from + ratio * root._span)
                    const clamped = Math.min(candidate, root._clampedSecond)
                    if (clamped !== root.firstValue) {
                        root.firstValue = clamped
                        root.rangeModified(root.firstValue, root.secondValue)
                    }
                }
            }
        }

        // 6. 右滑块手柄
        Rectangle {
            id: thumb2
            width: 20
            height: 20
            radius: 10
            x: trackZone.px2 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: "#ffffff"
            border.color: root.accentColor
            border.width: dragMa2.pressed || dragMa2.containsMouse ? 4 : 3
            z: 2

            MouseArea {
                id: dragMa2
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.SizeHorCursor
                onPositionChanged: (mouse) => {
                    if (!pressed) return
                    const pt = mapToItem(trackZone, mouse.x, 0).x
                    const ratio = Math.max(0, Math.min(1, pt / Math.max(1, trackZone.width)))
                    const candidate = root._snapValue(root.from + ratio * root._span)
                    const clamped = Math.max(candidate, root._clampedFirst)
                    if (clamped !== root.secondValue) {
                        root.secondValue = clamped
                        root.rangeModified(root.firstValue, root.secondValue)
                    }
                }
            }
        }
    }

    // 底部最小 / 最大刻度说明
    Text {
        anchors.left: trackZone.left
        anchors.bottom: parent.bottom
        text: root._formatVal(root.from)
        font.pixelSize: 11
        color: "#94a3b8"
    }

    Text {
        anchors.right: trackZone.right
        anchors.bottom: parent.bottom
        text: root._formatVal(root.to)
        font.pixelSize: 11
        color: "#94a3b8"
    }
}
