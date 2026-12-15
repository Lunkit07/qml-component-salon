import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI.Views
import "../.."

// LunkitUI 下拉、多选、级联与拼音高亮搜索下拉控件演示页
ControlShowcase {
    id: page
    controlName: "LkComboBox / LkMultiComboBox / LkCascadeComboBox / LkSearchComboBox"
    moduleUri: "LunkitUI.Components"
    brief: "支持一键清空与图标的下拉框、三态复选多选下拉、多级树级联选择器、拼音/简拼模糊高亮搜索下拉与分支选择器"
    demoHeight: 470
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkComboBox.qml",
        "controls/LunkitUI/qml/Components/LkMultiComboBox.qml",
        "controls/LunkitUI/qml/Components/LkCascadeComboBox.qml",
        "controls/LunkitUI/qml/Components/LkSearchComboBox.qml"
    ]


    guidePoints: [
        "【丰富形态的基础与多选下拉】左侧对比普通下拉、带悬浮清除按钮下拉（enableClearBtn: true）、带图标模型下拉（iconRole）以及多选勾选下拉（LkMultiComboBox）与流程分支切换器（LkBranchSelector）。",
        "【三级工具参数级联选择 LkCascadeComboBox】点击右侧『级联参数绑定』，逐层展开流程 → 工具 → 输出字段进行选择，鼠标悬停已选内容右侧可一键清空。",
        "【全拼 / 简拼模糊高亮树搜索 LkSearchComboBox】搭配 LkVagueFilterProxyModel + LkSampleTreeModel，尝试输入中文『深度』、简拼『SDXX』或全拼『shendu』，下拉树会递归筛选叶子并蓝色高亮命中文字！"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Window
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components

Column {
    spacing: 12

    // 1. 支持一键清除的下拉框
    LkComboBox {
        width: 220; height: 32
        enableClearBtn: true
        model: ["海康工业相机", "大华面阵相机", "巴斯勒线阵相机"]
    }

    // 2. 结合拼音/简拼模糊过滤代理模型的树形搜索下拉框
    LkSampleTreeModel { id: visionTree }
    LkVagueFilterProxyModel { id: vagueProxy; sourceModel: visionTree }

    LkSearchComboBox {
        width: 240; height: 32
        filterModel: vagueProxy
        textRole: "display"
        iconRole: "toolIconPath"
        placeholderText: "支持中文 / 全拼 / 简拼搜索算子..."
        rootWindowContent: Window.window ? Window.window.contentItem : null
    }
}`

    apiList: [
        { name: "LkComboBox.enableClearBtn / iconRole", kind: "属性 (bool / string)", desc: "开启悬浮清除按钮，并通过 iconRole 绑定 ListModel 中每个选项的前置图标字段" },
        { name: "LkMultiComboBox.m_displayText", kind: "属性 (string) & 信号", desc: "多选下拉框展示汇总文本，勾选内部复选框时触发 sig_checkedBoxClicked(index, checkState)" },
        { name: "LkCascadeComboBox.popupCombox", kind: "属性 (LkCascadeSelector)", desc: "多级级联弹出选择器，可通过 jsonDataModel 或 updataCameraData(array) 加载层级数据" },
        { name: "LkSearchComboBox.filterModel", kind: "属性 (LkTreeFilterProxyModel)", desc: "绑定树形过滤代理模型（支持 LkTreeFilterProxyModel 或拼音模糊匹配 LkVagueFilterProxyModel）" },
        { name: "LkVagueFilterProxyModel.getHighlightText()", kind: "C++ 方法 (LunkitUI)", desc: "根据中文、全拼或简拼关键字计算原文本中需要高亮着色的中文字符片段" },
        { name: "LkBranchSelector.branches", kind: "属性 (array) & 信号", desc: "条件分支快速切换下拉（LunkitUI.Controls），点击切换分支触发 branchRequested(branchGroupId)" }
    ]

    ListModel {
        id: iconComboModel
        ListElement { displayed: "运行正常 (OK)"; iconSource: "qrc:/LunkitUI/assets/icons/successTip.svg" }
        ListElement { displayed: "性能预警 (WARN)"; iconSource: "qrc:/LunkitUI/assets/icons/warning.svg" }
        ListElement { displayed: "通信异常 (ERR)"; iconSource: "qrc:/LunkitUI/assets/icons/error.svg" }
    }

    property var multiItems: [
        { "checkState": Qt.Checked,   "name": "划痕缺陷 (Scratch)" },
        { "checkState": Qt.Checked,   "name": "气泡缺陷 (Bubble)" },
        { "checkState": Qt.Unchecked, "name": "异物颗粒 (Particle)" },
        { "checkState": Qt.Unchecked, "name": "边缘破损 (Crack)" }
    ]

    function multiSummaryText() {
        var names = []
        for (var i = 0; i < multiItems.length; ++i) {
            if (multiItems[i].checkState === Qt.Checked)
                names.push(multiItems[i].name.split(" ")[0])
        }
        return names.length > 0 ? ("已选 " + names.length + " 项: " + names.join("、")) : ""
    }

    property var sampleCascadeData: [
        {
            "正极涂布主流程": {
                "边缘直线卡尺-01": [
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 0, "paramName": "极耳实测宽度(mm)", "paramNameEn": "TabWidth", "secondClassNameEn": "", "subType": 2, "toolNameEn": "line_caliper_01" },
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 1, "paramName": "边缘拟合角度(deg)", "paramNameEn": "EdgeAngle", "secondClassNameEn": "", "subType": 2, "toolNameEn": "line_caliper_01" }
                ],
                "深度学习分割-02": [
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 0, "paramName": "最大缺陷面积(mm²)", "paramNameEn": "MaxDefectArea", "secondClassNameEn": "", "subType": 2, "toolNameEn": "dl_seg_02" },
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 1, "paramName": "最高置信度得分", "paramNameEn": "MaxScore", "secondClassNameEn": "", "subType": 2, "toolNameEn": "dl_seg_02" }
                ]
            },
            "负极复检子流程": {
                "海康相机采图-01": [
                    { "algorithIndex": -1, "firstClassNameEn": "", "paramIndex": 0, "paramName": "采集帧序号", "paramNameEn": "FrameId", "secondClassNameEn": "", "subType": 2, "toolNameEn": "hik_cam_01" }
                ]
            }
        }
    ]

    LkSampleTreeModel { id: sampleVisionTree }
    LkTreeFilterProxyModel {
        id: exactTreeFilter
        sourceModel: sampleVisionTree
        filterRole: Qt.DisplayRole
    }
    LkVagueFilterProxyModel {
        id: pinyinVagueFilter
        sourceModel: sampleVisionTree
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：基础下拉、图标下拉、多选下拉与分支选择器 ================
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
                    text: "📂 基础 / 可清除 / 图标 / 多选下拉与分支选择"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    ColumnLayout {
                        spacing: 4
                        Text { text: "1. 带悬浮一键清除 (enableClearBtn)"; font.pixelSize: 12; color: "#475569" }
                        LkComboBox {
                            Layout.preferredWidth: 215
                            Layout.preferredHeight: 32
                            enableClearBtn: true
                            model: ["海康 MV-CA050 相机", "大华万兆网面阵相机", "巴斯勒 8K 线阵相机", "虚拟目录回放相机"]
                            onActivated: function(idx) {
                                page.lastEvent = "LkComboBox 选择项 [" + idx + "]: " + currentText
                            }
                        }
                    }

                    ColumnLayout {
                        spacing: 4
                        Text { text: "2. 图文状态下拉 (iconRole)"; font.pixelSize: 12; color: "#475569" }
                        LkComboBox {
                            Layout.preferredWidth: 210
                            Layout.preferredHeight: 32
                            textRole: "displayed"
                            iconRole: "iconSource"
                            model: iconComboModel
                            onActivated: function(idx) {
                                page.lastEvent = "图文 LkComboBox 切换状态: " + currentText
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "3. 多选复选下拉框 (LkMultiComboBox)"; font.pixelSize: 12; color: "#475569" }
                    LkMultiComboBox {
                        id: multiCombo
                        Layout.preferredWidth: 340
                        Layout.preferredHeight: 32
                        placeholderText: "请勾选需要拦截的缺陷类别..."
                        model: page.multiItems
                        m_displayText: page.multiSummaryText()
                        onSig_checkedBoxClicked: function(idx, st) {
                            var next = page.multiItems.slice()
                            next[idx] = { name: next[idx].name, checkState: st }
                            page.multiItems = next
                            page.lastEvent = "LkMultiComboBox 勾选项变更 -> " + page.multiSummaryText()
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "4. 流程图条件分支切换器 (LkBranchSelector)"; font.pixelSize: 12; color: "#475569" }
                    RowLayout {
                        spacing: 10
                        LkBranchSelector {
                            id: branchSel
                            maximumWidth: 390
                            activeBranchGroupId: "branch_ng"
                            branches: [
                                { branchGroupId: "branch_ok", title: "良品放行 (OK)" },
                                { branchGroupId: "branch_ng", title: "缺陷剔除 (NG)" },
                                { branchGroupId: "branch_recheck", title: "AI 复判支路" }
                            ]
                            onBranchRequested: function(groupId) {
                                activeBranchGroupId = groupId
                                page.lastEvent = "LkBranchSelector 切换活动分支 ID -> " + groupId
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：级联选择器与全拼/简拼模糊高亮树搜索 ================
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
                    text: "🔍 三级参数级联与拼音/简拼高亮树搜索"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: "5. 多级工具参数级联选择器 (LkCascadeComboBox)"
                        font.pixelSize: 12
                        color: "#475569"
                    }
                    LkCascadeComboBox {
                        id: cascadeCombo
                        Layout.preferredWidth: 340
                        Layout.preferredHeight: 32
                        placeholderText: "点击逐级展开：流程 → 工具 → 输出结果..."
                        popupCombox.rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                        Component.onCompleted: {
                            popupCombox.updataCameraData(page.sampleCascadeData)
                        }
                        Connections {
                            target: cascadeCombo.popupCombox
                            function onSigActionChanged(actionJson) {
                                page.lastEvent = "LkCascadeComboBox 选中级联参数：「" + actionJson.name + "」"
                            }
                        }
                        onSigClearBtnClicked: page.lastEvent = "已清空 LkCascadeComboBox 级联绑定"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: "6. 精确关键字树形搜索下拉 (LkSearchComboBox + LkTreeFilterProxyModel)"
                        font.pixelSize: 12
                        color: "#475569"
                    }
                    LkSearchComboBox {
                        Layout.preferredWidth: 340
                        Layout.preferredHeight: 32
                        filterModel: exactTreeFilter
                        textRole: "display"
                        iconRole: "toolIconPath"
                        placeholderText: "输入中文关键字（如：卡尺 / 滤波 / 相机）..."
                        rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                        onTextChanged: if (text !== "") page.lastEvent = "精确树搜索下拉当前内容: " + text
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: "7. 拼音/简拼模糊高亮搜索下拉 (试输：sdxx / shendu / jekd / 极耳)"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#0176F6"
                    }
                    LkSearchComboBox {
                        id: vagueSearchCombo
                        Layout.preferredWidth: 340
                        Layout.preferredHeight: 32
                        filterModel: pinyinVagueFilter
                        textRole: "display"
                        iconRole: "toolIconPath"
                        placeholderText: "支持简拼(SDXX)、全拼(shendu)与中文高亮检索..."
                        rootWindowContent: page.Window.window ? page.Window.window.contentItem : null
                        popupTreeView.delegate: LkTreeViewItemDelegate {
                            id: delItem
                            implicitHeight: 32
                            implicitWidth: vagueSearchCombo.popupTreeView.width
                            iconRole: vagueSearchCombo.iconRole
                            textRole: vagueSearchCombo.textRole
                            readonly property string originalText: model[delItem.textRole] || ""
                            readonly property string highlightedText: hasChildren
                                ? ""
                                : pinyinVagueFilter.getHighlightText(
                                      originalText,
                                      vagueSearchCombo.keyword,
                                      model["TextPinYinRole"] || "",
                                      model["TextJianPinRole"] || "",
                                      model["TextZhMainRole"] || "")

                            contentItem: Item {
                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 6
                                    Image {
                                        Layout.preferredWidth: 18
                                        Layout.preferredHeight: 18
                                        fillMode: Image.PreserveAspectFit
                                        visible: model[delItem.iconRole] !== undefined && model[delItem.iconRole] !== ""
                                        source: model[delItem.iconRole] || ""
                                    }
                                    Text {
                                        Layout.fillHeight: true
                                        Layout.fillWidth: true
                                        verticalAlignment: Text.AlignVCenter
                                        clip: true
                                        textFormat: Text.RichText
                                        text: delItem.highlightedText !== ""
                                              ? delItem.originalText.replace(
                                                    delItem.highlightedText,
                                                    "<span style='color:#0176F6;font-weight:bold;'>" + delItem.highlightedText + "</span>")
                                              : delItem.originalText
                                        elide: Text.ElideRight
                                        color: current ? "#0176F6" : "#3A4450"
                                        font.pixelSize: 13
                                    }
                                }
                            }
                            onClicked: {
                                if (hasChildren)
                                    return
                                vagueSearchCombo.text = delItem.originalText
                                vagueSearchCombo.popup.close()
                                page.lastEvent = "拼音模糊搜索选中算子：「" + delItem.originalText + "」"
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
