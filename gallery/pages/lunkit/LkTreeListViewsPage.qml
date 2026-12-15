import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI.Views
import "../.."

// LunkitUI 多级树形视图与列表视图控件演示页：LkTreeView / LkTreeFilterProxyModel / LkListView
ControlShowcase {
    id: page
    controlName: "LkTreeView / LkTreeFilterProxyModel / LkListView"
    moduleUri: "LunkitUI.Views"
    brief: "支持叶子关键字递归过滤与动态增删节点的多级算子库树视图（LkTreeView），以及斑马纹单选列表视图（LkListView）"
    demoHeight: 465
    sourceFiles: [
        "controls/LunkitUI/qml/Views/LkTreeView.qml",
        "controls/LunkitUI/src/LkTreeFilterProxyModel.h",
        "controls/LunkitUI/qml/Views/LkListView.qml"
    ]


    guidePoints: [
        "【叶子节点递归过滤树 LkTreeView】在左上角搜索框输入关键字（如『卡尺』、『深度』或『Modbus』），LkTreeFilterProxyModel 会自动仅保留含有匹配叶子的父级分支并隐藏无关分支。",
        "【动态向树中追加算子与重置】选择目标父分组并输入新算子名点击『+ 添加到分组』，即可向底层 LkSampleTreeModel 实时插入带图标与拼音角色的新节点。",
        "【斑马纹列表视图 LkListView】右侧搭配 LkListItemDelegate 实现奇偶隔行变色、鼠标悬浮变蓝（#E6F1FE）与选中高亮（#CCE4FD），支持一键追加或移除工位队列项。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Components
import LunkitUI.Views

ColumnLayout {
    width: 680; height: 420
    LkSampleTreeModel { id: treeData }
    LkTreeFilterProxyModel {
        id: treeProxy
        sourceModel: treeData
        filterRole: Qt.DisplayRole
    }

    LkSearchTextField {
        Layout.fillWidth: true; height: 32
        placeholderText: "输入关键字递归过滤树叶子节点..."
        onTextChanged: treeProxy.updateInvalidateFilter(text)
    }

    LkTreeView {
        Layout.fillWidth: true; Layout.fillHeight: true
        model: treeProxy
        textRole: "display"
        iconRole: "toolIconPath"
    }
}`

    apiList: [
        { name: "LkTreeView.textRole / iconRole", kind: "属性 (string)", desc: "绑定树模型中节点名称与前置图标的 Role 名称，默认集成 LkTreeViewItemDelegate 折叠箭头" },
        { name: "LkTreeFilterProxyModel", kind: "C++ 代理模型 (LunkitUI)", desc: "调用 updateInvalidateFilter(keyword) 执行仅匹配叶子节点并自动保留祖先目录的树形递归筛选" },
        { name: "LkSampleTreeModel", kind: "C++ 树模型 (LunkitUI)", desc: "内置视觉工具树示例模型，支持 addCategory / addToolItem / resetDefaultVisionTree 动态增删" },
        { name: "LkListView / LkListItemDelegate", kind: "控件 (LunkitUI.Views)", desc: "统一列表容器与行委托，支持隔行斑马纹、悬浮高亮及 itemClicked() 点击选中信号" }
    ]

    LkSampleTreeModel {
        id: toolTreeModel
    }

    LkTreeFilterProxyModel {
        id: treeFilterProxy
        sourceModel: toolTreeModel
        filterRole: Qt.DisplayRole
    }

    ListModel {
        id: stationListModel
        ListElement { name: "工位 01 · 涂布正面 8K 线阵采图队列" }
        ListElement { name: "工位 02 · 涂布反面 8K 线阵采图队列" }
        ListElement { name: "工位 03 · 极耳激光模切尺寸测量队列" }
        ListElement { name: "工位 04 · AI 缺陷二次复判汇总队列" }
        ListElement { name: "工位 05 · MES 批次追溯与落盘队列" }
    }

    Component.onCompleted: {
        Qt.callLater(function() {
            for (var r = 0; r < 6; ++r)
                algoTreeView.expand(r)
        })
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：支持实时递归过滤与动态添加节点的 LkTreeView ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 530
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "🌲 多级算法工具树 (LkTreeView + 递归过滤)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkSecondBtn {
                        height: 28
                        text: "全部展开"
                        onClicked: {
                            for (var i = 0; i < 12; ++i)
                                algoTreeView.expand(i)
                            page.lastEvent = "已展开全部树形分组节点"
                        }
                    }
                    LkSecondBtn {
                        height: 28
                        text: "重置树"
                        onClicked: {
                            toolTreeModel.resetDefaultVisionTree()
                            treeSearchField.text = ""
                            treeFilterProxy.updateInvalidateFilter("")
                            Qt.callLater(function() {
                                for (var i = 0; i < 6; ++i) algoTreeView.expand(i)
                            })
                            page.lastEvent = "已恢复默认 4 大类视觉算法树"
                        }
                    }
                }

                LkSearchTextField {
                    id: treeSearchField
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    placeholderText: "输入叶子关键字实时递归过滤（如：卡尺 / 深度 / 相机 / Modbus）..."
                    onTextChanged: {
                        treeFilterProxy.updateInvalidateFilter(text)
                        Qt.callLater(function() {
                            for (var i = 0; i < 10; ++i) algoTreeView.expand(i)
                        })
                        page.lastEvent = text === "" ? "已清除树形过滤关键字" : ("树形递归过滤关键字：「" + text + "」")
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 6
                    color: "#ffffff"
                    border.color: "#e2e8f0"
                    clip: true

                    LkTreeView {
                        id: algoTreeView
                        anchors.fill: parent
                        anchors.margins: 4
                        model: treeFilterProxy
                        rowSpacing: 0
                        iconRole: "toolIconPath"
                        textRole: "display"
                        delegate: LkTreeViewItemDelegate {
                            implicitWidth: algoTreeView.width
                            implicitHeight: 34
                            iconRole: "toolIconPath"
                            textRole: "display"
                            onClicked: {
                                page.lastEvent = "点击树节点：「" + display + "」（深度 depth=" + depth + "）"
                            }
                        }
                    }
                }

                // 动态添加子节点操作条
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    LkComboBox {
                        id: targetCatCombo
                        Layout.preferredWidth: 165
                        height: 32
                        model: ["图像采集与预处理", "几何测量与定位", "AI 深度学习检测", "通信与结果汇总"]
                    }
                    LkTextEdit {
                        id: newToolInput
                        Layout.fillWidth: true
                        height: 32
                        placeholderText: "输入新算子名称..."
                        text: "3D 激光轮廓高度测量"
                    }
                    LkPrimaryBtn {
                        height: 32
                        text: "+ 添加算子"
                        onClicked: {
                            const name = newToolInput.text.trim()
                            if (name === "")
                                return
                            toolTreeModel.addToolItem(targetCatCombo.currentIndex, name)
                            Qt.callLater(function() {
                                for (var i = 0; i < 8; ++i) algoTreeView.expand(i)
                            })
                            page.lastEvent = "已向分组「" + targetCatCombo.currentText + "」新增算子节点：「" + name + "」"
                        }
                    }
                }
            }
        }

        // ================ 右侧：斑马纹列表视图 LkListView ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 450
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "📋 工位运行队列列表 (LkListView)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkPrimaryBtn {
                        height: 28
                        text: "+ 追加队列"
                        onClicked: {
                            const idx = stationListModel.count + 1
                            const title = "工位 0" + idx + " · 新增扩展视觉检测队列"
                            stationListModel.append({ name: title })
                            stationListView.currentIndex = stationListModel.count - 1
                            page.lastEvent = "LkListView 新增项：「" + title + "」"
                        }
                    }
                    LkDeleteTextBtn {
                        height: 28
                        text: "移除选中"
                        enabled: stationListView.currentIndex >= 0 && stationListModel.count > 0
                        onClicked: {
                            const i = stationListView.currentIndex
                            if (i < 0 || i >= stationListModel.count)
                                return
                            const removed = stationListModel.get(i).name
                            stationListModel.remove(i)
                            stationListView.currentIndex = Math.min(i, stationListModel.count - 1)
                            page.lastEvent = "LkListView 已移除：「" + removed + "」"
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 6
                    color: "#ffffff"
                    border.color: "#e2e8f0"
                    clip: true

                    LkListView {
                        id: stationListView
                        anchors.fill: parent
                        model: stationListModel
                        currentIndex: 0

                        delegate: LkListItemDelegate {
                            width: stationListView.width
                            height: 42
                            currentIndex: stationListView.currentIndex
                            onItemClicked: {
                                stationListView.currentIndex = index
                                page.lastEvent = "LkListView 选中第 " + (index + 1) + " 项：「" + name + "」"
                            }
                        }
                    }
                }

                Text {
                    text: stationListView.currentIndex >= 0 && stationListView.currentIndex < stationListModel.count
                          ? ("当前选中队列：" + stationListModel.get(stationListView.currentIndex).name)
                          : "当前未选中任何队列项"
                    font.pixelSize: 12
                    color: "#0176F6"
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }
    }
}
