import QtQuick
import LunkitUI
import LunkitUI.Controls

// LunkitUI 算子参数「上层输入 / 手动输入（用户输入）」二态切换按钮
LkImageBtn {
    id: root
    width: 28
    height: 28
    implicitWidth: 28
    implicitHeight: 28
    radius: 4

    // true = 上层输入模式（级联绑定上游工具输出），false = 手动输入模式（用户直接编辑）
    property bool isUpperInput: false
    // 图标风格："upper"（算子参数上下层图标 upperinput_*.png） | "connect"（链接锁链图标 connect_*.png）
    property string iconStyle: "upper"
    property string switchToManualTip: qsTr("当前：上层输入（点击切换手动输入）")
    property string switchToUpperTip: qsTr("当前：手动输入（点击切换上层输入）")

    signal modeToggled(bool isUpperInput)

    readonly property string __activeIcon: {
        if (root.iconStyle === "connect") {
            return root.isUpperInput
                   ? "qrc:/LunkitUI/assets/icons/connect_check.png"
                   : "qrc:/LunkitUI/assets/icons/connect_uncheck.png"
        }
        return root.isUpperInput
               ? "qrc:/LunkitUI/assets/icons/upperinput_check.png"
               : "qrc:/LunkitUI/assets/icons/upperinput_uncheck.png"
    }

    iconNormal: __activeIcon
    iconHovered: __activeIcon
    iconPress: __activeIcon
    iconChecked: __activeIcon
    iconDisabled: __activeIcon

    bgColorNormal: root.isUpperInput ? "#EEF6FF" : "transparent"
    bgColorHovered: "#E6F1FE"
    bgColorPress: "#CCE4FD"
    borderColor: root.isUpperInput ? "#99C8FC" : "transparent"
    borderColorHovered: "#67ADFA"

    opacity: enabled ? 1.0 : 0.4

    LkToolTip {
        id: modeTip
        text: root.isUpperInput ? root.switchToManualTip : root.switchToUpperTip
        visible: root.hovered && modeTip.text !== ""
    }

    onClicked: {
        root.isUpperInput = !root.isUpperInput
        root.modeToggled(root.isUpperInput)
    }
}
