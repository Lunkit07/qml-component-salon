pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

Item {
    id: root

    // 选中状态由调用方提供，控件只负责展示并发出选择请求。
    property var branches: []
    property string activeBranchGroupId: ""
    property real maximumWidth: 320

    // 用户选择分支时发出请求；branchGroupId 为稳定分支标识，不提前修改选中态。
    signal branchRequested(string branchGroupId)

    readonly property int branchCount: root.branches.length
    // 已选定的单分支只展示名称；尚未选定时保留入口，避免阻断手动步骤分支。
    readonly property bool singleBranchSelected: root.branchCount === 1
        && String(root.branches[0].branchGroupId) === root.activeBranchGroupId
    readonly property real desiredWidth: {
        let result = 6 + Math.max(0, root.branchCount - 1) * 2
        for (let index = 0; index < root.branchCount; ++index) {
            const title = String(root.branches[index].title || "")
            result += Math.max(72, Math.min(120, title.length * 12 + 24))
        }
        return result
    }

    implicitWidth: root.branchCount > 0 ? Math.min(root.maximumWidth, root.desiredWidth) : 0
    implicitHeight: root.branchCount > 0
        ? (root.singleBranchSelected ? 34 : branchFlow.implicitHeight + 6) : 0
    visible: root.branchCount > 0

    Rectangle {
        anchors.fill: parent
        visible: !root.singleBranchSelected
        radius: 5
        color: "#F1F5F9"
        border.color: "#D4DEEB"
    }

    Text {
        visible: root.singleBranchSelected
        anchors.fill: parent
        text: visible ? String(root.branches[0].title || "") : ""
        textFormat: Text.PlainText
        color: "#20324C"
        font.pixelSize: 11
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight

        ToolTip.visible: singleBranchHover.hovered
        ToolTip.text: text
        ToolTip.delay: 350
        HoverHandler { id: singleBranchHover }
    }

    Flow {
        id: branchFlow

        visible: !root.singleBranchSelected
        x: 3
        y: 3
        width: Math.max(0, root.width - 6)
        spacing: 2

        Repeater {
            model: root.singleBranchSelected ? [] : root.branches

            delegate: Button {
                id: branchButton

                required property var modelData

                width: Math.min(branchFlow.width, Math.max(72, Math.min(120,
                    String(modelData.title || "").length * 12 + 24)))
                height: 28
                padding: 0
                hoverEnabled: true
                readonly property bool selected:
                    String(modelData.branchGroupId || "") === root.activeBranchGroupId
                text: String(modelData.title || "")
                onClicked: root.branchRequested(String(modelData.branchGroupId || ""))

                background: Rectangle {
                    radius: 4
                    color: branchButton.down ? "#E7EEF8"
                        : branchButton.selected ? "#FFFFFF"
                        : branchButton.hovered ? "#EAF0F8" : "transparent"
                }

                contentItem: Text {
                    text: branchButton.text
                    textFormat: Text.PlainText
                    color: !branchButton.enabled ? "#A9B4C2"
                        : branchButton.selected ? "#1F55B7" : "#617188"
                    font.pixelSize: 10
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                ToolTip.visible: hovered
                ToolTip.text: text
                ToolTip.delay: 350
            }
        }
    }
}
