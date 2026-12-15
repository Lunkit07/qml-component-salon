import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 多标签栏、多级菜单（含汉字转拼音）与翻页控件演示页
ControlShowcase {
    id: page
    controlName: "LkTabBar / LkMenu / LkMenuCheckedItem / LkTurnPageItem"
    moduleUri: "LunkitUI.Controls"
    brief: "支持动态新增/关闭/左右滚动的多标签栏、带子菜单与勾选项的上下文菜单、汉字转拼音引擎与分页导航条"
    demoHeight: 450
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkTabBar.qml",
        "controls/LunkitUI/qml/Controls/LkMenu.qml",
        "controls/LunkitUI/qml/Controls/LkMenuCheckedItem.ui.qml",
        "controls/LunkitUI/qml/Components/LkTurnPageItem.qml"
    ]


    guidePoints: [
        "【动态可关闭多标签栏 LkTabBar】点击『+ 新建流程页签』可向 ListModel 动态追加带图标标签；当标签超出宽度时右侧自动出现左右滚动箭头，点击标签上的 × 可关闭对应页签。",
        "【多级菜单与勾选项联动 LkMenu】点击右侧『弹出工程菜单』可体验带图标菜单项（LkMenuItem）、级联子菜单、分隔线（LkMenuSeparator）以及可勾选开关项（LkMenuCheckedItem）。",
        "【汉字转全拼/简拼工具 & 翻页组件】内置全局上下文单例 LkBaseChineseToPinyin（zhToPY / zhToJP / zhToZM），下方同时提供完整的 LkTurnPageItem 分页页码跳转交互。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components

Column {
    spacing: 16

    // 1. 带图标与关闭按钮的多流程标签栏
    ListModel {
        id: flowTabs
        ListElement { text: "主检测流程"; icon: "qrc:/LunkitUI/assets/icons/logicEditorIcon.svg" }
        ListElement { text: "尺寸测量流程"; icon: "qrc:/LunkitUI/assets/icons/question.svg" }
    }
    LkTabBar {
        width: 420; height: 38
        model: flowTabs
        textRole: "text"; iconRole: "icon"
        deleteBtnShow: true
        onDeleteItem: (index) => flowTabs.remove(index)
    }

    // 2. 分页导航组件
    LkTurnPageItem {
        width: 480; height: 34
        tatalPage: 16; curentPage: 1
        onSig_jumpPage: (p) => console.log("跳转至第", p, "页")
    }
}`

    apiList: [
        { name: "LkTabBar.deleteBtnShow / moveable", kind: "属性 (bool) & 信号", desc: "显示标签关闭按钮（触发 deleteItem(index)），支持拖拽排序与超宽左右箭头滚动" },
        { name: "LkTabBar.textRole / iconRole", kind: "属性 (string)", desc: "当 model 为 ListModel 时指定标题与前置图标角色名；也支持直接传入字符串数组" },
        { name: "LkMenu / LkMenuItem", kind: "控件 (Controls)", desc: "支持嵌套子菜单、快捷键文本（shortcutText）、前置图标（iconUrl）与超长省略悬浮提示" },
        { name: "LkMenuCheckedItem", kind: "控件 (Controls)", desc: "带勾选图标状态的菜单项，适合视图显隐开关或运行选项切换" },
        { name: "LkBaseChineseToPinyin", kind: "引擎全局单例", desc: "提供 zhToPY('深度学习') 全拼、zhToJP('深度学习') 简拼、zhToZM('深度学习') 首字母转换" },
        { name: "LkTurnPageItem.tatalPage / curentPage", kind: "属性 (int) & 信号", desc: "分页器总页数与当前页，支持上下页、输入页码跳转（sig_jumpPage）与每页条数切换" }
    ]

    property int nextFlowId: 4
    property bool showGridOverlay: true
    property bool autoScrollLog: true

    ListModel {
        id: flowTabModel
        ListElement { text: "流程 1 · 图像采集"; icon: "qrc:/LunkitUI/assets/icons/imageSourceConfig.svg" }
        ListElement { text: "流程 2 · AI 缺陷检测"; icon: "qrc:/LunkitUI/assets/icons/logicEditorIcon.svg" }
        ListElement { text: "流程 3 · 结果判定归档"; icon: "qrc:/LunkitUI/assets/icons/successTip.svg" }
    }

    LkMenu {
        id: demoMenu
        menuWidth: 230

        LkMenuItem {
            text: "新建视觉工程 (Ctrl+N)"
            iconUrl: "qrc:/LunkitUI/assets/icons/add.svg"
            onTriggered: page.lastEvent = "点击菜单项：新建视觉工程"
        }
        LkMenuItem {
            text: "导入流程配置..."
            iconUrl: "qrc:/LunkitUI/assets/icons/import.svg"
            onTriggered: page.lastEvent = "点击菜单项：导入流程配置"
        }
        LkMenuItem {
            text: "导出运行报表..."
            iconUrl: "qrc:/LunkitUI/assets/icons/export.svg"
            onTriggered: page.lastEvent = "点击菜单项：导出运行报表"
        }

        LkMenuSeparator {}

        LkMenu {
            title: "最近打开的产线工程"
            menuWidth: 250
            LkMenuItem {
                text: "宁德二期_正极涂布双面检测_2026_V4.tsapp"
                tooltipText: text
                onTriggered: page.lastEvent = "打开最近工程：" + text
            }
            LkMenuItem {
                text: "动力电池_极耳激光模切尺寸测量工程.tsapp"
                tooltipText: text
                onTriggered: page.lastEvent = "打开最近工程：" + text
            }
        }

        LkMenu {
            title: "画布显示勾选项"
            LkMenuCheckedItem {
                text: "显示十字辅助参考线"
                checked: page.showGridOverlay
                onTriggered: {
                    page.showGridOverlay = checked
                    page.lastEvent = "切换菜单勾选项 [显示十字辅助参考线] = " + checked
                }
            }
            LkMenuCheckedItem {
                text: "日志自动滚动到底部"
                checked: page.autoScrollLog
                onTriggered: {
                    page.autoScrollLog = checked
                    page.lastEvent = "切换菜单勾选项 [日志自动滚动到底部] = " + checked
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // ================ 上半部分：动态多标签栏 LkTabBar ================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 168
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text {
                        text: "🗂 动态多流程标签栏 (LkTabBar)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkCheckBox {
                        id: closableChk
                        text: "显示关闭按钮"
                        checked: true
                    }
                    LkPrimaryBtn {
                        height: 30
                        text: "+ 新建流程页签"
                        onClicked: {
                            const title = "流程 " + page.nextFlowId + " · 新增工位"
                            page.nextFlowId++
                            flowTabModel.append({
                                text: title,
                                icon: "qrc:/LunkitUI/assets/icons/folder.svg"
                            })
                            flowTabBar.currentIndex = flowTabModel.count - 1
                            page.lastEvent = "已新增页签：「" + title + "」（超宽时右侧可点击左右箭头滚动）"
                        }
                    }
                }

                LkTabBar {
                    id: flowTabBar
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    tabItemWidth: 175
                    model: flowTabModel
                    textRole: "text"
                    iconRole: "icon"
                    deleteBtnShow: closableChk.checked
                    onItemClicked: function(idx) {
                        page.lastEvent = "LkTabBar 切换到页签 [" + idx + "]：「" + flowTabModel.get(idx).text + "」"
                    }
                    onDeleteItem: function(idx) {
                        if (flowTabModel.count <= 1) {
                            page.lastEvent = "至少保留 1 个活动流程页签"
                            return
                        }
                        const removed = flowTabModel.get(idx).text
                        flowTabModel.remove(idx)
                        page.lastEvent = "已关闭流程页签：「" + removed + "」"
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 6
                    color: "#f8fafc"
                    border.color: "#e2e8f0"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        text: flowTabModel.count > 0 && flowTabBar.currentIndex >= 0 && flowTabBar.currentIndex < flowTabModel.count
                              ? ("当前活动工作区：" + flowTabModel.get(flowTabBar.currentIndex).text + "（共 " + flowTabModel.count + " 个流程页签）")
                              : "暂无页签"
                        font.pixelSize: 13
                        color: "#334155"
                    }
                }
            }
        }

        // ================ 下半部分：左菜单+汉字转拼音 / 右翻页控件 ================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // 左侧：多级上下文菜单 + 汉字转拼音工具
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 480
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
                            text: "📜 多级勾选菜单 (LkMenu) 与拼音转换"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#0f172a"
                        }
                        Item { Layout.fillWidth: true }
                        LkPrimaryBtn {
                            id: menuTriggerBtn
                            height: 32
                            text: "弹出工程菜单 ▾"
                            onClicked: {
                                demoMenu.x = menuTriggerBtn.x - 90
                                demoMenu.y = menuTriggerBtn.y + menuTriggerBtn.height + 6
                                demoMenu.open()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "测试中文转拼音："; font.pixelSize: 12; color: "#475569" }
                        LkTextEdit {
                            id: pyInput
                            Layout.fillWidth: true
                            height: 32
                            text: "极片表面深度学习检测"
                            placeholderText: "输入任意中文..."
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 6
                        color: "#f8fafc"
                        border.color: "#e2e8f0"

                        Column {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 6
                            Text {
                                text: "• 全拼 zhToPY：" + (typeof LkBaseChineseToPinyin !== "undefined" ? LkBaseChineseToPinyin.zhToPY(pyInput.text) : "")
                                font.family: "Consolas"; font.pixelSize: 12; color: "#0f172a"
                                width: parent.width; elide: Text.ElideRight
                            }
                            Text {
                                text: "• 简拼 zhToJP：" + (typeof LkBaseChineseToPinyin !== "undefined" ? LkBaseChineseToPinyin.zhToJP(pyInput.text) : "")
                                      + "    |    首字母 zhToZM：" + (typeof LkBaseChineseToPinyin !== "undefined" ? LkBaseChineseToPinyin.zhToZM(pyInput.text) : "")
                                font.family: "Consolas"; font.pixelSize: 12; color: "#0176F6"; font.bold: true
                            }
                            Text {
                                text: "• 菜单勾选状态：十字参考线=" + (page.showGridOverlay ? "开" : "关") + "，日志跟随=" + (page.autoScrollLog ? "开" : "关")
                                font.pixelSize: 12; color: "#64748b"
                            }
                        }
                    }
                }
            }

            // 右侧：分页导航组件 LkTurnPageItem
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 500
                radius: 8
                color: "#ffffff"
                border.color: "#e2e8f0"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Text {
                        text: "📄 历史结果数据分页器 (LkTurnPageItem)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 6
                        color: "#eff6ff"
                        border.color: "#bfdbfe"

                        Column {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "正在浏览第 " + turnPager.curentPage + " / " + turnPager.tatalPage + " 页历史过检记录"
                                font.pixelSize: 15
                                font.bold: true
                                color: "#1d4ed8"
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "每页条数容量：" + turnPager.pageCount + " 条/页（支持点击箭头或输入页码按回车跳转）"
                                font.pixelSize: 12
                                color: "#475569"
                            }
                        }
                    }

                    LkTurnPageItem {
                        id: turnPager
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        tatalPage: 24
                        curentPage: 3
                        pageCount: 15
                        onSig_lastBtnClick: page.lastEvent = "LkTurnPageItem 上一页 -> 第 " + curentPage + " 页"
                        onSig_nextBtnClick: page.lastEvent = "LkTurnPageItem 下一页 -> 第 " + curentPage + " 页"
                        onSig_jumpPage: function(p) {
                            page.lastEvent = "LkTurnPageItem 输入跳转 -> 第 " + p + " 页"
                        }
                        onSig_pageCountChange: function(cnt) {
                            page.lastEvent = "LkTurnPageItem 切换每页容量 -> " + cnt + " 条/页"
                        }
                    }
                }
            }
        }
    }
}
