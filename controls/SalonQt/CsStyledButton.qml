import QtQuick
import QtQuick.Controls.Basic

// ============================================================================
// CsStyledButton —— 多主题按钮控件（所属模块：SalonQt）
// 支持：5 种语义配色、loading 转圈动画、holdToConfirm 长按进度条防误触确认、pill 胶囊圆角
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property string text: "确定"
    property string variant: "primary"   // "primary" | "success" | "warning" | "danger" | "ghost"
    property bool loading: false
    property bool holdToConfirm: false
    property int holdDuration: 1200
    property bool pill: false
    property int cornerRadius: 8
    property int fontSize: 13

    // ---------------- 对外信号 ----------------
    signal clicked()
    signal confirmed()

    // ---------------- 内部状态 ----------------
    property real _holdProgress: 0.0
    property bool _holding: false

    implicitWidth: Math.max(96, contentRow.implicitWidth + 32)
    implicitHeight: 38

    readonly property var _palette: {
        switch (variant) {
        case "success":
            return { bg: "#16a34a", hover: "#15803d", press: "#166534", fg: "#ffffff", border: "#16a34a", holdFill: "#14532d" }
        case "warning":
            return { bg: "#f59e0b", hover: "#d97706", press: "#b45309", fg: "#ffffff", border: "#f59e0b", holdFill: "#92400e" }
        case "danger":
            return { bg: "#dc2626", hover: "#b91c1c", press: "#991b1b", fg: "#ffffff", border: "#dc2626", holdFill: "#7f1d1d" }
        case "ghost":
            return { bg: "#ffffff", hover: "#f1f5f9", press: "#e2e8f0", fg: "#1e293b", border: "#cbd5e1", holdFill: "#dbeafe" }
        default: // "primary"
            return { bg: "#2563eb", hover: "#1d4ed8", press: "#1e40af", fg: "#ffffff", border: "#2563eb", holdFill: "#1e3a8a" }
        }
    }

    NumberAnimation {
        id: holdAnim
        target: root
        property: "_holdProgress"
        from: 0.0
        to: 1.0
        duration: Math.max(300, root.holdDuration)
        onFinished: {
            if (root._holding && root._holdProgress >= 0.99) {
                root._holding = false
                root._holdProgress = 0.0
                root.confirmed()
            }
        }
    }

    Rectangle {
        id: bgRect
        anchors.fill: parent
        radius: root.pill ? height / 2 : root.cornerRadius
        opacity: root.enabled ? 1.0 : 0.5
        color: !root.enabled ? root._palette.bg
             : (btnMouse.pressed && !root.holdToConfirm ? root._palette.press
             : (btnMouse.containsMouse ? root._palette.hover : root._palette.bg))
        border.color: root._palette.border
        border.width: root.variant === "ghost" ? 1.5 : 0
        clip: true

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on radius { NumberAnimation { duration: 150 } }

        // 长按进度填充遮罩层
        Rectangle {
            visible: root.holdToConfirm && root._holdProgress > 0.001
            x: 0
            y: 0
            width: parent.width * root._holdProgress
            height: parent.height
            radius: bgRect.radius
            color: root._palette.holdFill
            opacity: root.variant === "ghost" ? 0.85 : 0.45
        }

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: 7

            // 加载转圈小环（Canvas 绘制）
            Item {
                visible: root.loading
                width: 16
                height: 16
                anchors.verticalCenter: parent.verticalCenter

                Canvas {
                    id: spinnerCanvas
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        const cx = width / 2
                        const cy = height / 2
                        const r = 6
                        ctx.lineWidth = 2.2
                        ctx.lineCap = "round"
                        ctx.strokeStyle = root._palette.fg
                        ctx.beginPath()
                        ctx.arc(cx, cy, r, 0, Math.PI * 1.45)
                        ctx.stroke()
                    }
                    Connections {
                        target: root
                        function onVariantChanged() { spinnerCanvas.requestPaint() }
                    }
                }

                NumberAnimation on rotation {
                    running: root.loading && root.visible
                    from: 0
                    to: 360
                    duration: 850
                    loops: Animation.Infinite
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (root.holdToConfirm && root._holding)
                        return root.text + " (" + Math.round(root._holdProgress * 100) + "%)"
                    return root.text
                }
                font.pixelSize: root.fontSize
                font.bold: true
                color: root._palette.fg
            }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.enabled && !root.loading
            cursorShape: (root.enabled && !root.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor

            onPressed: {
                if (root.holdToConfirm) {
                    root._holding = true
                    root._holdProgress = 0.0
                    holdAnim.restart()
                }
            }

            onReleased: {
                if (root.holdToConfirm) {
                    if (root._holding) {
                        holdAnim.stop()
                        root._holding = false
                        root._holdProgress = 0.0
                    }
                }
            }

            onCanceled: {
                if (root.holdToConfirm) {
                    holdAnim.stop()
                    root._holding = false
                    root._holdProgress = 0.0
                }
            }

            onClicked: {
                root.clicked()
                if (!root.holdToConfirm)
                    root.confirmed()
            }
        }
    }
}
