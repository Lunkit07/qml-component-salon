import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import LunkitUI
Rectangle {
    id: root
    height: 32
    implicitWidth: 180
    implicitHeight: 32
    property var bgColorDefault: "transparent"
    property bool isFailText: false
    property string showColor: "#000000"

    signal sig_colorChange(var color)

    focus: colorDialog.visible


    radius: 4
    border.width: 1
    color: enabled ? root.bgColorDefault : CustStyle.bgColorDisable
    border.color: !enabled ? CustStyle.borderColorDisable :
                  isFailText ? CustStyle.colorWarn :
                  root.focus ? CustStyle.colorPrimary :
                  hoverHandler.hovered ? CustStyle.borderColorHovered :
                  CustStyle.borderColorDisable
    MouseArea{
        anchors.fill: parent
        onClicked: {
            if(colorDialog.visible){
                colorDialog.close()
            }
            else{
                colorDialog.selectedColor = root.showColor
                colorDialog.open()
            }
        }
    }

    HoverHandler{
        id: hoverHandler
    }

    Rectangle {
        id: rectColor
        width: 64
        height: 24
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        color: root.showColor
    }

    Label{
        anchors.left: rectColor.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.showColor
        color: CustStyle.placeholderTextColor
        font.pixelSize: CustStyle.fontSizeMid
    }

    ColorDialog{
        id: colorDialog
        onAccepted: {
            sig_colorChange(colorDialog.selectedColor.toString())
        }
    }
}
