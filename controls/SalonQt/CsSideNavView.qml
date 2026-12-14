import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsSideNavView —— 桌面软件可折叠左侧图标+文字导航栏容器（所属模块：SalonQt）
// 暴露：menuItems、currentIndex、collapsed、addMenuItem(iconText, title, contentSummary)、menuSelected 信号
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var menuItems: []
    property int currentIndex: 0
    property bool collapsed: false
    property int expandedWidth: 184
    property int collapsedWidth: 56
    property color accentColor: "#2563eb"
    property color sidebarColor: "#0f172a"
    property color borderColor: "#e2e8f0"

    default property alias customContent: customSlot.data

    readonly property var currentItem: {
        const arr = menuItems || []
        if (currentIndex >= 0 && currentIndex < arr.length)
            return arr[currentIndex]
        return null
    }

    // ---------------- 对外信号 ----------------
    signal menuSelected(int index, var item)

    implicitWidth: 520
    implicitHeight: 360

    function _cloneMenu(m) {
        return {
            iconText: String(m && m.iconText ? m.iconText : "📌"),
            title: String(m && m.title !== undefined ? m.title : "新菜单"),
            contentSummary: String(m && m.contentSummary !== undefined ? m.contentSummary : "该模块的详细功能配置区域")
        }
    }

    // ---------------- 对外公开方法 ----------------
    function addMenuItem(iconText, title, contentSummary) {
        const cleanTitle = String(title || "").trim()
        if (cleanTitle.length === 0)
            return false
        const newItem = {
            iconText: String(iconText || "⭐"),
            title: cleanTitle,
            contentSummary: String(contentSummary || ("已切换到「" + cleanTitle + "」配置面板"))
        }
        const next = (menuItems || []).map(_cloneMenu)
        next.push(newItem)
        menuItems = next
        currentIndex = next.length - 1
        menuSelected(currentIndex, newItem)
        return true
    }

    function selectMenu(idx) {
        const arr = menuItems || []
        if (idx < 0 || idx >= arr.length)
            return
        currentIndex = idx
        menuSelected(idx, arr[idx])
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ---------------- 1. 左侧可折叠深色导航栏 ----------------
            Rectangle {
                id: sideBar
                Layout.preferredWidth: root.collapsed ? root.collapsedWidth : root.expandedWidth
                Layout.fillHeight: true
                color: root.sidebarColor
                clip: true

                Behavior on Layout.preferredWidth {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 6

                    // 顶部折叠切换按钮栏
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        radius: 6
                        color: toggleMa.containsMouse ? "#1e293b" : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: root.collapsed ? "☰" : "◧"
                                font.pixelSize: 15
                                color: "#e2e8f0"
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: !root.collapsed
                                text: "功能导航栏"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#94a3b8"
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: toggleMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.collapsed = !root.collapsed
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#1e293b"
                    }

                    // 菜单项列表
                    ListView {
                        id: navList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 4
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: root.menuItems

                        delegate: Rectangle {
                            id: navRow
                            required property int index
                            required property var modelData

                            readonly property bool active: root.currentIndex === index

                            width: navList.width
                            height: 38
                            radius: 7
                            color: active ? root.accentColor : (navMa.containsMouse ? "#1e293b" : "transparent")

                            Behavior on color { ColorAnimation { duration: 120 } }

                            // 左侧小亮条
                            Rectangle {
                                visible: navRow.active
                                x: 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: 18
                                radius: 1.5
                                color: "#ffffff"
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: root.collapsed ? 0 : 10
                                anchors.rightMargin: root.collapsed ? 0 : 10
                                spacing: 10

                                Text {
                                    Layout.alignment: root.collapsed ? Qt.AlignCenter : Qt.AlignVCenter
                                    Layout.fillWidth: root.collapsed
                                    horizontalAlignment: root.collapsed ? Text.AlignHCenter : Text.AlignLeft
                                    text: navRow.modelData && navRow.modelData.iconText ? navRow.modelData.iconText : "📌"
                                    font.pixelSize: 15
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: !root.collapsed
                                    text: navRow.modelData && navRow.modelData.title ? navRow.modelData.title : ""
                                    font.pixelSize: 13
                                    font.bold: navRow.active
                                    color: navRow.active ? "#ffffff" : "#cbd5e1"
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: navMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectMenu(navRow.index)
                            }
                        }
                    }
                }
            }

            // ---------------- 2. 右侧页面内容区 ----------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#f8fafc"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    // 当前选中菜单标题卡片
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 68
                        radius: 8
                        color: "#ffffff"
                        border.color: "#e2e8f0"

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                radius: 10
                                color: "#eff6ff"

                                Text {
                                    anchors.centerIn: parent
                                    text: root.currentItem ? root.currentItem.iconText : "📌"
                                    font.pixelSize: 20
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: root.currentItem ? root.currentItem.title : "未选择菜单"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#0f172a"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: root.currentItem ? root.currentItem.contentSummary : ""
                                    font.pixelSize: 12
                                    color: "#64748b"
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }

                    // 调用方自定义子内容插槽
                    Item {
                        id: customSlot
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }
        }
    }
}
