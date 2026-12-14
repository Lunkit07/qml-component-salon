import QtQuick

// ============================================================================
// CsSketchPad —— 基于 Canvas 的电子手写签名画板（所属模块：SalonQt）
// 内部用数组完整记录每一笔轨迹点，支持二次贝塞尔平滑笔迹、撤销上一笔与清空画板
// ============================================================================
Rectangle {
    id: root

    property color penColor: "#0f172a"
    property real penWidth: 3.5
    property int strokeCount: 0
    property color paperColor: "#ffffff"
    property string placeholderText: "请在此白色签字区按住鼠标左键直接写名字或画图案"

    property var _strokes: []
    property var _activeStroke: null

    signal strokeAdded(int count)

    implicitWidth: 320
    implicitHeight: 240
    radius: 12
    color: root.paperColor
    border.color: "#cbd5e1"
    border.width: 1.5
    clip: true

    function undoStroke() {
        if (root._strokes.length === 0)
            return false
        const next = root._strokes.slice(0, root._strokes.length - 1)
        root._strokes = next
        root.strokeCount = next.length
        padCanvas.requestPaint()
        return true
    }

    function clearPad() {
        root._strokes = []
        root._activeStroke = null
        root.strokeCount = 0
        padCanvas.requestPaint()
    }

    function _drawOneStroke(ctx, s) {
        if (!s || !s.points || s.points.length === 0)
            return
        const pts = s.points
        ctx.strokeStyle = s.color
        ctx.fillStyle = s.color
        ctx.lineWidth = s.width
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        if (pts.length === 1) {
            ctx.beginPath()
            ctx.arc(pts[0].x, pts[0].y, Math.max(1.0, s.width * 0.5), 0, Math.PI * 2)
            ctx.fill()
            return
        }

        ctx.beginPath()
        ctx.moveTo(pts[0].x, pts[0].y)
        for (let i = 1; i < pts.length - 1; ++i) {
            const midX = (pts[i].x + pts[i + 1].x) * 0.5
            const midY = (pts[i].y + pts[i + 1].y) * 0.5
            ctx.quadraticCurveTo(pts[i].x, pts[i].y, midX, midY)
        }
        const last = pts[pts.length - 1]
        ctx.lineTo(last.x, last.y)
        ctx.stroke()
    }

    // 签字引导底纹线与空白占位提示
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 44
        height: 1
        color: "#e2e8f0"
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 26
        anchors.bottomMargin: 22
        text: "✍ 电子签名基准线"
        font.pixelSize: 11
        color: "#94a3b8"
    }

    Text {
        visible: root.strokeCount === 0 && root._activeStroke === null
        anchors.centerIn: parent
        text: root.placeholderText
        font.pixelSize: 13
        color: "#94a3b8"
    }

    Canvas {
        id: padCanvas
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const list = root._strokes || []
            for (let i = 0; i < list.length; ++i) {
                root._drawOneStroke(ctx, list[i])
            }
            if (root._activeStroke) {
                root._drawOneStroke(ctx, root._activeStroke)
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.CrossCursor

        onPressed: (mouse) => {
            root._activeStroke = {
                color: String(root.penColor),
                width: root.penWidth,
                points: [{ x: mouse.x, y: mouse.y }]
            }
            padCanvas.requestPaint()
        }

        onPositionChanged: (mouse) => {
            if (!pressed || !root._activeStroke)
                return
            const pts = root._activeStroke.points
            const prev = pts[pts.length - 1]
            const dx = mouse.x - prev.x
            const dy = mouse.y - prev.y
            if (dx * dx + dy * dy >= 2.0) {
                pts.push({ x: mouse.x, y: mouse.y })
                padCanvas.requestPaint()
            }
        }

        onReleased: {
            if (!root._activeStroke)
                return
            const next = root._strokes.slice()
            next.push(root._activeStroke)
            root._strokes = next
            root._activeStroke = null
            root.strokeCount = next.length
            padCanvas.requestPaint()
            root.strokeAdded(root.strokeCount)
        }

        onCanceled: {
            root._activeStroke = null
            padCanvas.requestPaint()
        }
    }
}
