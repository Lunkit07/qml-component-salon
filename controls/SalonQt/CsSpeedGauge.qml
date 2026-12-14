import QtQuick
import QtQuick.Shapes

// ============================================================================
// CsSpeedGauge —— 平滑圆弧刻度指针仪表盘（所属模块：SalonQt）
// 基于 QtQuick.Shapes 绘制，支持平滑指针摆动动画与超限自动变红预警
// ============================================================================
Rectangle {
    id: gauge

    property real value: 65
    property real minValue: 0
    property real maxValue: 200
    property real warningValue: 130
    property string unit: "km/h"
    property string title: "汽车时速表"

    implicitWidth: 280
    implicitHeight: 280
    radius: 14
    color: "#0f172a"
    border.color: isWarning ? "#ef4444" : "#334155"
    border.width: isWarning ? 2 : 1

    Behavior on value {
        NumberAnimation {
            duration: 280
            easing.type: Easing.OutCubic
        }
    }

    readonly property real _span: Math.max(0.0001, maxValue - minValue)
    readonly property real _clamped: Math.max(minValue, Math.min(maxValue, value))
    readonly property real _ratio: (_clamped - minValue) / _span
    readonly property real _warnRatio: Math.max(0.0, Math.min(1.0, (warningValue - minValue) / _span))
    readonly property bool isWarning: value >= warningValue

    readonly property real _cx: width * 0.5
    readonly property real _cy: height * 0.54
    readonly property real _radius: Math.max(40, Math.min(width, height) * 0.39)
    readonly property color _activeColor: isWarning ? "#ef4444" : (_ratio > _warnRatio * 0.78 ? "#f59e0b" : "#38bdf8")

    // ---------------- 1. 圆弧轨道、警戒红区与动态进度弧 ----------------
    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4

        // 外圈装饰细环
        ShapePath {
            strokeColor: "#1e293b"
            strokeWidth: 2
            fillColor: "transparent"
            PathAngleArc {
                centerX: gauge._cx
                centerY: gauge._cy
                radiusX: gauge._radius + 14
                radiusY: gauge._radius + 14
                startAngle: 135
                sweepAngle: 270
            }
        }

        // 底部全量灰色圆弧轨道
        ShapePath {
            strokeColor: "#1e293b"
            strokeWidth: 13
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: gauge._cx
                centerY: gauge._cy
                radiusX: gauge._radius
                radiusY: gauge._radius
                startAngle: 135
                sweepAngle: 270
            }
        }

        // 超限红色警戒区段弧底纹
        ShapePath {
            strokeColor: (1.0 - gauge._warnRatio) > 0.01 ? "#55ef4444" : "transparent"
            strokeWidth: 13
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            PathAngleArc {
                centerX: gauge._cx
                centerY: gauge._cy
                radiusX: gauge._radius
                radiusY: gauge._radius
                startAngle: 135 + gauge._warnRatio * 270
                sweepAngle: (1.0 - gauge._warnRatio) * 270
            }
        }

        // 当前值高亮动态圆弧
        ShapePath {
            strokeColor: gauge._ratio > 0.003 ? gauge._activeColor : "transparent"
            strokeWidth: 13
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: gauge._cx
                centerY: gauge._cy
                radiusX: gauge._radius
                radiusY: gauge._radius
                startAngle: 135
                sweepAngle: gauge._ratio * 270
            }
        }
    }

    // ---------------- 2. 刻度线（共 40 格，每 4 格为主刻度） ----------------
    Repeater {
        model: 41
        delegate: Item {
            required property int index
            readonly property bool major: (index % 4) === 0
            readonly property real tickRatio: index / 40.0
            readonly property real angleDeg: 135 + tickRatio * 270
            readonly property real angleRad: angleDeg * Math.PI / 180.0
            readonly property real tickVal: gauge.minValue + tickRatio * gauge._span
            readonly property bool warnZone: tickVal >= gauge.warningValue

            x: gauge._cx + Math.cos(angleRad) * (gauge._radius - (major ? 19 : 15))
            y: gauge._cy + Math.sin(angleRad) * (gauge._radius - (major ? 19 : 15))

            Rectangle {
                anchors.centerIn: parent
                width: parent.major ? 9 : 5
                height: parent.major ? 2.4 : 1.3
                radius: 1
                rotation: parent.angleDeg
                color: parent.warnZone ? "#f87171" : (parent.major ? "#e2e8f0" : "#64748b")
            }
        }
    }

    // ---------------- 3. 主刻度数字（11 个主刻度标签） ----------------
    Repeater {
        model: 11
        delegate: Text {
            required property int index
            readonly property real lblRatio: index / 10.0
            readonly property real angleRad: (135 + lblRatio * 270) * Math.PI / 180.0
            readonly property real lblVal: gauge.minValue + lblRatio * gauge._span

            x: gauge._cx + Math.cos(angleRad) * (gauge._radius - 35) - width * 0.5
            y: gauge._cy + Math.sin(angleRad) * (gauge._radius - 35) - height * 0.5
            text: Math.round(lblVal)
            font.family: "Consolas"
            font.pixelSize: 11
            font.bold: true
            color: lblVal >= gauge.warningValue ? "#fca5a5" : "#cbd5e1"
        }
    }

    // ---------------- 4. 表盘标题与超限告警灯 ----------------
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: gauge._cy - gauge._radius * 0.42
        text: gauge.title
        font.pixelSize: 13
        font.bold: true
        color: "#94a3b8"
    }

    Rectangle {
        visible: gauge.isWarning
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        height: 22
        width: warnTxt.implicitWidth + 14
        radius: 11
        color: "#dc2626"

        Text {
            id: warnTxt
            anchors.centerIn: parent
            text: "⚠ 超限告警"
            font.pixelSize: 11
            font.bold: true
            color: "#ffffff"
        }
    }

    // ---------------- 5. 旋转指针与中心金属轴盖 ----------------
    Item {
        x: gauge._cx
        y: gauge._cy
        width: 0
        height: 0
        rotation: -135 + gauge._ratio * 270

        Shape {
            x: -20
            y: -gauge._radius
            width: 40
            height: gauge._radius + 24
            layer.enabled: true
            layer.samples: 4

            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillColor: gauge.isWarning ? "#ef4444" : "#f97316"

                startX: 20
                startY: gauge._radius * 0.22
                PathLine { x: 24.5; y: gauge._radius + 14 }
                PathLine { x: 15.5; y: gauge._radius + 14 }
                PathLine { x: 20;   y: gauge._radius * 0.22 }
            }
        }
    }

    // 指针中心轴承圆盖
    Rectangle {
        width: 20
        height: 20
        radius: 10
        x: gauge._cx - 10
        y: gauge._cy - 10
        color: "#334155"
        border.color: "#94a3b8"
        border.width: 2

        Rectangle {
            width: 8
            height: 8
            radius: 4
            anchors.centerIn: parent
            color: gauge._activeColor
        }
    }

    // ---------------- 6. 底部液晶数字读数框 ----------------
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: gauge._cy + gauge._radius * 0.42
        spacing: 1

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.abs(gauge._span) < 30 ? gauge.value.toFixed(1) : String(Math.round(gauge.value))
            font.family: "Consolas"
            font.pixelSize: 28
            font.bold: true
            color: gauge.isWarning ? "#f87171" : "#f8fafc"
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: gauge.unit
            font.pixelSize: 12
            font.bold: true
            color: gauge._activeColor
        }
    }
}
