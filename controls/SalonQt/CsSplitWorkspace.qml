import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsSplitWorkspace —— 基于 SplitView 封装的可拖拽三栏/双栏工作区容器（所属模块：SalonQt）
// 暴露左/中/右宽度比例、三栏/双栏模式、各栏折叠开关及内容插槽
// ============================================================================
Rectangle {
    id: root

    implicitWidth: 780
    implicitHeight: 360

    property bool threeColumns: true
    property real leftRatio: 0.21
    property real centerRatio: 0.29
    property real rightRatio: 0.50

    property bool leftCollapsed: false
    property bool centerCollapsed: false
    property bool rightCollapsed: false

    property real minPaneWidth: 120
    property bool showPaneHeaders: true
    property string leftTitle: "左侧栏"
    property string centerTitle: "中间栏"
    property string rightTitle: "右侧栏"

    property alias leftContent: leftBody.data
    property alias centerContent: centerBody.data
    property alias rightContent: rightBody.data

    signal paneCollapsedChanged(string pane, bool collapsed)

    radius: 10
    color: "#ffffff"
    border.color: "#cbd5e1"
    border.width: 1
    clip: true

    function resetRatios() {
        root.leftCollapsed = false
        root.centerCollapsed = false
        root.rightCollapsed = false
        const totalW = split.width > 0 ? split.width : 760
        leftPane.SplitView.preferredWidth = Math.max(root.minPaneWidth, Math.round(totalW * root.leftRatio))
        centerPane.SplitView.preferredWidth = Math.max(root.minPaneWidth, Math.round(totalW * root.centerRatio))
    }

    SplitView {
        id: split
        anchors.fill: parent
        anchors.margins: 1
        orientation: Qt.Horizontal

        handle: Rectangle {
            implicitWidth: 7
            implicitHeight: 24
            color: SplitHandle.pressed ? "#2563eb"
                 : (SplitHandle.hovered ? "#93c5fd" : "#f1f5f9")

            Rectangle {
                anchors.left: parent.left
                width: 1
                height: parent.height
                color: "#e2e8f0"
            }
            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: "#e2e8f0"
            }

            // 中间三点拖拽手柄提示
            Column {
                anchors.centerIn: parent
                spacing: 3
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        width: 3
                        height: 3
                        radius: 1.5
                        color: SplitHandle.pressed || SplitHandle.hovered ? "#ffffff" : "#94a3b8"
                    }
                }
            }
        }

        // ---------------- 1. 左栏 ----------------
        Item {
            id: leftPane
            visible: !root.leftCollapsed
            SplitView.minimumWidth: root.minPaneWidth
            SplitView.preferredWidth: Math.max(root.minPaneWidth, Math.round((split.width > 0 ? split.width : 760) * root.leftRatio))
            SplitView.fillWidth: !centerPane.visible && !rightPane.visible

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    visible: root.showPaneHeaders
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    color: "#f8fafc"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 6
                        spacing: 6

                        Text {
                            Layout.fillWidth: true
                            text: root.leftTitle
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                            elide: Text.ElideRight
                        }

                        ToolButton {
                            text: "◀"
                            implicitWidth: 22
                            implicitHeight: 22
                            visible: centerPane.visible || rightPane.visible
                            onClicked: {
                                root.leftCollapsed = true
                                root.paneCollapsedChanged("left", true)
                            }
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: "#e2e8f0"
                    }
                }

                Item {
                    id: leftBody
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                }
            }
        }

        // ---------------- 2. 中栏 ----------------
        Item {
            id: centerPane
            visible: !root.centerCollapsed
            SplitView.minimumWidth: root.minPaneWidth
            SplitView.preferredWidth: Math.max(root.minPaneWidth, Math.round((split.width > 0 ? split.width : 760) * root.centerRatio))
            SplitView.fillWidth: !rightPane.visible

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    visible: root.showPaneHeaders
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    color: "#f8fafc"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 8
                        spacing: 6

                        ToolButton {
                            visible: root.leftCollapsed
                            text: "▶ 展开左栏"
                            font.pixelSize: 11
                            implicitHeight: 22
                            onClicked: {
                                root.leftCollapsed = false
                                root.paneCollapsedChanged("left", false)
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.centerTitle
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                            elide: Text.ElideRight
                        }

                        ToolButton {
                            visible: root.threeColumns && root.rightCollapsed
                            text: "展开右栏 ◀"
                            font.pixelSize: 11
                            implicitHeight: 22
                            onClicked: {
                                root.rightCollapsed = false
                                root.paneCollapsedChanged("right", false)
                            }
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: "#e2e8f0"
                    }
                }

                Item {
                    id: centerBody
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                }
            }
        }

        // ---------------- 3. 右栏 ----------------
        Item {
            id: rightPane
            visible: root.threeColumns && !root.rightCollapsed
            SplitView.minimumWidth: root.minPaneWidth + 40
            SplitView.fillWidth: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    visible: root.showPaneHeaders
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    color: "#f8fafc"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 6
                        spacing: 6

                        Text {
                            Layout.fillWidth: true
                            text: root.rightTitle
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                            elide: Text.ElideRight
                        }

                        ToolButton {
                            text: "▶"
                            implicitWidth: 22
                            implicitHeight: 22
                            visible: leftPane.visible || centerPane.visible
                            onClicked: {
                                root.rightCollapsed = true
                                root.paneCollapsedChanged("right", true)
                            }
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: "#e2e8f0"
                    }
                }

                Item {
                    id: rightBody
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                }
            }
        }
    }
}
