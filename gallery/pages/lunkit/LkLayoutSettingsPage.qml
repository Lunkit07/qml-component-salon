import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI.Views
import "../.."

// LunkitUI 分栏容器、折叠抽屉、设置帮助气泡与规则逻辑表达式编辑器演示页
ControlShowcase {
    id: page
    controlName: "LkSplitViewBase / LkDrawerRect / LkLogicEditor / ProjectSettingsHelpTip"
    moduleUri: "LunkitUI.Views"
    brief: "可鼠标拖拽调宽的双栏工作区分割视图、可展开/收起的折叠抽屉容器、设置问号提示气泡与多条件逻辑表达式弹窗编辑器"
    demoHeight: 455
    sourceFiles: [
        "controls/LunkitUI/qml/Views/LkSplitViewBase.qml",
        "controls/LunkitUI/qml/Views/LkDrawerRect.qml",
        "controls/LunkitUI/qml/Components/LkLogicEditor.qml",
        "controls/LunkitUI/qml/Components/ProjectSettings/ProjectSettingsHelpTip.qml"
    ]


    guidePoints: [
        "【拖拽调宽分割视图 LkSplitViewBase】鼠标按住下方工作区中间的分隔竖线左右拖动，即可平滑调整左侧『折叠参数抽屉栏』与右侧『规则与设置面板』的宽度占比。",
        "【可折叠抽屉面板 LkDrawerRect】点击左侧抽屉标题栏或右侧箭头即可展开/收起子参数组（m_isExpand），适合在窄侧边栏中收纳大量高级相机或算法分组配置。",
        "【规则表达式弹窗编辑器 LkLogicEditor】点击右侧逻辑输入框末尾的公式图标按钮，会弹出带语法变量说明的 721×488 专用多行逻辑编辑大弹窗，点击确定或应用自动回写表达式。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Controls.Basic
import LunkitUI.Views
import LunkitUI.Components

LkSplitViewBase {
    width: 820; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    orientation: Qt.Horizontal

    // 左侧可折叠抽屉面板
    LkDrawerRect {
        SplitView.preferredWidth: 280
        m_titleName: "高级采图参数"
        m_isExpand: true
        contentItem: Rectangle { color: "#F7F8FA" }
    }

    // 右侧缺陷综合判定逻辑编辑器
    Item {
        SplitView.fillWidth: true
        LkLogicEditor {
            width: 320; height: 32
            text: "(area > 1.5) & (score >= 0.8)"
            logicEditPopup.title: "缺陷判定逻辑表达式编辑器"
        }
    }
}`

    apiList: [
        { name: "LkSplitViewBase", kind: "容器 (LunkitUI.Views)", desc: "定制手柄样式的 SplitView 分栏容器，支持水平与垂直多面板拖拽调宽" },
        { name: "LkScrollView", kind: "容器 (LunkitUI.Views)", desc: "采用 CustStyle 浅灰圆角滚动条配色的统一滚动容器" },
        { name: "LkDrawerRect.m_titleName / m_isExpand", kind: "属性 (string / bool)", desc: "折叠抽屉标题与展开状态，收起时自动收缩高度为 titleRectHeight 并旋转箭头图标" },
        { name: "LkLogicEditor.logicEditPopup", kind: "属性 (LkPopup)", desc: "逻辑表达式编辑框：点击右侧图标打开模态编辑窗，通过 descriptionTextItem 配置变量语法说明" },
        { name: "ProjectSettingsHelpTip.helpText", kind: "属性 (string)", desc: "工程设置问号帮助图标控件（LunkitUI.Components），悬停或点击自动弹出自动换行详细解释气泡" }
    ]

    LkSplitViewBase {
        anchors.fill: parent
        orientation: Qt.Horizontal

        // ================ 左栏：LkScrollView + 双层折叠抽屉 LkDrawerRect ================
        Rectangle {
            SplitView.preferredWidth: 420
            SplitView.minimumWidth: 280
            SplitView.maximumWidth: 620
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                Text {
                    text: "↔️ 左侧分栏：可折叠抽屉组 (LkDrawerRect)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                LkScrollView {
                    id: leftScroll
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Column {
                        width: Math.max(240, leftScroll.availableWidth - 6)
                        spacing: 10

                        LkDrawerRect {
                            id: drawerCam
                            width: parent.width
                            height: m_isExpand ? 168 : titleRectHeight
                            titleRectHeight: 42
                            m_titleForeground: "#F0F4FA"
                            m_titleName: "📷 相机与光源通道参数 (点击标题折叠)"
                            m_isExpand: true
                            contentItemTopMarge: 6
                            onM_isExpandChanged: page.lastEvent = "抽屉 [相机与光源通道参数] -> " + (m_isExpand ? "已展开" : "已折叠")

                            contentItem: Rectangle {
                                color: "#F8FAFC"
                                border.color: "#E2E8F0"
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    LkLabelIntSpinbox {
                                        Layout.fillWidth: true; Layout.preferredHeight: 32
                                        labelText: "光源亮度 CH1"; labelWidth: 95
                                        min: 0; max: 255; realValue: 185
                                    }
                                    LkLabelComBobox {
                                        Layout.fillWidth: true; Layout.preferredHeight: 32
                                        labelText: "像素格式"; labelWidth: 95
                                        comboModel: ["Mono8 黑白", "BayerRG8 彩色", "RGB8Packed"]
                                    }
                                }
                            }
                        }

                        LkDrawerRect {
                            id: drawerSave
                            width: parent.width
                            height: m_isExpand ? 156 : titleRectHeight
                            titleRectHeight: 42
                            m_titleForeground: "#F0F4FA"
                            m_titleName: "💾 自动落盘与清理策略 (点击标题展开)"
                            m_isExpand: false
                            contentItemTopMarge: 6
                            onM_isExpandChanged: page.lastEvent = "抽屉 [自动落盘与清理策略] -> " + (m_isExpand ? "已展开" : "已折叠")

                            contentItem: Rectangle {
                                color: "#F8FAFC"
                                border.color: "#E2E8F0"
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    LkSwitch { text: "磁盘剩余低于 15% 时自动循环覆盖"; checked: true }
                                    LkSwitch { text: "压缩保存为无损 WebP / PNG"; checked: false }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ================ 右栏：逻辑编辑器 LkLogicEditor + 帮助提示 ProjectSettingsHelpTip ================
        Rectangle {
            SplitView.fillWidth: true
            SplitView.minimumWidth: 340
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "🧮 右侧分栏：缺陷综合判定逻辑编辑器 (LkLogicEditor)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    ProjectSettingsHelpTip {
                        helpText: "ProjectSettingsHelpTip 帮助图标组件：适用于工程设置或复杂算子标题旁，点击或悬停即可向现场工程师解释规则语法与参数含义。"
                    }
                    Item { Layout.fillWidth: true }
                }

                Text {
                    Layout.fillWidth: true
                    text: "在下方文本框直接编辑判定公式，或点击输入框右侧的『fx 逻辑图标』打开完整语法弹窗编辑："
                    font.pixelSize: 12
                    color: "#475569"
                    wrapMode: Text.Wrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    LkLogicEditor {
                        id: ruleEditor
                        Layout.fillWidth: true
                        height: 34
                        text: "(class == \"划痕\" & area >= 1.25) | (score > 0.92 & h_w_ratio > 4.0)"
                        logicEditPopup.title: "NG 缺陷综合判定逻辑表达式编辑器"
                        descriptionTextItem.text: "# 可用变量：长 h, 宽 w, 高宽比 h_w_ratio, 面积 area, 缺陷类别 class, 置信度 score\n# 逻辑运算符：与 &, 或 |    比较运算符：==, !=, >, >=, <, <=\n# 支持使用圆括号 () 调整运算优先级，修改后点击『确定』或『应用』即可同步回写。"
                        onTextChanged: page.lastEvent = "LkLogicEditor 规则更新: " + text
                    }
                    LkSecondBtn {
                        height: 34
                        text: "填入严苛模板"
                        onClicked: {
                            ruleEditor.text = "(area >= 0.5 & score >= 0.75) | (diagonal > 8.0)"
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#0f172a"
                    border.color: "#1e293b"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 8
                        Text {
                            text: "当前生效的判定表达式实时预览："
                            font.pixelSize: 12
                            font.bold: true
                            color: "#38bdf8"
                        }
                        Text {
                            Layout.fillWidth: true
                            text: ruleEditor.text || "(空表达式)"
                            font.family: "Consolas"
                            font.pixelSize: 14
                            color: "#f8fafc"
                            wrapMode: Text.Wrap
                        }
                        Item { Layout.fillHeight: true }
                        Text {
                            text: "提示：拖动左右两栏中间的竖向分割条可实时测试 LkSplitViewBase 分栏宽度调节。"
                            font.pixelSize: 12
                            color: "#94a3b8"
                        }
                    }
                }
            }
        }
    }
}
