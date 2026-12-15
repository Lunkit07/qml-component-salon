import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 流程节点参数「上层输入 vs 手动输入」切换按钮与双模参数行演示页
ControlShowcase {
    id: page
    controlName: "LkUpperInputSwitchBtn / LkUpperInputRow / LkLinkButton"
    moduleUri: "LunkitUI.Components"
    brief: "LunkitUI 流程节点标志性的「上层输入 / 手动输入」一键切换按钮与双模复合参数行（手动编辑控件 ⇄ 上游工具级联选择器）"
    demoHeight: 475
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkUpperInputSwitchBtn.qml",
        "controls/LunkitUI/qml/Components/LkUpperInputRow.qml",
        "controls/LunkitUI/qml/Controls/LkLinkButton.qml"
    ]


    guidePoints: [
        "【一键切换手动输入与上层输入】点击左侧每一行最右边的切换按钮（LkUpperInputSwitchBtn）：灰色未选中时为『手动输入模式』（展示步进器/下拉框/文本框）；点亮蓝色图标后自动切换为『上层输入模式』（原位变为 LkCascadeComboBox 级联引用上游算子输出）。",
        "【三种切换按钮图标风格对比】顶部同时展示独立原子按钮：算子参数上下层图标（iconStyle: 'upper'）、参数连线图标（iconStyle: 'connect'）以及矢量锁链关联按钮（LkLinkButton）。",
        "【支持纯上层锁定模式 & 实时连线拓扑预览】如第一行『输入图像源』设置 canSwitchMode: false 后锁定为仅允许上层输入；右侧面板实时输出每个参数当前走『手动值』还是『上游连线绑定』。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import LunkitUI.Controls
import LunkitUI.Components

ColumnLayout {
    width: 460
    spacing: 10

    readonly property var upstreamToolOutputs: [
        {
            "流程1 · 预处理": {
                "01 相机采图": [
                    { algorithIndex: -1, firstClassNameEn: "", paramIndex: 0, paramName: "图像平均灰度(int)", paramNameEn: "MeanGray", secondClassNameEn: "", subType: 2, toolNameEn: "cam_01" }
                ]
            }
        }
    ]

    // 1. 双模参数行：可在「手动输入整数步进器」与「上层工具输出级联绑定」间一键切换
    LkUpperInputRow {
        id: thresholdRow
        Layout.fillWidth: true
        Layout.preferredHeight: 34
        labelText: "二值化阈值"
        labelWidth: 95
        isUpperInput: false
        cascadeModel: upstreamToolOutputs
        rootWindowContent: Window.window ? Window.window.contentItem : null

        // 手动输入模式下展示的控件
        LkIntSpinbox {
            from: 0; to: 255; value: 128
        }
    }

    // 2. 也可单独使用右侧的上层/手动切换图标按钮
    LkUpperInputSwitchBtn {
        isUpperInput: false
        onModeToggled: (upper) => console.log("切换为:", upper ? "上层输入" : "手动输入")
    }
}`

    apiList: [
        { name: "LkUpperInputSwitchBtn.isUpperInput", kind: "属性 (bool) & 信号", desc: "true 显示蓝色上层输入图标，false 显示灰色手动输入图标；点击触发 modeToggled(isUpperInput)" },
        { name: "LkUpperInputSwitchBtn.iconStyle", kind: "属性 (string)", desc: "可选 'upper'（默认算子上下层图标 upperinput_*.png）或 'connect'（连接图标 connect_*.png）" },
        { name: "LkLinkButton.checked", kind: "控件 (Controls)", desc: "基于矢量锁链图标 lianjie.svg 的可勾选关联切换按钮，常用于设计器控件数据绑定开关" },
        { name: "LkUpperInputRow.manualContent", kind: "默认子属性", desc: "手动输入模式（isUpperInput=false）时显示的编辑控件，如 LkIntSpinbox / LkDoubleSpinbox / LkComboBox / LkTextEdit" },
        { name: "LkUpperInputRow.cascadeModel", kind: "属性 (array) & 信号", desc: "上层输入模式时绑定的上游流程/工具/输出级联数组，选择后触发 upperSourceSelected(sourceName, actionJson)" },
        { name: "LkUpperInputRow.canSwitchMode", kind: "属性 (bool)", desc: "设为 false 时锁定模式并隐藏可点击切换按钮（适用于 vec_image / coordinateAxis 等仅允许上层输入的参数）" }
    ]

    property string currentIconStyle: "upper"

    property var upstreamOutputs: [
        {
            "流程1 · 涂布图像预处理": {
                "01 海康相机采图": [
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 0, "paramName": "输出原图(vec_image)", "paramNameEn": "OutImage", "secondClassNameEn": "", "subType": 2, "toolNameEn": "hik_cam_01" },
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 1, "paramName": "图像平均灰度(int)", "paramNameEn": "MeanGray", "secondClassNameEn": "", "subType": 2, "toolNameEn": "hik_cam_01" }
                ],
                "02 极耳直线卡尺": [
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 0, "paramName": "动态阈值推荐值(int)", "paramNameEn": "AutoThresh", "secondClassNameEn": "", "subType": 2, "toolNameEn": "caliper_02" },
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 1, "paramName": "实测像素当量(double)", "paramNameEn": "CalcScale", "secondClassNameEn": "", "subType": 2, "toolNameEn": "caliper_02" },
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 2, "paramName": "识别配方型号(string)", "paramNameEn": "RecipeCode", "secondClassNameEn": "", "subType": 2, "toolNameEn": "caliper_02" }
                ]
            }
        }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：算子输入参数「上层输入 ⇄ 手动输入」交互面板 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 550
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 11

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "🔗 算子输入参数面板（点击行末图标切换 上层输入 ⇄ 手动输入）"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                }

                // 顶部：三种独立切换按钮样式展示栏
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: 6
                    color: "#f8fafc"
                    border.color: "#e2e8f0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Text { text: "独立切换按钮样式："; font.pixelSize: 12; color: "#475569" }

                        LkUpperInputSwitchBtn {
                            id: standaloneUpperBtn
                            isUpperInput: true
                            iconStyle: "upper"
                            onModeToggled: function(u) {
                                page.lastEvent = "独立按钮(upper 风格) 切换为：" + (u ? "上层输入" : "手动输入")
                            }
                        }
                        Text { text: "上下层图标"; font.pixelSize: 12; color: "#334155" }

                        LkUpperInputSwitchBtn {
                            id: standaloneConnBtn
                            isUpperInput: false
                            iconStyle: "connect"
                            onModeToggled: function(u) {
                                page.lastEvent = "独立按钮(connect 风格) 切换为：" + (u ? "上层输入" : "手动输入")
                            }
                        }
                        Text { text: "连线图标"; font.pixelSize: 12; color: "#334155" }

                        LkLinkButton {
                            id: standaloneLinkBtn
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            checked: true
                            onToggled: page.lastEvent = "LkLinkButton(矢量锁链) 关联状态 = " + checked
                        }
                        Text { text: "矢量锁链"; font.pixelSize: 12; color: "#334155" }

                        Item { Layout.fillWidth: true }

                        LkSecondBtn {
                            Layout.preferredHeight: 28
                            leftRightPadding: 10
                            text: page.currentIconStyle === "upper" ? "切换为连线图标" : "切换为上下层图标"
                            onClicked: {
                                page.currentIconStyle = (page.currentIconStyle === "upper" ? "connect" : "upper")
                                page.lastEvent = "下方参数行切换按钮风格已改为: " + page.currentIconStyle
                            }
                        }
                    }
                }

                // 参数行 1：图像源（锁定仅允许上层输入）
                LkUpperInputRow {
                    id: rowImageSrc
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    labelText: "输入图像源"
                    labelWidth: 96
                    isUpperInput: true
                    canSwitchMode: false
                    linkedText: "输出原图(vec_image)"
                    cascadeModel: page.upstreamOutputs
                    rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                    onUpperSourceSelected: function(src) {
                        page.lastEvent = "[输入图像源] 绑定上层输出 -> " + src
                    }
                }

                // 参数行 2：二值化阈值（默认手动输入 LkIntSpinbox，可切换上层输入）
                LkUpperInputRow {
                    id: rowThreshold
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    labelText: "二值化阈值"
                    labelWidth: 96
                    isUpperInput: false
                    switchIconStyle: page.currentIconStyle
                    linkedText: "动态阈值推荐值(int)"
                    cascadeModel: page.upstreamOutputs
                    rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                    onInputModeChanged: function(upper) {
                        page.lastEvent = "[二值化阈值] 切换为：" + (upper ? "【上层输入模式】" : "【手动输入模式】")
                    }
                    onUpperSourceSelected: function(src) {
                        page.lastEvent = "[二值化阈值] 绑定上层输出 -> " + src
                    }

                    LkIntSpinbox {
                        id: manualThreshSpin
                        from: 0; to: 255; value: 135; stepSize: 5
                        onSignalValueChanged: function(v) {
                            page.lastEvent = "[二值化阈值] 手动修改整数值 = " + v
                        }
                    }
                }

                // 参数行 3：像素物理当量（默认上层输入，可切回手动 LkDoubleSpinbox）
                LkUpperInputRow {
                    id: rowPixelScale
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    labelText: "像素物理当量"
                    labelWidth: 96
                    isUpperInput: true
                    switchIconStyle: page.currentIconStyle
                    linkedText: "实测像素当量(double)"
                    cascadeModel: page.upstreamOutputs
                    rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                    onInputModeChanged: function(upper) {
                        page.lastEvent = "[像素物理当量] 切换为：" + (upper ? "【上层输入模式】" : "【手动输入模式】")
                    }
                    onUpperSourceSelected: function(src) {
                        page.lastEvent = "[像素物理当量] 绑定上层输出 -> " + src
                    }

                    LkDoubleSpinbox {
                        id: manualScaleSpin
                        from: 0.001; to: 5.0; decimals: 4; stepSize: 0.005; value: 0.025
                        onSignalValueChanged: function(v) {
                            page.lastEvent = "[像素物理当量] 手动修改浮点值 = " + v
                        }
                    }
                }

                // 参数行 4：极片配方代号（默认手动 LkTextEdit，可切上层输入）
                LkUpperInputRow {
                    id: rowRecipeName
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    labelText: "极片配方代号"
                    labelWidth: 96
                    isUpperInput: false
                    switchIconStyle: page.currentIconStyle
                    cascadeModel: page.upstreamOutputs
                    rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                    onInputModeChanged: function(upper) {
                        page.lastEvent = "[极片配方代号] 切换为：" + (upper ? "【上层输入模式】" : "【手动输入模式】")
                    }
                    onUpperSourceSelected: function(src) {
                        page.lastEvent = "[极片配方代号] 绑定上层输出 -> " + src
                    }

                    LkTextEdit {
                        id: manualRecipeEdit
                        text: "CATL-NCM811-A03"
                        placeholderText: "手动输入配方编号..."
                        onTextEdited: page.lastEvent = "[极片配方代号] 手动输入 = " + text
                    }
                }

                // 参数行 5：滤波核尺寸（默认手动 LkComboBox，可切上层输入）
                LkUpperInputRow {
                    id: rowKernelCombo
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    labelText: "高斯滤波核"
                    labelWidth: 96
                    isUpperInput: false
                    switchIconStyle: page.currentIconStyle
                    cascadeModel: page.upstreamOutputs
                    rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                    onInputModeChanged: function(upper) {
                        page.lastEvent = "[高斯滤波核] 切换为：" + (upper ? "【上层输入模式】" : "【手动输入模式】")
                    }
                    onUpperSourceSelected: function(src) {
                        page.lastEvent = "[高斯滤波核] 绑定上层输出 -> " + src
                    }

                    LkComboBox {
                        id: manualKernelBox
                        model: ["3 × 3 标准核", "5 × 5 平滑核", "7 × 7 强降噪核"]
                        onActivated: page.lastEvent = "[高斯滤波核] 手动下拉选择 = " + currentText
                    }
                }

                // 快捷批量切换操作栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    LkSecondBtn {
                        Layout.preferredHeight: 30
                        text: "全部切为上层输入"
                        onClicked: {
                            rowThreshold.isUpperInput = true
                            rowPixelScale.isUpperInput = true
                            rowRecipeName.isUpperInput = true
                            rowKernelCombo.isUpperInput = true
                            page.lastEvent = "已将所有可切换参数一键设为【上层输入模式】"
                        }
                    }
                    LkSecondBtn {
                        Layout.preferredHeight: 30
                        text: "全部切回手动输入"
                        onClicked: {
                            rowThreshold.isUpperInput = false
                            rowPixelScale.isUpperInput = false
                            rowRecipeName.isUpperInput = false
                            rowKernelCombo.isUpperInput = false
                            page.lastEvent = "已将所有可切换参数一键恢复为【手动输入模式】"
                        }
                    }
                    Item { Layout.fillWidth: true }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：参数来源模式（上层连线 vs 手动值）实时拓扑快照 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 430
            radius: 8
            color: "#0f172a"
            border.color: "#1e293b"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "📡 算子输入来源实时解析 (userInput: 0=上层 / 1=手动)"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#38bdf8"
                }

                TextEdit {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    readOnly: true
                    selectByMouse: true
                    font.family: "Consolas"
                    font.pixelSize: 12
                    color: "#e2e8f0"
                    wrapMode: TextEdit.Wrap
                    text: JSON.stringify([
                        {
                            param: "输入图像源",
                            mode: "上层输入 (锁定)",
                            userInput: 0,
                            source: rowImageSrc.linkedText || "(未选择上游输出)"
                        },
                        {
                            param: "二值化阈值",
                            mode: rowThreshold.isUpperInput ? "上层输入" : "手动输入",
                            userInput: rowThreshold.isUpperInput ? 0 : 1,
                            effective: rowThreshold.isUpperInput
                                       ? ("🔗 " + (rowThreshold.linkedText || "待选上游参数"))
                                       : ("✍️ " + manualThreshSpin.value)
                        },
                        {
                            param: "像素物理当量",
                            mode: rowPixelScale.isUpperInput ? "上层输入" : "手动输入",
                            userInput: rowPixelScale.isUpperInput ? 0 : 1,
                            effective: rowPixelScale.isUpperInput
                                       ? ("🔗 " + (rowPixelScale.linkedText || "待选上游参数"))
                                       : ("✍️ " + manualScaleSpin.text)
                        },
                        {
                            param: "极片配方代号",
                            mode: rowRecipeName.isUpperInput ? "上层输入" : "手动输入",
                            userInput: rowRecipeName.isUpperInput ? 0 : 1,
                            effective: rowRecipeName.isUpperInput
                                       ? ("🔗 " + (rowRecipeName.linkedText || "待选上游参数"))
                                       : ("✍️ " + manualRecipeEdit.text)
                        },
                        {
                            param: "高斯滤波核",
                            mode: rowKernelCombo.isUpperInput ? "上层输入" : "手动输入",
                            userInput: rowKernelCombo.isUpperInput ? 0 : 1,
                            effective: rowKernelCombo.isUpperInput
                                       ? ("🔗 " + (rowKernelCombo.linkedText || "待选上游参数"))
                                       : ("✍️ " + manualKernelBox.currentText)
                        }
                    ], null, 2)
                }
            }
        }
    }
}
