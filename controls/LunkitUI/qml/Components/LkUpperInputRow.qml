import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components

// LunkitUI 算子参数「上层输入 / 手动输入」双模切换复合行控件
// - isUpperInput == false：中部展示调用方传入的手动输入控件（如 LkIntSpinbox / LkDoubleSpinbox / LkTextEdit / LkComboBox）
// - isUpperInput == true ：中部自动切换为上层工具输出级联选择器（LkCascadeComboBox），右侧按钮亮起蓝色上层输入图标
Item {
    id: root
    width: 380
    height: 34
    implicitWidth: 380
    implicitHeight: 34

    // 左侧参数名标签（labelWidth 设为 0 时隐藏标签，可作为纯输入切换框嵌入任意布局）
    property string labelText: ""
    property int labelWidth: 100
    property color labelColor: "#3A4450"

    // 当前输入模式：true = 上层输入，false = 手动输入
    property bool isUpperInput: false
    // 是否允许在两种模式间切换（如图像源 vec_image 类型仅允许上层输入，可设 canSwitchMode: false, isUpperInput: true）
    property bool canSwitchMode: true
    // 右侧切换按钮图标风格："upper" | "connect"
    property string switchIconStyle: "upper"

    // 上层输入级联数据源（格式同 LkCascadeComboBox.popupCombox.updataCameraData）及当前已绑定的上游路径文本
    property var cascadeModel: []
    property alias linkedText: upperCascade.text
    property string upperPlaceholderText: qsTr("请选择上层工具输出参数...")
    property var rootWindowContent: root.Window.window ? root.Window.window.contentItem : null

    // 手动输入模式下展示的控件（默认作为 default 属性可直接写在子元素中）
    default property alias manualContent: manualSlot.data

    property alias cascadeComboBox: upperCascade
    property alias switchButton: modeBtn

    signal inputModeChanged(bool isUpperInput)
    signal upperSourceSelected(string sourceName, var actionJson)
    signal upperSourceCleared()

    onCascadeModelChanged: {
        if (root.cascadeModel && root.cascadeModel.length > 0) {
            upperCascade.popupCombox.updataCameraData(root.cascadeModel)
        }
    }

    Component.onCompleted: {
        if (root.cascadeModel && root.cascadeModel.length > 0) {
            upperCascade.popupCombox.updataCameraData(root.cascadeModel)
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 6

        // 1. 左侧参数标题
        Text {
            visible: root.labelWidth > 0 && root.labelText !== ""
            Layout.preferredWidth: root.labelWidth
            Layout.fillHeight: true
            text: root.labelText
            font.pixelSize: CustStyle.fontSizeMid
            color: root.enabled ? root.labelColor : CustStyle.placeholderTextColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 2. 中部：手动输入控件槽位 vs 上层输入级联下拉框
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // 2a. 手动输入槽位
            Item {
                id: manualSlot
                anchors.fill: parent
                visible: !root.isUpperInput
                onChildrenChanged: {
                    for (var i = 0; i < children.length; ++i) {
                        var ch = children[i]
                        if (ch && ch.anchors) {
                            ch.anchors.fill = manualSlot
                        }
                    }
                }
            }

            // 2b. 上层输入级联绑定器
            LkCascadeComboBox {
                id: upperCascade
                anchors.fill: parent
                visible: root.isUpperInput
                bgColor: "#F5F9FF"
                textColor: "#0176F6"
                placeholderText: root.upperPlaceholderText
                popupCombox.rootWindowContent: root.rootWindowContent

                Connections {
                    target: upperCascade.popupCombox
                    function onSigActionChanged(actionJson) {
                        root.upperSourceSelected(actionJson.name || "", actionJson)
                    }
                }
                onSigClearBtnClicked: {
                    root.upperSourceCleared()
                }
            }
        }

        // 3. 右侧：上层输入 / 手动输入切换按钮
        LkUpperInputSwitchBtn {
            id: modeBtn
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            visible: root.canSwitchMode
            isUpperInput: root.isUpperInput
            iconStyle: root.switchIconStyle
            onModeToggled: function(upper) {
                root.isUpperInput = upper
                root.inputModeChanged(upper)
            }
        }

        // 仅允许上层输入（锁定态标识，如图像源参数）
        Rectangle {
            visible: !root.canSwitchMode
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            radius: 4
            color: "#F1F5F9"
            border.color: "#CBD5E1"

            Image {
                anchors.centerIn: parent
                width: 18
                height: 18
                fillMode: Image.PreserveAspectFit
                source: "qrc:/LunkitUI/assets/icons/upperinput_check.png"
                opacity: 0.55
            }

            HoverHandler { id: lockHover }
            LkToolTip {
                visible: lockHover.hovered
                text: qsTr("该参数类型仅支持绑定上层输入，不可切换为手动输入")
            }
        }
    }
}
