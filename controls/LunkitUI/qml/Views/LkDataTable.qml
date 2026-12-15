import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// 数据表格组件 — 列定义驱动表头，行内容由 rowDelegate 渲染
Rectangle {
    id: root

    // 列定义: [{text: "参数", width: 100}]
    property var columns: []
    // 行数据
    property var model: []
    // 行代理 Component（由父级定义）
    property Component rowDelegate
    // 表头样式
    property color headerBg: "#F0F4FA"
    property color headerTextColor: "#64748B"
    // 空状态
    property string emptyText: "暂无数据"
    // 是否显示表头
    property bool showHeader: true
    // 行高 / 行间距
    property int rowHeight: 34
    property int rowSpacing: 1

    implicitWidth: 200
    color: "#ffffff"
    radius: 4
    border.width: 1
    border.color: "#d8e1ee"

    // 内部默认行（纯文本）
    property Component __defaultDelegate: Component {
        Rectangle {
            property var modelData: ({})
            radius: 4; color: "#ffffff"
            border.width: 1; border.color: "#e8ecf2"
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 2
                Repeater {
                    model: root.columns.length
                    delegate: Text {
                        required property int index
                        readonly property var col: root.columns[index]
                        Layout.preferredWidth: col ? (col.width || 60) : 60
                        Layout.fillWidth: col ? (col.fillWidth === true) : false
                        text: (col && modelData) ? (modelData[col.key || ""] || "") : ""
                        font.pixelSize: 12; color: "#142033"; elide: Text.ElideRight
                    }
                }
            }
        }
    }

    // 代理选择
    function __delegate() {
        return root.rowDelegate ? root.rowDelegate : root.__defaultDelegate
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 表头
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            visible: root.showHeader
            radius: 4
            color: root.headerBg
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4; spacing: 4
                Repeater {
                    model: root.columns.length
                    delegate: Text {
                        required property int index
                        readonly property var col: root.columns[index]
                        Layout.preferredWidth: col ? (col.width || 60) : 60
                        Layout.fillWidth: col ? (col.fillWidth === true) : false
                        text: col ? (col.text || "") : ""
                        font.bold: true; font.pixelSize: 11; color: root.headerTextColor
                    }
                }
            }
        }

        // 空状态
        Text {
            visible: !root.model || root.model.length === 0
            text: root.emptyText; color: "#94a3b8"; font.pixelSize: 12
            Layout.fillWidth: true; Layout.margins: 8
            wrapMode: Text.WordWrap
        }

        // 行
        Repeater {
            model: root.model
            delegate: Loader {
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowHeight
                sourceComponent: root.__delegate()
                onLoaded: {
                    if (item && item.hasOwnProperty("modelData")) {
                        item.modelData = modelData
                    }
                }
            }
        }
    }
}
