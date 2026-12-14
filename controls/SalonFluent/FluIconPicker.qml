import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluIconPicker —— 基于 FluentUI FluentIcons 封装的 1400+ 矢量图标搜索选择器（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 680
    implicitHeight: 330
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    property string selectedIconName: "Home"
    property int selectedIconCode: FluentIcons.Home
    property string filterKeyword: ""

    readonly property int totalIconCount: _allIcons.length
    readonly property int matchedIconCount: _filteredIcons.length

    signal iconPicked(string name, int code)

    property var _allIcons: []
    property var _filteredIcons: []
    property bool _copiedNotice: false

    readonly property var quickCategories: [
        { label: "全部", kw: "" },
        { label: "🔍 搜索 Search", kw: "Search" },
        { label: "🏠 首页 Home", kw: "Home" },
        { label: "✉️ 邮件 Mail", kw: "Mail" },
        { label: "📅 日历 Calendar", kw: "Calendar" },
        { label: "⚙️ 设置 Settings", kw: "Settings" },
        { label: "❤️ 收藏 Heart", kw: "Heart" },
        { label: "📁 文件 Folder", kw: "Folder" }
    ]

    // 共享单份字体加载器，让 GridView 虚拟化滚动 1400+ 图标保持丝滑帧率
    FontLoader {
        id: sharedFluentFont
        source: "qrc:/qt/qml/FluentUI/Font/FluentIcons.ttf"
    }

    TextEdit {
        id: clipHelper
        visible: false
    }

    Timer {
        id: copyResetTimer
        interval: 1800
        onTriggered: root._copiedNotice = false
    }

    onFilterKeywordChanged: {
        if (searchInput.text !== filterKeyword)
            searchInput.text = filterKeyword
        _applyFilter()
    }

    Component.onCompleted: {
        _extractAllIcons()
        _applyFilter()
    }

    function _extractAllIcons() {
        const list = []
        // 优先通过 Object.keys(FluentIcons) 提取枚举键值
        const keys = Object.keys(FluentIcons)
        for (let i = 0; i < keys.length; ++i) {
            const k = keys[i]
            const v = FluentIcons[k]
            if (typeof v === "number" && v >= 0xe000) {
                list.push({ name: k, code: v })
            }
        }
        // 若 Q_NAMESPACE 在当前 Qt 版本未通过 Object.keys 枚举，回退使用 FluApp.iconData C++ 元枚举接口
        if (list.length === 0) {
            const raw = FluApp.iconData("", false)
            for (let j = 0; j < raw.length; ++j) {
                list.push({ name: String(raw[j].name), code: Number(raw[j].icon) })
            }
        }
        _allIcons = list
    }

    function _applyFilter() {
        const kw = String(filterKeyword || "").trim().toLowerCase()
        if (kw.length === 0) {
            _filteredIcons = _allIcons
            return
        }
        const out = []
        for (let i = 0; i < _allIcons.length; ++i) {
            if (_allIcons[i].name.toLowerCase().indexOf(kw) >= 0)
                out.push(_allIcons[i])
        }
        _filteredIcons = out
    }

    function copyCurrentEnum() {
        const codeStr = "FluentIcons." + root.selectedIconName
        clipHelper.text = codeStr
        clipHelper.selectAll()
        clipHelper.copy()
        root._copiedNotice = true
        copyResetTimer.restart()
    }

    function pickIcon(name, code) {
        root.selectedIconName = name
        root.selectedIconCode = code
        copyCurrentEnum()
        root.iconPicked(name, code)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // ---------------- 1. 顶部搜索框 + 中文快捷分类筛选按钮 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            FluTextBox {
                id: searchInput
                Layout.preferredWidth: 225
                placeholderText: "搜索英文图标名（如 Wifi / Mail）…"
                cleanEnabled: true
                onTextChanged: root.filterKeyword = text
            }

            Repeater {
                model: root.quickCategories
                delegate: FluButton {
                    required property var modelData
                    text: modelData.label
                    implicitHeight: 28
                    onClicked: {
                        root.filterKeyword = modelData.kw
                    }
                }
            }

            Item { Layout.fillWidth: true }

            FluText {
                text: "匹配 " + root.matchedIconCount + " / " + root.totalIconCount + " 个"
                font.pixelSize: 12
                color: FluTheme.dark ? "#a1a1aa" : "#64748b"
            }
        }

        // ---------------- 2. 主体：左侧虚拟化 GridView + 右侧大图详情与复制卡片 ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: FluTheme.dark ? "#18181b" : "#f8fafc"
                border.color: FluTheme.dark ? "#2e2e34" : "#e2e8f0"

                GridView {
                    id: iconGrid
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    cellWidth: 96
                    cellHeight: 72
                    boundsBehavior: Flickable.StopAtBounds
                    model: root._filteredIcons
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    delegate: Item {
                        required property var modelData
                        width: iconGrid.cellWidth
                        height: iconGrid.cellHeight

                        readonly property bool isSelected: root.selectedIconName === modelData.name

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: 7
                            color: {
                                if (isSelected)
                                    return Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.16)
                                if (cellMouse.containsMouse)
                                    return FluTheme.dark ? "#27272a" : "#ffffff"
                                return "transparent"
                            }
                            border.width: (isSelected || cellMouse.containsMouse) ? 1 : 0
                            border.color: isSelected ? FluTheme.primaryColor : (FluTheme.dark ? "#3f3f46" : "#cbd5e1")

                            Column {
                                anchors.centerIn: parent
                                width: parent.width - 8
                                spacing: 5

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.family: sharedFluentFont.name
                                    font.pixelSize: 22
                                    text: String.fromCharCode(modelData.code)
                                    color: isSelected ? FluTheme.primaryColor : (FluTheme.dark ? "#f4f4f5" : "#1e293b")
                                }

                                Text {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData.name
                                    font.pixelSize: 10
                                    color: isSelected ? FluTheme.primaryColor : (FluTheme.dark ? "#a1a1aa" : "#64748b")
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: cellMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.pickIcon(modelData.name, modelData.code)
                            }
                        }
                    }
                }

                FluText {
                    anchors.centerIn: parent
                    visible: root.matchedIconCount === 0
                    text: "未找到包含 \"" + root.filterKeyword + "\" 的图标，请换个英文词试试"
                    color: FluTheme.dark ? "#71717a" : "#94a3b8"
                }
            }

            // 右侧：当前选中图标大图预览 + 枚举代码一键复制面板
            Rectangle {
                Layout.preferredWidth: 215
                Layout.fillHeight: true
                radius: 8
                color: FluTheme.dark ? "#28282d" : "#f8fafc"
                border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8

                    FluText {
                        text: "当前选中图标预览"
                        font.pixelSize: 12
                        font.bold: true
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 8
                        color: FluTheme.dark ? "#1e1e22" : "#ffffff"
                        border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                        FluIcon {
                            anchors.centerIn: parent
                            iconSource: root.selectedIconCode
                            iconSize: 44
                            iconColor: FluTheme.primaryColor
                        }
                    }

                    FluText {
                        Layout.fillWidth: true
                        text: root.selectedIconName
                        font.pixelSize: 14
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    FluText {
                        text: "Unicode: 0x" + root.selectedIconCode.toString(16).toUpperCase()
                        font.family: "Consolas"
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        radius: 6
                        color: FluTheme.dark ? "#18181b" : "#e2e8f0"

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 12
                            horizontalAlignment: Text.AlignHCenter
                            text: "FluentIcons." + root.selectedIconName
                            font.family: "Consolas"
                            font.pixelSize: 11
                            font.bold: true
                            color: FluTheme.primaryColor
                            elide: Text.ElideMiddle
                        }
                    }

                    Item { Layout.fillHeight: true }

                    FluFilledButton {
                        Layout.fillWidth: true
                        text: root._copiedNotice ? "✓ 已复制到剪贴板" : "📋 复制枚举代码"
                        onClicked: root.copyCurrentEnum()
                    }
                }
            }
        }
    }
}
