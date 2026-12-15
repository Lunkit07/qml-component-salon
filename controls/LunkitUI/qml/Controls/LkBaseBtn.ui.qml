import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQml
import QtQuick.Layouts

import LunkitUI

Button {
    id: _button
    height: 32
    implicitWidth: _label.implicitWidth + leftPadding + rightPadding
    implicitHeight: 32
    padding: 0
    topInset: 0
    bottomInset: 0
    rightInset: 0
    leftInset: 0
    spacing: 4

    focusPolicy: Qt.StrongFocus
    property int radius: 4

    property string textColor: "#FFFFFF"
    property string textColorHovered: "#FFFFFF"
    property string textColorPress: "#FFFFFF"
    property string textColorChecked: "#FFFFFF"
    property string textColorDisabled: "#BBBDBF"

    property string iconColor: "transparent"
    property string iconColorHovered: "transparent"
    property string iconColorPress: "transparent"
    property string iconColorChecked: "transparent"
    property string iconColorDisabled: "#BBBDBF"

    property string bgColorNormal: "transparent"
    property string bgColorHovered: "transparent"
    property string bgColorChecked: "transparent"
    property string bgColorPress: "transparent"
    property string bgColorDisabled: "transparent"

    property string borderColor: "transparent"
    property string borderColorHovered: "transparent"
    property string borderColorChecked: "transparent"
    property string borderColorPress: "transparent"
    property string borderColorDisabled: "transparent"
    property int    borderWidth: 1
    property url iconUrl: ""
    readonly property bool hasIcon: iconUrl.toString() !== ""
    property int leftRightPadding: 16

    property alias tipText: tip.text
    property alias tipObject: tip
    property string labelColor: !_button.enabled ? _button.textColorDisabled : _button.pressed ? _button.textColorPress : _button.checked ? _button.textColorChecked : _button.hovered ? _button.textColorHovered : _button.textColor
    property int paddingHorizontal: 32
    display: hasIcon ? Button.TextBesideIcon : Button.TextOnly

    icon.width: hasIcon ? 16 : 0
    icon.height: hasIcon ? 16 : 0

    icon.source: iconUrl
    icon.color: !_button.enabled ? _button.iconColorDisabled : _button.pressed ? _button.iconColorPress : _button.checked ? _button.iconColorChecked : _button.hovered ? _button.iconColorHovered : _button.iconColor

    font.pixelSize: CustStyle.fontSizeMid
    leftPadding: _button.leftRightPadding
    rightPadding: _button.leftRightPadding

    contentItem: IconLabel {
        id: _label
        spacing: _button.hasIcon ? _button.spacing : 0
        mirrored: _button.mirrored
        display: _button.display

        icon: _button.icon
        text: _button.text
        font: _button.font
        color: _button.labelColor
    }

    background: Rectangle {
        id: bgRect
        implicitWidth: _label.implicitWidth + _button.leftPadding + _button.rightPadding
        implicitHeight: 32
        radius: _button.radius

        color: !_button.enabled ? _button.bgColorDisabled : _button.pressed ? _button.bgColorPress : _button.checked ? _button.bgColorChecked : _button.hovered ? _button.bgColorHovered : _button.bgColorNormal

        border.width: _button.borderWidth
        border.color: !_button.enabled ? _button.borderColorDisabled : _button.pressed ? _button.borderColorPress : _button.checked ? _button.borderColorChecked : _button.hovered ? _button.borderColorHovered : _button.borderColor
    }

    LkToolTip {
        id: tip
        visible: _button.hovered && tip.text !== ""
    }
}
