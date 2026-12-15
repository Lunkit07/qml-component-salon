import QtQuick

LkBaseBtn {
    bgColorHovered: "#E6F1FE"
    bgColorPress: "#CCE4FD"
    bgColorChecked: "#0176F6"

    textColor: "#3A4450"
    textColorHovered: textColor
    textColorPress: textColor
    textColorChecked: "#FFFFFF"

    iconColorChecked: "#FFFFFF"
    iconColorDisabled: "#D4D6D9"

    iconUrl: ""
    leftRightPadding: text === "" && iconUrl.toString() !== "" ? 0 : 16

    radius: checked ? 2 : hovered ? 2 : 0

    //TODO 无边框按钮的iconSize和有边框按钮的iconSize是不一致的
    icon.width: 24
    icon.height: 24
}
