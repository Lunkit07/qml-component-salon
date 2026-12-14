import QtQuick
import QtQuick.Particles

// ============================================================================
// CsConfettiBox —— 零外部图片依赖的纯 QML 缤纷庆祝礼花粒子容器（所属模块：SalonQt）
// 暴露 running 属性、burstAt(x, y, count) 与 celebrate() 方法，支持点击任意处喷射礼花
// ============================================================================
Rectangle {
    id: root

    property bool running: true
    property bool clickToBurst: true
    property int defaultBurstCount: 46
    property int totalBursts: 0

    default property alias stageContent: contentHolder.data

    signal burstTriggered(real x, real y, int count)

    implicitWidth: 340
    implicitHeight: 260
    radius: 12
    color: "#0f172a"
    border.color: "#334155"
    border.width: 1
    clip: true

    function burstAt(px, py, count) {
        const cnt = (count !== undefined && count > 0) ? Math.round(count) : root.defaultBurstCount
        const tx = Math.max(8, Math.min(Math.max(16, root.width - 8), px))
        const ty = Math.max(8, Math.min(Math.max(16, root.height - 8), py))
        confettiEmitter.x = tx
        confettiEmitter.y = ty
        confettiEmitter.burst(cnt)
        root.totalBursts += 1
        root.burstTriggered(tx, ty, cnt)
    }

    function celebrate() {
        const w = root.width > 40 ? root.width : 340
        const h = root.height > 40 ? root.height : 240
        root.burstAt(w * 0.50, h * 0.52, 52)
        leftWaveTimer.restart()
        rightWaveTimer.restart()
    }

    Timer {
        id: leftWaveTimer
        interval: 120
        repeat: false
        onTriggered: root.burstAt(root.width * 0.25, root.height * 0.58, 36)
    }

    Timer {
        id: rightWaveTimer
        interval: 240
        repeat: false
        onTriggered: root.burstAt(root.width * 0.75, root.height * 0.58, 36)
    }

    // 自定义业务背景插槽
    Item {
        id: contentHolder
        anchors.fill: parent
    }

    // 点击舞台任意位置即刻炸开礼花
    MouseArea {
        anchors.fill: parent
        enabled: root.clickToBurst
        cursorShape: Qt.PointingHandCursor
        onPressed: (mouse) => {
            root.burstAt(mouse.x, mouse.y, root.defaultBurstCount)
        }
    }

    // 粒子物理引擎（纯 QML ItemParticle 彩色纸屑 + 重力下落）
    ParticleSystem {
        id: particleSys
        anchors.fill: parent
        running: root.running

        ItemParticle {
            system: particleSys
            fade: true
            delegate: Rectangle {
                readonly property var colors: [
                    "#ef4444", "#f59e0b", "#10b981", "#3b82f6",
                    "#8b5cf6", "#ec4899", "#06b6d4", "#fde047"
                ]
                width: 7 + Math.floor(Math.random() * 8)
                height: 5 + Math.floor(Math.random() * 6)
                radius: Math.random() > 0.55 ? width * 0.5 : 1.5
                color: colors[Math.floor(Math.random() * colors.length)]
                rotation: Math.random() * 360

                NumberAnimation on rotation {
                    from: 0
                    to: Math.random() > 0.5 ? 360 : -360
                    duration: 650 + Math.floor(Math.random() * 550)
                    loops: Animation.Infinite
                    running: root.running
                }
            }
        }

        Emitter {
            id: confettiEmitter
            system: particleSys
            enabled: true
            emitRate: 0
            width: 8
            height: 8
            lifeSpan: 1750
            lifeSpanVariation: 550
            velocity: AngleDirection {
                angle: 270
                angleVariation: 165
                magnitude: 235
                magnitudeVariation: 120
            }
        }

        Gravity {
            system: particleSys
            anchors.fill: parent
            angle: 90
            magnitude: 290
        }
    }
}
