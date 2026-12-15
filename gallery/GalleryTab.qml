import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// 画廊页签：左侧分组控件清单 + 右侧加载对应的控件试用与说明页
Item {
    id: tab

    property var pages: []
    property color accent: "#15803d"
    property color accentEnd: "#16a34a"
    property string tabTitle: "Qt 自带控件库"
    property string tabBadge: "Qt 官方"
    property color pageBackground: "#f4f6fa"
    property string moduleBanner: ""
    property int currentIndex: 0
    property string filterText: ""
    property bool activated: false

    onVisibleChanged: if (visible) activated = true
    Component.onCompleted: Qt.callLater(function () { if (tab.visible) tab.activated = true })

    readonly property var currentPage: pages.length > 0 ? pages[Math.max(0, Math.min(currentIndex, pages.length - 1))] : null
    readonly property int loaderStatus: pageLoader.status

    function selectByFile(file) {
        for (let i = 0; i < pages.length; ++i) {
            if (pages[i].file === file) {
                currentIndex = i
                return true
            }
        }
        return false
    }

    function matches(p) {
        if (filterText === "")
            return true
        const k = filterText.toLowerCase()
        return p.title.toLowerCase().indexOf(k) >= 0
            || p.desc.toLowerCase().indexOf(k) >= 0
            || (p.control && p.control.toLowerCase().indexOf(k) >= 0)
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ---------------- 左侧导航 ----------------
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 268
            color: "#ffffff"

            Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: "#e2e8f0" }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // 左侧顶部当前所属库醒目身份卡（绿=Qt自带，紫=开源FluentUI，一眼区分）
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: 8
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: tab.accent }
                        GradientStop { position: 1.0; color: tab.accentEnd }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 3

                        Row {
                            spacing: 6
                            Text {
                                text: tab.tabTitle
                                font.pixelSize: 14
                                font.bold: true
                                color: "#ffffff"
                            }
                            Rectangle {
                                height: 17
                                width: bTxt.implicitWidth + 10
                                radius: 8
                                color: "#33ffffff"
                                anchors.verticalCenter: parent.verticalCenter
                                Text {
                                    id: bTxt
                                    anchors.centerIn: parent
                                    text: tab.tabBadge
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: "#ffffff"
                                }
                            }
                        }

                        Text {
                            text: "引入语句：" + tab.moduleBanner
                            font.family: "Consolas"
                            font.pixelSize: 11
                            color: "#e2e8f0"
                        }
                    }
                }

                TextField {
                    Layout.fillWidth: true
                    placeholderText: "搜索控件名称 / 功能…"
                    onTextChanged: tab.filterText = text
                }

                ListView {
                    id: navList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: tab.pages.length
                    ScrollBar.vertical: ScrollBar {}

                    delegate: Item {
                        id: navItem
                        required property int index
                        readonly property var page: tab.pages[index]
                        readonly property bool shown: tab.matches(page)
                        readonly property bool firstOfGroup: index === 0 || tab.pages[index - 1].group !== page.group
                        width: ListView.view.width
                        height: shown ? (firstOfGroup ? 76 : 44) : 0
                        visible: shown

                        Label {
                            visible: navItem.firstOfGroup
                            y: 8
                            x: 8
                            text: navItem.page.group
                            color: "#94a3b8"
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 42
                            radius: 6
                            color: tab.currentIndex === navItem.index
                                   ? Qt.rgba(tab.accent.r, tab.accent.g, tab.accent.b, 0.11)
                                   : (itemMouse.containsMouse ? "#f1f5f9" : "transparent")

                            Rectangle {
                                visible: tab.currentIndex === navItem.index
                                width: 3; height: 22; radius: 2
                                anchors.verticalCenter: parent.verticalCenter
                                x: 3
                                color: tab.accent
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 14
                                width: parent.width - 22
                                spacing: 1
                                Label {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: navItem.page.title
                                    font.pixelSize: 13
                                    color: tab.currentIndex === navItem.index ? tab.accent : "#1e293b"
                                    font.bold: tab.currentIndex === navItem.index
                                }
                                Label {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: navItem.page.control || ""
                                    font.family: "Consolas"
                                    font.pixelSize: 11
                                    color: "#94a3b8"
                                }
                            }

                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: tab.currentIndex = navItem.index
                            }
                        }
                    }
                }
            }
        }

        // ---------------- 右侧内容 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: tab.pageBackground
            clip: true

            Loader {
                id: pageLoader
                anchors.fill: parent
                asynchronous: true
                active: tab.activated
                source: tab.currentPage ? Qt.resolvedUrl(tab.currentPage.file) : ""
                onStatusChanged: {
                    if (status === Loader.Error)
                        console.warn("页面加载失败:", source)
                }
            }

            BusyIndicator {
                anchors.centerIn: parent
                running: pageLoader.status === Loader.Loading
            }

            Label {
                anchors.centerIn: parent
                visible: pageLoader.status === Loader.Error
                horizontalAlignment: Text.AlignHCenter
                text: (typeof activeLogPath !== "undefined" && activeLogPath !== "")
                      ? ("页面加载失败，请查看日志：\n" + activeLogPath)
                      : "页面加载失败，请查看 logs/qml-component-salon.log"
                color: "#dc2626"
                font.pixelSize: 15
            }
        }
    }
}
