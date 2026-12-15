import QtQuick
import LunkitUI
import LunkitUI.Controls

// LunkitUI 关联绑定切换按钮（矢量锁链图标 lianjie.svg）
LkSecondBtn {
    id: root
    width: 32
    height: 32
    implicitWidth: 32
    implicitHeight: 32
    checkable: true
    leftRightPadding: 7
    iconUrl: "qrc:/LunkitUI/assets/icons/lianjie.svg"
    iconColor: !root.enabled ? "#BBBDBF" : (root.checked ? "#0176F6" : "#6A7A8B")
    iconColorHovered: "#0176F6"
    iconColorPress: "#005CC1"
    iconColorChecked: "#0176F6"
    bgColorNormal: root.checked ? "#E6F1FE" : "transparent"
    bgColorHovered: "#E6F1FE"
    bgColorChecked: "#E6F1FE"
    bgColorPress: "#CCE4FD"
    borderColor: root.checked ? "#0176F6" : "#D4D6D9"
    borderColorHovered: "#67ADFA"
    borderColorChecked: "#0176F6"
    borderColorPress: "#005CC1"
    tipText: root.checked ? qsTr("已关联上层数据源（点击切回手动输入）") : qsTr("手动输入中（点击关联上层数据源）")
}
