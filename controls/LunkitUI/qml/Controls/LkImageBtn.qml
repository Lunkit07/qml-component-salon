import QtQuick 
import QtQuick.Controls 
import QtQml 
import QtQuick.Layouts

//纯图片
Button {
    id: button
    height: 32
    width: 32
    padding: 0
    topInset: 0
    bottomInset: 0
    rightInset: 0
    leftInset: 0

    property string iconNormal: ""
    property string iconHovered: ""
    property string iconChecked: ""
    property string iconPress: ""
    property string iconDisabled: ""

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

    property int imgRotation: 0

    property int radius:2

    background: Rectangle{
        implicitWidth: parent.width
        implicitHeight: parent.height
        radius: button.radius
        color:  !button.enabled ? button.bgColorDisabled:
                 button.pressed ? button.bgColorPress:
                 button.checked ? button.bgColorChecked:
                 button.hovered ? button.bgColorHovered: button.bgColorNormal
        border.width: 1
        border.color:  !button.enabled ? button.borderColorDisabled :
                        button.pressed ? button.borderColorPress :
                        button.checked ? button.borderColorChecked:
                        button.hovered ? button.borderColorHovered: button.borderColor

        Image {
            objectName: "LkImageBtn_Image"
            anchors.centerIn: parent
            source:!button.enabled ? button.iconDisabled :
                    button.pressed ? button.iconPress :
                    button.checked ? button.iconChecked:
                    button.hovered ? button.iconHovered:button.iconNormal
            rotation: imgRotation
        }
    }
}
