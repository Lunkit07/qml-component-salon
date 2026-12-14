import QtQuick
import QtQuick.Controls.Basic

// ============================================================================
// CsStepBar —— 横向流程步骤条控件（所属模块：SalonQt）
// 暴露：steps 字符串数组、currentStep、clickable；方法 nextStep / prevStep / setStepTitle
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var steps: ["第一步", "第二步", "第三步"]
    property int currentStep: 0
    property bool clickable: true
    property color accentColor: "#2563eb"
    property color doneColor: "#16a34a"
    property int circleSize: 32

    // ---------------- 对外信号 ----------------
    signal stepClicked(int index)

    implicitWidth: 560
    implicitHeight: 74

    readonly property int _count: steps ? steps.length : 0

    // ---------------- 对外公开方法 ----------------
    function nextStep() {
        if (_count <= 0) return
        if (currentStep < _count - 1)
            currentStep += 1
    }

    function prevStep() {
        if (currentStep > 0)
            currentStep -= 1
    }

    function setStepTitle(idx, text) {
        const clean = String(text || "").trim()
        if (!steps || idx < 0 || idx >= steps.length || clean.length === 0)
            return false
        const next = steps.slice()
        next[idx] = clean
        steps = next
        return true
    }

    function addStep(text) {
        const clean = String(text || "").trim()
        if (clean.length === 0)
            return false
        const next = (steps || []).slice()
        next.push(clean)
        steps = next
        return true
    }

    Item {
        id: barArea
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12

        readonly property real slotWidth: root._count > 0 ? (width / root._count) : width

        // 1. 步骤之间的横向连接线
        Repeater {
            model: Math.max(0, root._count - 1)
            delegate: Item {
                required property int index
                x: (index + 0.5) * barArea.slotWidth + root.circleSize / 2 + 4
                y: 8 + root.circleSize / 2 - 2
                width: Math.max(0, barArea.slotWidth - root.circleSize - 8)
                height: 4

                Rectangle {
                    anchors.fill: parent
                    radius: 2
                    color: "#e2e8f0"
                }

                Rectangle {
                    width: index < root.currentStep ? parent.width : 0
                    height: parent.height
                    radius: 2
                    color: root.doneColor
                    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                }
            }
        }

        // 2. 每个步骤节点圆圈 + 标题文字
        Repeater {
            model: root.steps
            delegate: Item {
                id: stepNode
                required property int index
                required property string modelData

                readonly property bool isDone: index < root.currentStep
                readonly property bool isActive: index === root.currentStep

                x: index * barArea.slotWidth
                y: 0
                width: barArea.slotWidth
                height: barArea.height

                // 当前激活步骤外圈淡光晕
                Rectangle {
                    visible: stepNode.isActive
                    width: root.circleSize + 10
                    height: root.circleSize + 10
                    radius: (root.circleSize + 10) / 2
                    anchors.centerIn: circleRect
                    color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.16)
                }

                Rectangle {
                    id: circleRect
                    width: root.circleSize
                    height: root.circleSize
                    radius: root.circleSize / 2
                    y: 8
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: stepNode.isDone ? root.doneColor
                         : (stepNode.isActive ? root.accentColor : "#ffffff")
                    border.color: stepNode.isDone ? root.doneColor
                                : (stepNode.isActive ? root.accentColor
                                : (stepMa.containsMouse && root.clickable ? "#94a3b8" : "#cbd5e1"))
                    border.width: 2

                    Behavior on color { ColorAnimation { duration: 160 } }

                    Text {
                        anchors.centerIn: parent
                        text: stepNode.isDone ? "✓" : String(stepNode.index + 1)
                        font.pixelSize: 13
                        font.bold: true
                        color: (stepNode.isDone || stepNode.isActive) ? "#ffffff" : "#64748b"
                    }
                }

                Text {
                    anchors.top: circleRect.bottom
                    anchors.topMargin: 8
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(40, parent.width - 8)
                    horizontalAlignment: Text.AlignHCenter
                    text: stepNode.modelData
                    font.pixelSize: 12
                    font.bold: stepNode.isActive || stepNode.isDone
                    color: stepNode.isActive ? root.accentColor
                         : (stepNode.isDone ? "#1e293b" : "#64748b")
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: stepMa
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: root.clickable
                    cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.currentStep = stepNode.index
                        root.stepClicked(stepNode.index)
                    }
                }
            }
        }
    }
}
