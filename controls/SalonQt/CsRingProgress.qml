import QtQuick

// ============================================================================
// CsRingProgress —— Canvas 绘制的平滑圆环进度仪表控件（所属模块：SalonQt）
// 暴露：value (0~100)、ringWidth、ringColor、centerTitle、subTitle
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property real value: 65
    property real ringWidth: 12
    property color ringColor: "#2563eb"
    property color trackColor: "#e2e8f0"
    property string centerTitle: ""
    property string subTitle: ""

    // ---------------- 内部平滑动画值 ----------------
    property real animatedValue: Math.max(0, Math.min(100, value))

    onValueChanged: animatedValue = Math.max(0, Math.min(100, value))
    Behavior on animatedValue {
        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
    }

    onAnimatedValueChanged: ringCanvas.requestPaint()
    onRingWidthChanged: ringCanvas.requestPaint()
    onRingColorChanged: ringCanvas.requestPaint()
    onTrackColorChanged: ringCanvas.requestPaint()
    onWidthChanged: ringCanvas.requestPaint()
    onHeightChanged: ringCanvas.requestPaint()

    implicitWidth: 150
    implicitHeight: 150

    Canvas {
        id: ringCanvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            const size = Math.min(width, height)
            const lw = Math.max(2, Math.min(size / 3, root.ringWidth))
            const cx = width / 2
            const cy = height / 2
            const radius = Math.max(8, (size - lw) / 2 - 4)
            const startAngle = -Math.PI / 2
            const ratio = Math.max(0, Math.min(1, root.animatedValue / 100.0))
            const endAngle = startAngle + Math.PI * 2 * ratio

            // 1. 底层灰色圆环轨道
            ctx.beginPath()
            ctx.arc(cx, cy, radius, 0, Math.PI * 2, false)
            ctx.lineWidth = lw
            ctx.strokeStyle = String(root.trackColor)
            ctx.stroke()

            // 2. 进度圆弧（带圆角端头）
            if (ratio > 0.001) {
                ctx.beginPath()
                ctx.arc(cx, cy, radius, startAngle, endAngle, false)
                ctx.lineWidth = lw
                ctx.lineCap = "round"
                ctx.strokeStyle = String(root.ringColor)
                ctx.stroke()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        width: Math.max(40, Math.min(root.width, root.height) - root.ringWidth * 2 - 18)
        spacing: 3

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.centerTitle.length > 0 ? root.centerTitle : (Math.round(root.animatedValue) + "%")
            font.pixelSize: root.centerTitle.length > 5 ? 16 : 22
            font.bold: true
            color: "#0f172a"
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            visible: root.subTitle.length > 0
            horizontalAlignment: Text.AlignHCenter
            text: root.subTitle
            font.pixelSize: 11
            color: "#64748b"
            elide: Text.ElideRight
        }
    }
}
