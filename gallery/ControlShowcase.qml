import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// ============================================================================
// ControlShowcase —— 每个控件演示页统一使用的“交互试用 + 使用说明 + 调用代码 + API 表”外壳
// ============================================================================
Item {
    id: showcase

    property string controlName: ""
    property string moduleUri: "SalonQt"
    property string brief: ""
    property var guidePoints: []
    property string codeExample: ""
    property var apiList: []
    property string lastEvent: "等待操作：请在下方控件中直接点击、输入或修改内容体验效果"
    property real demoHeight: 450
    property bool darkMode: false

    default property alias demoContent: demoBody.data

    readonly property color cardBg: darkMode ? "#27272a" : "#ffffff"
    readonly property color pageBg: darkMode ? "#18181b" : "#f4f6fa"
    readonly property color borderCol: darkMode ? "#3f3f46" : "#e2e8f0"
    readonly property color titleCol: darkMode ? "#f4f4f5" : "#0f172a"
    readonly property color textCol: darkMode ? "#d4d4d8" : "#334155"
    readonly property color subTextCol: darkMode ? "#a1a1aa" : "#64748b"
    readonly property bool isFluentModule: moduleUri === "SalonFluent"
    readonly property color accentCol: isFluentModule ? "#6d28d9" : "#15803d"
    readonly property string sourceCategoryText: isFluentModule ? "开源控件 · FluentUI" : "Qt 自带控件"

    property bool copiedFlag: false

    function copyText(str) {
        clipHelper.text = str
        clipHelper.selectAll()
        clipHelper.copy()
        copiedFlag = true
        copiedTimer.restart()
    }

    TextEdit { id: clipHelper; visible: false }
    Timer { id: copiedTimer; interval: 2000; onTriggered: showcase.copiedFlag = false }

    Rectangle {
        anchors.fill: parent
        color: showcase.pageBg
    }

    Flickable {
        id: pageFlick
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainCol.implicitHeight + 36
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        Behavior on contentY { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        Column {
            id: mainCol
            x: 18
            y: 14
            width: pageFlick.width - 36
            spacing: 14

            // ---------------- 1. 顶部：模块引入信息 & 快捷按钮栏 ----------------
            Rectangle {
                width: parent.width
                height: topRow.implicitHeight + 22
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                RowLayout {
                    id: topRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: catTxt.implicitWidth + 18
                        radius: 6
                        color: showcase.accentCol
                        Text {
                            id: catTxt
                            anchors.centerIn: parent
                            text: showcase.sourceCategoryText
                            font.pixelSize: 12
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: importTxt.implicitWidth + 20
                        radius: 6
                        color: Qt.rgba(showcase.accentCol.r, showcase.accentCol.g, showcase.accentCol.b, 0.12)
                        border.color: Qt.rgba(showcase.accentCol.r, showcase.accentCol.g, showcase.accentCol.b, 0.35)
                        Text {
                            id: importTxt
                            anchors.centerIn: parent
                            text: "import " + showcase.moduleUri
                            font.family: "Consolas"
                            font.pixelSize: 13
                            font.bold: true
                            color: showcase.accentCol
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: compTxt.implicitWidth + 18
                        radius: 6
                        color: showcase.darkMode ? "#3f3f46" : "#f1f5f9"
                        Text {
                            id: compTxt
                            anchors.centerIn: parent
                            text: "<" + showcase.controlName + " />"
                            font.family: "Consolas"
                            font.pixelSize: 13
                            font.bold: true
                            color: showcase.titleCol
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: showcase.brief
                        font.pixelSize: 13
                        color: showcase.textCol
                        elide: Text.ElideRight
                    }

                    Button {
                        text: showcase.copiedFlag ? "✓ 已复制示例代码" : "📋 复制 QML 调用示例"
                        onClicked: showcase.copyText(showcase.codeExample)
                    }

                    Button {
                        text: pageFlick.contentY > docSection.y - 60 ? "⬆ 回到交互试用" : "📖 说明与 API ⬇"
                        onClicked: {
                            if (pageFlick.contentY > docSection.y - 60)
                                pageFlick.contentY = 0
                            else
                                pageFlick.contentY = Math.min(Math.max(0, pageFlick.contentHeight - pageFlick.height), docSection.y - 12)
                        }
                    }
                }
            }

            // ---------------- 2. 中部：实时交互试用区（真正实例化的可复用控件） ----------------
            Rectangle {
                width: parent.width
                height: demoHeader.height + showcase.demoHeight + eventBar.height + 26
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                RowLayout {
                    id: demoHeader
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 10
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    height: 26
                    spacing: 8

                    Rectangle { width: 4; height: 16; radius: 2; color: showcase.accentCol }
                    Text {
                        text: "实时交互示例（可直接修改内容、添加数据或调整控件属性）"
                        font.pixelSize: 14
                        font.bold: true
                        color: showcase.titleCol
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "控件来自模块：" + showcase.moduleUri + "." + showcase.controlName
                        font.pixelSize: 12
                        color: showcase.subTextCol
                    }
                }

                Item {
                    id: demoBody
                    anchors.top: demoHeader.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 8
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    height: showcase.demoHeight
                    clip: true
                }

                Rectangle {
                    id: eventBar
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    height: 30
                    radius: 6
                    color: showcase.darkMode ? "#1f2937" : "#eff6ff"
                    border.color: showcase.darkMode ? "#374151" : "#bfdbfe"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8
                        Text {
                            text: "⚡ 控件实时状态 / 信号反馈："
                            font.pixelSize: 12
                            font.bold: true
                            color: showcase.accentCol
                        }
                        Text {
                            Layout.fillWidth: true
                            text: showcase.lastEvent
                            font.pixelSize: 12
                            color: showcase.titleCol
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ---------------- 3. 下部：控件使用说明 + 其他项目 QML 调用代码 + API 参数表 ----------------
            Rectangle {
                id: docSection
                width: parent.width
                height: docCol.implicitHeight + 32
                radius: 10
                color: showcase.cardBg
                border.color: showcase.borderCol

                Column {
                    id: docCol
                    x: 16
                    y: 16
                    width: parent.width - 32
                    spacing: 16

                    // 3.1 使用说明要点
                    Column {
                        width: parent.width
                        spacing: 8

                        Row {
                            spacing: 8
                            Rectangle { width: 4; height: 16; radius: 2; color: "#10b981"; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: "一、控件说明与操作指南"
                                font.pixelSize: 15
                                font.bold: true
                                color: showcase.titleCol
                            }
                        }

                        Repeater {
                            model: showcase.guidePoints
                            delegate: Row {
                                required property int index
                                required property string modelData
                                width: docCol.width
                                spacing: 8
                                Text {
                                    text: (index + 1) + "."
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: showcase.accentCol
                                }
                                Text {
                                    width: parent.width - 24
                                    text: modelData
                                    font.pixelSize: 13
                                    color: showcase.textCol
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }

                    // 3.2 其他项目引入代码示例
                    Column {
                        width: parent.width
                        spacing: 8

                        RowLayout {
                            width: parent.width
                            Row {
                                spacing: 8
                                Rectangle { width: 4; height: 16; radius: 2; color: showcase.accentCol; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: "二、在其他 QML 项目中直接 import 使用示例"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: showcase.titleCol
                                }
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                text: showcase.copiedFlag ? "✓ 已复制到剪贴板" : "📋 一键复制代码"
                                onClicked: showcase.copyText(showcase.codeExample)
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: codeText.implicitHeight + 24
                            radius: 8
                            color: "#1e293b"
                            border.color: "#334155"

                            TextEdit {
                                id: codeText
                                anchors.fill: parent
                                anchors.margins: 12
                                text: showcase.codeExample
                                readOnly: true
                                selectByMouse: true
                                font.family: "Consolas"
                                font.pixelSize: 13
                                color: "#e2e8f0"
                                wrapMode: TextEdit.Wrap
                            }
                        }
                    }

                    // 3.3 核心 API 属性 / 方法 / 信号速查表
                    Column {
                        width: parent.width
                        spacing: 8
                        visible: showcase.apiList.length > 0

                        Row {
                            spacing: 8
                            Rectangle { width: 4; height: 16; radius: 2; color: "#f59e0b"; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: "三、对外公开属性 / 方法 / 信号（API 说明）"
                                font.pixelSize: 15
                                font.bold: true
                                color: showcase.titleCol
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: apiTableCol.implicitHeight + 2
                            radius: 8
                            color: "transparent"
                            border.color: showcase.borderCol
                            clip: true

                            Column {
                                id: apiTableCol
                                x: 1; y: 1
                                width: parent.width - 2

                                // 表头
                                Rectangle {
                                    width: parent.width
                                    height: 34
                                    color: showcase.darkMode ? "#3f3f46" : "#f1f5f9"
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12; anchors.rightMargin: 12
                                        spacing: 12
                                        Text { Layout.preferredWidth: 230; text: "名称"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                        Text { Layout.preferredWidth: 140; text: "类别 / 类型"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                        Text { Layout.fillWidth: true; text: "用途说明"; font.bold: true; font.pixelSize: 12; color: showcase.titleCol }
                                    }
                                }

                                Repeater {
                                    model: showcase.apiList
                                    delegate: Rectangle {
                                        required property int index
                                        required property var modelData
                                        width: apiTableCol.width
                                        height: Math.max(34, descLabel.implicitHeight + 14)
                                        color: index % 2 === 1 ? (showcase.darkMode ? "#2e2e33" : "#f8fafc") : "transparent"

                                        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: showcase.borderCol }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12; anchors.rightMargin: 12
                                            spacing: 12
                                            Text {
                                                Layout.preferredWidth: 230
                                                text: modelData.name || ""
                                                font.family: "Consolas"
                                                font.pixelSize: 13
                                                font.bold: true
                                                color: showcase.accentCol
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                Layout.preferredWidth: 140
                                                text: modelData.kind || ""
                                                font.pixelSize: 12
                                                color: showcase.subTextCol
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                id: descLabel
                                                Layout.fillWidth: true
                                                text: modelData.desc || ""
                                                font.pixelSize: 13
                                                color: showcase.textCol
                                                wrapMode: Text.Wrap
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
