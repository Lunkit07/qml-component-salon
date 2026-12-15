import QtQuick
import QtQuick.Controls
import LunkitUI.Controls
import LunkitUI

LkMenuItem {
    id: control
    spacing: 8
    implicitHeight: 32
    checkable: true
    hoverSpacing: 0
    textCheckedColor: CustStyle.textColorTitle
    indicator: Rectangle {
        implicitWidth: 16
        implicitHeight: 16
        visible: control.checkable
        x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding) : control.leftPadding
                          + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        color: "transparent"
        Image {
            id: img
            anchors.fill: parent
            mirror: control.mirrored
            //            source: {
            //                if (control.checked) {
            //                } else {
            //                }
            //            }
        }
    }
    states: [
        State {
            when: control.checked && control.enabled
            PropertyChanges {
                target: img
                source: "qrc:/LunkitUI/assets/icons/checked.svg"
            }
        },
        State {
            when: control.checked && !control.enabled
            PropertyChanges {
                target: img
                source: "qrc:/LunkitUI/assets/icons/checkedDisable.svg"
            }
        },
        State {
            when: !control.checked && control.enabled
            PropertyChanges {
                target: img
                source: "qrc:/LunkitUI/assets/icons/unChecked.svg"
            }
        },
        State {
            when: !control.checked && !control.enabled
            PropertyChanges {
                target: img
                source: "qrc:/LunkitUI/assets/icons/unCheckedDisable.svg"
            }
        }
    ]
}
