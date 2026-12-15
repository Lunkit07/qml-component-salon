import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import "../.."

// LunkitUI 带标签复合表单行控件演示页：LkLabelTextField / LkLabelComBobox / LkLabelIntSpinbox / LkLabelDoubleSpinbox / LkLabelSelectFile
ControlShowcase {
    id: page
    controlName: "LkLabelTextField / LkLabelComBobox / LkLabelIntSpinbox / LkLabelSelectFile"
    moduleUri: "LunkitUI.Components"
    brief: "左标签右输入对齐的标准化工具参数配置表单行家族：免去重复编写 RowLayout + Label 对齐样板代码"
    demoHeight: 430
    sourceFiles: [
        "controls/LunkitUI/qml/Components/LabelComponents/LkLabelTextField.qml",
        "controls/LunkitUI/qml/Components/LabelComponents/LkLabelComBobox.qml",
        "controls/LunkitUI/qml/Components/LabelComponents/LkLabelIntSpinbox.qml",
        "controls/LunkitUI/qml/Components/LabelComponents/LkLabelSelectFile.qml"
    ]


    guidePoints: [
        "【统一 labelWidth 自动对齐】五个复合表单控件均提供 labelText 与 labelWidth 属性，只需给定相同 labelWidth（如 110），即可快速拼出整齐对齐的算法参数面板。",
        "【内置错误气泡与红色警示态】LkLabelTextField / IntSpinbox / DoubleSpinbox 均内置 setColorIsFail(bool) 与 errorTipText，适合做参数越界或必填项即时提醒。",
        "【右侧实时汇总卡片】修改左侧任意一项工具配置参数，右侧 JSON 预览面板会立刻同步响应对应的导出信号。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Layouts
import LunkitUI.Components

ColumnLayout {
    spacing: 10

    LkLabelTextField {
        width: 340; height: 36
        labelText: "工位名称"; labelWidth: 90
        textFieldText: "正极涂布工位"
    }
    LkLabelComBobox {
        width: 340; height: 36
        labelText: "相机触发源"; labelWidth: 90
        comboModel: ["Line0 光电触发", "编码器倍频触发", "软件定时触发"]
    }
    LkLabelIntSpinbox {
        width: 340; height: 36
        labelText: "采样帧率"; labelWidth: 90
        min: 1; max: 120; realValue: 30
    }
    LkLabelDoubleSpinbox {
        width: 340; height: 36
        labelText: "像素当量"; labelWidth: 90
        min: 0.001; max: 5.0; decimals: 4; value: 0.025
    }
    LkLabelSelectFile {
        width: 340; height: 36
        labelText: "模型路径"; labelWidth: 90
        textFieldPlaceholderText: "选择 .onnx / .tsapp 文件"
    }
}`

    apiList: [
        { name: "labelText / labelWidth", kind: "通用属性 (string / int)", desc: "五个 LkLabel* 复合控件共有的左侧标题文本与固定标签列宽" },
        { name: "LkLabelTextField.textFieldText", kind: "属性 (string) & 信号", desc: "输入框文本，修改后触发 sig_textFieldTextChanged(val) 与 sig_textFieldModified(val)" },
        { name: "LkLabelComBobox.comboModel", kind: "属性 (var) & 信号", desc: "下拉数据源，选择后触发 comboboxActivated(text, index) 与 comboboxCurrentIndexChanged" },
        { name: "LkLabelIntSpinbox.min / max / realValue", kind: "属性 (int) & 信号", desc: "带标签整数步进器，数值变化触发 signalValueChanged(text)" },
        { name: "LkLabelDoubleSpinbox.decimals / value", kind: "属性 (int / double)", desc: "带标签浮点步进器，变化时触发 signalDoubleValueChanged(currentText, type)" },
        { name: "LkLabelSelectFile.nameFilters", kind: "属性 (array) & 信号", desc: "带标签文件选择行，点击文件夹图标选择文件后触发 sig_selectPath(path)" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：五种标准带标签参数行 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 530
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "📋 视觉算子参数配置面板 (LkLabel* 系列)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkSecondBtn {
                        height: 28
                        text: "模拟校验报错"
                        onClicked: {
                            const nextFail = !lblName.isFailText
                            lblName.setColorIsFail(nextFail)
                            lblFps.setColorIsFail(nextFail)
                            page.lastEvent = nextFail ? "已开启参数行橙红异常警示边框" : "已恢复正常边框样式"
                        }
                    }
                }

                LkLabelTextField {
                    id: lblName
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    labelText: "算子实例名"
                    labelWidth: 105
                    textFieldText: "极片缺陷分割_V3"
                    textFieldPlaceholderText: "请输入算子名称"
                    onSig_textFieldTextChanged: function(val) {
                        page.lastEvent = "LkLabelTextField -> 算子实例名: " + val
                    }
                }

                LkLabelComBobox {
                    id: lblTrigger
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    labelText: "推理设备"
                    labelWidth: 105
                    comboModel: ["CUDA GPU:0 (TensorRT FP16)", "CUDA GPU:1 (ONNXRuntime)", "CPU AVX2 多线程"]
                    comboCurrentIndex: 0
                    onComboboxActivated: function(txt, idx) {
                        page.lastEvent = "LkLabelComBobox -> 切换推理设备 [" + idx + "]: " + txt
                    }
                }

                LkLabelIntSpinbox {
                    id: lblFps
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    labelText: "批处理上限"
                    labelWidth: 105
                    min: 1
                    max: 64
                    realValue: 8
                    stepSize: 1
                    onSignalValueChanged: function(txt) {
                        page.lastEvent = "LkLabelIntSpinbox -> 批处理上限: " + txt
                    }
                }

                LkLabelDoubleSpinbox {
                    id: lblScale
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    labelText: "物理像素当量"
                    labelWidth: 105
                    min: 0.001
                    max: 10.0
                    decimals: 4
                    stepSize: 0.005
                    value: 0.0245
                    onSignalDoubleValueChanged: function(txt, type) {
                        page.lastEvent = "LkLabelDoubleSpinbox -> 物理像素当量: " + txt + " mm/px"
                    }
                }

                LkLabelSelectFile {
                    id: lblModelFile
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    labelText: "权重文件路径"
                    labelWidth: 105
                    layoutLRMargin: 0
                    textFieldText: "D:/models/coating_defect_fp16.engine"
                    textFieldPlaceholderText: "点击右侧文件夹按钮浏览..."
                    nameFilters: ["Engine / ONNX (*.engine *.onnx *.tsapp)", "All Files (*)"]
                    onSig_selectPath: function(path) {
                        page.lastEvent = "LkLabelSelectFile -> 已选文件: " + path
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：实时参数 JSON 同步看板 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 450
            radius: 8
            color: "#0f172a"
            border.color: "#1e293b"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "📡 表单双向绑定实时配置快照 (JSON)"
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
                    font.pixelSize: 13
                    color: "#e2e8f0"
                    wrapMode: TextEdit.Wrap
                    text: JSON.stringify({
                        operatorName: lblName.textFieldText,
                        deviceBackend: lblTrigger.comboCurrentText,
                        maxBatchSize: lblFps.realValue,
                        mmPerPixel: Number(lblScale.value.toFixed(4)),
                        modelPath: lblModelFile.textFieldText,
                        validationFailed: lblName.isFailText
                    }, null, 4)
                }
            }
        }
    }
}
