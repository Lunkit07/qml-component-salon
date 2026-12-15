import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 选择与开关控件演示页：LkCheckBox / LkRadioButton / LkSwitch / LkSegmentedButton
ControlShowcase {
    id: page
    controlName: "LkCheckBox / LkRadioButton / LkSwitch / LkSegmentedButton"
    moduleUri: "LunkitUI.Controls"
    brief: "支持父子三态联动的矢量复选框、单选按钮组、滑动开关及 Canvas 绘制的双态分段切换按钮"
    demoHeight: 430
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkCheckBox.ui.qml",
        "controls/LunkitUI/qml/Controls/LkRadioButton.ui.qml",
        "controls/LunkitUI/qml/Controls/LkSwitch.ui.qml",
        "controls/LunkitUI/qml/Components/LkSegmentedButton.qml"
    ]


    guidePoints: [
        "【父子三态复选框联动】勾选或取消下方任意算法检测项，顶部『全选检测工位』父级 LkCheckBox 会通过 ButtonGroup 自动在全选、半选（PartiallyChecked）与未选三态间切换。",
        "【单选组与文字对齐滑动开关】右侧展示互斥触发模式单选组（LkRadioButton），以及支持文字居左/居右与自定义滑槽尺寸（indicatorW / indicatorH）的 LkSwitch。",
        "【双态分段切换器 LkSegmentedButton】来自 LunkitUI.Components，常用于工作台『数据 / 关系』或『列表 / 图表』双视图一键切换。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI.Components

ColumnLayout {
    spacing: 12

    // 1. 父子三态联动复选框
    ButtonGroup { id: childGroup; exclusive: false; checkState: allBox.checkState }
    LkCheckBox { id: allBox; text: "全选检测项"; checkState: childGroup.checkState }
    RowLayout {
        LkCheckBox { text: "划痕检测"; checked: true; ButtonGroup.group: childGroup }
        LkCheckBox { text: "气泡检测"; checked: false; ButtonGroup.group: childGroup }
    }

    // 2. 滑动开关与双态分段按钮
    LkSwitch { text: "启用 GPU 推理加速"; checked: true }
    LkSegmentedButton {
        width: 132; height: 30
        firstText: "数据视图"; secondText: "拓扑关系"
    }
}`

    apiList: [
        { name: "LkCheckBox.checkState", kind: "属性 (Qt.CheckState)", desc: "复选状态：Qt.Unchecked / Qt.PartiallyChecked（半选横杠图标） / Qt.Checked" },
        { name: "LkCheckBox.checkBoxSize", kind: "属性 (int)", desc: "矢量复选框图标尺寸，默认 16px" },
        { name: "LkRadioButton", kind: "控件 (Controls)", desc: "LunkitUI 矢量单选按钮，同一父容器或同一 ButtonGroup 下自动互斥单选" },
        { name: "LkSwitch.checked", kind: "属性 (bool)", desc: "开关当前开合状态，开启时为品牌蓝 #0176F6，关闭时为 #B7BFC7" },
        { name: "LkSwitch.textAlignmentRight", kind: "属性 (bool)", desc: "控制说明文字位于滑块左侧还是右侧，并可通过 indicatorW / indicatorH 调整滑块宽高" },
        { name: "LkSegmentedButton.firstText / secondText", kind: "属性 (string)", desc: "分段切换按钮左右两段文本（位于 LunkitUI.Components），checked=false 选左段，true 选右段" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：三态复选框实战面板 ================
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
                spacing: 12

                Text {
                    text: "☑️ 父子三态联动复选框 (LkCheckBox)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                ButtonGroup {
                    id: defectGroup
                    exclusive: false
                    checkState: parentCheck.checkState
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: 6
                    color: "#f8fafc"
                    border.color: "#e2e8f0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        LkCheckBox {
                            id: parentCheck
                            text: "全选缺陷检测工序（父节点自动三态）"
                            checkState: defectGroup.checkState
                            onClicked: page.lastEvent = "点击父复选框，当前 checkState = " + checkState
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: parentCheck.checkState === Qt.Checked ? "状态：全部启用"
                                : (parentCheck.checkState === Qt.PartiallyChecked ? "状态：部分启用" : "状态：全部关闭")
                            font.pixelSize: 12
                            font.bold: true
                            color: "#0176F6"
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 8
                    columnSpacing: 16

                    LkCheckBox {
                        text: "极片边缘毛刺检测"
                        checked: true
                        ButtonGroup.group: defectGroup
                        onClicked: page.lastEvent = "极片边缘毛刺检测 -> " + checked
                    }
                    LkCheckBox {
                        text: "涂布表面划痕检测"
                        checked: true
                        ButtonGroup.group: defectGroup
                        onClicked: page.lastEvent = "涂布表面划痕检测 -> " + checked
                    }
                    LkCheckBox {
                        text: "暗斑与漏金属检测"
                        checked: false
                        ButtonGroup.group: defectGroup
                        onClicked: page.lastEvent = "暗斑与漏金属检测 -> " + checked
                    }
                    LkCheckBox {
                        text: "极耳尺寸对齐测量"
                        checked: false
                        ButtonGroup.group: defectGroup
                        onClicked: page.lastEvent = "极耳尺寸对齐测量 -> " + checked
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#f1f5f9" }

                Text {
                    text: "禁用态对比展示："
                    font.pixelSize: 12
                    color: "#64748b"
                }

                RowLayout {
                    spacing: 18
                    LkCheckBox { text: "禁用未选"; enabled: false }
                    LkCheckBox { text: "禁用半选"; checkState: Qt.PartiallyChecked; enabled: false }
                    LkCheckBox { text: "禁用已选"; checked: true; enabled: false }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：单选按钮、开关与分段切换按钮 ================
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
                    text: "🎛 单选组 / 滑动开关 / 双态分段按钮"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "1. 触发采图模式单选组 (LkRadioButton)"
                    RowLayout {
                        spacing: 18
                        LkRadioButton {
                            text: "硬件外触发"
                            checked: true
                            onClicked: page.lastEvent = "切换触发模式：硬件外触发"
                        }
                        LkRadioButton {
                            text: "软件软触发"
                            onClicked: page.lastEvent = "切换触发模式：软件软触发"
                        }
                        LkRadioButton {
                            text: "离线回放"
                            onClicked: page.lastEvent = "切换触发模式：离线回放"
                        }
                        LkRadioButton {
                            text: "禁用选项"
                            enabled: false
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "2. 滑动开关 (LkSwitch)"
                    GridLayout {
                        columns: 2
                        columnSpacing: 24
                        rowSpacing: 8
                        LkSwitch {
                            id: swSaveNg
                            text: "自动保存 NG 缺陷原图"
                            checked: true
                            onClicked: page.lastEvent = "自动保存 NG 缺陷原图: " + (checked ? "开启" : "关闭")
                        }
                        LkSwitch {
                            id: swMes
                            text: "实时上报 MES 系统"
                            checked: false
                            onClicked: page.lastEvent = "实时上报 MES 系统: " + (checked ? "开启" : "关闭")
                        }
                        LkSwitch { text: "禁用开启态"; checked: true; enabled: false }
                        LkSwitch { text: "禁用关闭态"; checked: false; enabled: false }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "3. 双态分段切换按钮 (LkSegmentedButton)"
                    RowLayout {
                        spacing: 16
                        LkSegmentedButton {
                            id: segMode
                            Layout.preferredWidth: 140
                            Layout.preferredHeight: 30
                            firstText: "数据表格"
                            secondText: "关系拓扑"
                            onClicked: page.lastEvent = "LkSegmentedButton 切换至：「" + (checked ? secondText : firstText) + "」"
                        }
                        LkSegmentedButton {
                            id: segUnit
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 30
                            firstText: "毫米 mm"
                            secondText: "像素 px"
                            onClicked: page.lastEvent = "单位分段切换至：「" + (checked ? secondText : firstText) + "」"
                        }
                        Text {
                            text: "当前视图：" + (segMode.checked ? "关系拓扑" : "数据表格") + " · " + (segUnit.checked ? "px" : "mm")
                            font.pixelSize: 12
                            font.bold: true
                            color: "#0176F6"
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
