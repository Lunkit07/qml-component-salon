import QtQuick
import QtQuick.Layouts

// ============================================================================
// CsToast —— 悬浮在父容器顶部的圆角轻提示消息条（所属模块：SalonQt）
// 支持 level: "info" | "success" | "warning" | "error"，下滑淡入与定时自动消失
// ============================================================================
Item {
    id: toast

    property string message: ""
    property string level: "info"       // "info" | "success" | "warning" | "error"
    property int duration: 2600         // 自动消失毫秒数
    property real topMargin: 14

    property real _slideOffset: -22
    property real _progress: 1.0

    z: 9999
    implicitWidth: 320
    implicitHeight: 44
    width: Math.min(parent ? Math.max(240, parent.width - 32) : 480,
                    Math.max(240, contentRow.implicitWidth + 36))
    height: 44
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: Math.round(topMargin + _slideOffset)
    opacity: 0.0
    visible: opacity > 0.01

    signal shown(string message, string level)
    signal closed()

    readonly property var _palette: {
        if (level === "success") {
            return { bg: "#ecfdf5", border: "#34d399", badge: "#10b981", fg: "#065f46", icon: "✓" }
        } else if (level === "warning") {
            return { bg: "#fffbeb", border: "#fbbf24", badge: "#f59e0b", fg: "#92400e", icon: "!" }
        } else if (level === "error") {
            return { bg: "#fef2f2", border: "#f87171", badge: "#ef4444", fg: "#991b1b", icon: "✕" }
        }
        return { bg: "#eff6ff", border: "#60a5fa", badge: "#2563eb", fg: "#1e3a8a", icon: "i" }
    }

    function show(msg, lvl, customDuration) {
        enterAnim.stop()
        exitAnim.stop()
        autoCloseTimer.stop()
        progressAnim.stop()

        toast.message = (msg !== undefined && msg !== null && String(msg) !== "") ? String(msg) : "操作已完成"
        toast.level = lvl || "info"
        const waitMs = (customDuration !== undefined && customDuration > 200) ? customDuration : toast.duration

        toast._slideOffset = -22
        toast.opacity = 0.0
        toast._progress = 1.0

        enterAnim.start()
        progressAnim.duration = waitMs
        progressAnim.start()
        autoCloseTimer.interval = waitMs
        autoCloseTimer.restart()
        toast.shown(toast.message, toast.level)
    }

    function hide() {
        autoCloseTimer.stop()
        progressAnim.stop()
        enterAnim.stop()
        if (toast.opacity > 0.01 && !exitAnim.running) {
            exitAnim.start()
        }
    }

    ParallelAnimation {
        id: enterAnim
        NumberAnimation { target: toast; property: "opacity"; to: 1.0; duration: 210; easing.type: Easing.OutCubic }
        NumberAnimation { target: toast; property: "_slideOffset"; to: 0; duration: 240; easing.type: Easing.OutBack }
    }

    ParallelAnimation {
        id: exitAnim
        NumberAnimation { target: toast; property: "opacity"; to: 0.0; duration: 180; easing.type: Easing.InCubic }
        NumberAnimation { target: toast; property: "_slideOffset"; to: -18; duration: 180; easing.type: Easing.InCubic }
        onFinished: toast.closed()
    }

    NumberAnimation {
        id: progressAnim
        target: toast
        property: "_progress"
        from: 1.0
        to: 0.0
        duration: 2600
    }

    Timer {
        id: autoCloseTimer
        interval: toast.duration
        repeat: false
        onTriggered: toast.hide()
    }

    // 柔和底层投影
    Rectangle {
        anchors.fill: pillBody
        anchors.topMargin: 3
        anchors.bottomMargin: -3
        radius: 10
        color: "#1a0f172a"
    }

    Rectangle {
        id: pillBody
        anchors.fill: parent
        radius: 10
        color: toast._palette.bg
        border.color: toast._palette.border
        border.width: 1.2
        clip: true

        RowLayout {
            id: contentRow
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 10
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                radius: 11
                color: toast._palette.badge

                Text {
                    anchors.centerIn: parent
                    text: toast._palette.icon
                    font.pixelSize: 12
                    font.bold: true
                    color: "#ffffff"
                }
            }

            Text {
                Layout.fillWidth: true
                text: toast.message
                font.pixelSize: 13
                font.bold: true
                color: toast._palette.fg
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                radius: 6
                color: closeArea.containsMouse ? Qt.rgba(0, 0, 0, 0.08) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 15
                    font.bold: true
                    color: toast._palette.fg
                    opacity: 0.7
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: toast.hide()
                }
            }
        }

        // 底部自动消失倒计时细条
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            height: 2.5
            width: Math.max(0, parent.width * toast._progress)
            color: toast._palette.badge
            opacity: 0.55
        }
    }
}
