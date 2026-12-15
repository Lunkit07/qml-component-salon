import QtQuick
import QtQuick.Controls
import LunkitUI

TextField {
    id: _textEdit
    property url iconUrl: ""
    property alias iconWidth: _icon.width
    property alias iconHeight: _icon.height
    property bool isFailText: false
    property alias bgColor: bg.color
    property alias bgBoederColor: bg.border.color

    property var bgColorDefault: "transparent"

    height: 32
    implicitWidth: 200
    implicitHeight: 32
    placeholderTextColor: CustStyle.placeholderTextColor
    placeholderText: "请输入文本"
    leftPadding: iconUrl.toString() === "" ? 12 : _icon.x + 12 + iconWidth
    rightPadding: 10

    color: enabled ? CustStyle.textColorTitle : CustStyle.placeholderTextColor
    font.pixelSize: CustStyle.fontSizeMid
    renderType: Text.QtRendering
    background: Rectangle {
        id: bg
        implicitWidth: 200
        implicitHeight: 32
        radius: 4
        border.width: 1
        color: enabled ? _textEdit.bgColorDefault : CustStyle.bgColorDisable
        border.color: !enabled ? CustStyle.borderColorDisable : isFailText ? CustStyle.colorWarn : _textEdit.activeFocus ? CustStyle.colorPrimary : _textEdit.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        Image {
            id: _icon
            x: 8
            y: (parent.height - height) / 2
            visible: iconUrl.toString() !== ""
            width: 16
            height: 16
            fillMode: Image.PreserveAspectFit
            source: iconUrl
        }
    }
}
