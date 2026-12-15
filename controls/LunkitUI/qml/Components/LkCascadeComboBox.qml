import QtQuick 2.15
import QtQuick.Controls 2.15

import LunkitUI
import LunkitUI.Controls

Button {
    id:control
    width: 200
    height: 32
    opacity: enabled ? 1:0.3
    property string bgColor: "transparent"
    property string placeholderText: "请选择"
    // 已选文本颜色；默认保持标题黑，调用方可按普通输入框样式覆盖。
    property color textColor: CustStyle.textColorTitle
    property alias popupCombox:popup

    signal sigClearBtnClicked()

    implicitWidth: 120
    implicitHeight: 32
    checked:popup.visible
    font.pixelSize: CustStyle.fontSize

    LkCascadeSelector{
        id:popup
        x: control.x
        y: control.height+1
    }

    Connections {
        target: popup
        function onSigActionChanged(actionJson){
            control.text = actionJson.name
        }
    }

    contentItem:Item{
        Text {
            id: displayText
            text: control.text === "" ? control.placeholderText : control.text
            font: control.font
            height: parent.height
            anchors.left: parent.left
            anchors.right: dropDownIcon.left
            anchors.rightMargin: 4
            color: (control.text === "" || !enabled) ? CustStyle.placeholderTextColor : control.textColor
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.textHorizontalAlignment
            elide: Text.ElideRight
            clip: true
            renderType: Text.QtRendering
            leftPadding: 4

            HoverHandler { id: displayHover }
        }
        LkToolTip {
            text: control.text
            visible: displayHover.hovered && control.text !== ""
                     && displayText.implicitWidth > displayText.width
        }
        Image {
            id: dropDownIcon
            width: 16
            height: 16
            x:control.contentItem.width - width
            anchors.verticalCenter: parent.verticalCenter
            source: {
                if (control.text === "") {
                    return popup.visible ? "qrc:/LunkitUI/assets/icons/ComboBoxUp.svg" : "qrc:/LunkitUI/assets/icons/ComboBoxDown.svg";
                } else {
                    return control.hovered || popup.visible ? "qrc:/LunkitUI/assets/icons/comboboxClose.png" : "qrc:/LunkitUI/assets/icons/ComboBoxDown.svg"
                }
            }            opacity: enabled ? 1 : 0.3
            TapHandler{
                enabled: control.currentIndex !== -1
                onTapped: {
                    control.text = ""
                    control.sigClearBtnClicked()
                }
            }
        }
    }

    onClicked:{
        showPopup()
    }

    background:Rectangle{
        radius: 4
        border.color: !control.enabled ? CustStyle.colorBorderDisabledBtn :
                                         control.checked ? CustStyle.colorPrimary :
                                                           control.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        border.width: 1

        color: control.enabled ? bgColor : CustStyle.bgColorDisable
    }

    function showPopup() {
        popup.open()
    }

}
