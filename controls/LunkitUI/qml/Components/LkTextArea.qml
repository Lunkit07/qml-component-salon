import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Views

Rectangle {
    id: rootItem
    width: 200
    height: 32
    radius: 4
    border.width: 1
    property alias placeholderText: control.placeholderText
    property alias text: control.text
    property alias readOnly: control.readOnly
    property alias textArea: control
    property color bgColorDefault: "transparent"
    color: enabled ? bgColorDefault : CustStyle.bgColorDisable
    border.color: !enabled ? CustStyle.borderColorDisable :  control.activeFocus ? CustStyle.colorPrimary : (control.hovered || mouse.hovered) ? CustStyle.borderColorHovered : CustStyle.borderColorDisable

    HoverHandler{
        id: mouse
        acceptedDevices: PointerDevice.Mouse
    }

    Row{
        id: row
        anchors.fill: rootItem
        anchors.margins: 8
        spacing: 8
        LkScrollView{
            id: scrollView
            clip: true
            implicitWidth: rootItem.width - clearBtn.width - row.spacing - row.anchors.leftMargin - row.anchors.rightMargin
            implicitHeight: rootItem.height - row.anchors.topMargin - row.anchors.bottomMargin
            padding: 0
            anchors.margins: 0

            TextArea {
                id:control
                placeholderText: qsTr("Enter description")
                padding: 0
                placeholderTextColor: CustStyle.placeholderTextColor
                color: enabled ? CustStyle.textColorTitle : CustStyle.placeholderTextColor
                font.pixelSize: CustStyle.fontSizeMid
                renderType: Text.QtRendering
                width: parent.width
                height: implicitHeight
            }
        }
        LkToolBtn{
            id: clearBtn
            objectName: "LkTextArea_ClearBtn"
            implicitHeight: 12 + topPadding
            implicitWidth: 12
            height: 12 + topPadding
            width: visible ? 12 : 0
            padding: 0
            topPadding: 3
            iconUrl: "qrc:/LunkitUI/assets/icons/searchClose.svg"
            // 非禁用状态 且 有焦点或悬浮 且 可编辑(非只读)
            visible:control.enabled && (control.activeFocus||control.hovered||clearBtn.activeFocus||mouse.hovered) && !control.readOnly
            onClicked: {
                control.clear()
            }
        }
    }
}
