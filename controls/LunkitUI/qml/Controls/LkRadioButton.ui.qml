import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import LunkitUI

T.RadioButton {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(
                        implicitBackgroundHeight + topInset + bottomInset,
                        implicitContentHeight + topPadding + bottomPadding,
                        implicitIndicatorHeight + topPadding + bottomPadding)
    readonly property url icon_radioCheckedDisable: "qrc:/LunkitUI/assets/icons/radioCheckedDisable.svg"
    readonly property url icon_radioUncheckedDisable: "qrc:/LunkitUI/assets/icons/radioUncheckedDisable.svg"
    readonly property url icon_radioChecked: "qrc:/LunkitUI/assets/icons/radioChecked.svg"
    readonly property url icon_radioHover: "qrc:/LunkitUI/assets/icons/radioHover.svg"
    readonly property url icon_radioUnchecked: "qrc:/LunkitUI/assets/icons/radioUnchecked.svg"
    property color fontColor: CustStyle.textColorTitle
    property color fontColorDisabled: CustStyle.placeholderTextColor
    padding: 0
    spacing: 8
    font.pixelSize: 14

    indicator: Item {
        implicitWidth: 16
        implicitHeight: 16

        x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding) : control.leftPadding
                          + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2

        Image {
            id: img
            anchors.fill: parent
            anchors.verticalCenter: parent.verticalCenter
            //            source:{
            //                if (!control.enabled) {
            //                } else if (control.checked) {
            //                } else if (control.hovered) {
            //                } else {
            //                }
            //            }
            source: control.icon_radioUnchecked
        }
    }

    states: [
        State {
            when: control.checked && control.enabled
            PropertyChanges {
                target: img
                source: control.icon_radioChecked
            }
        },
        State {
            when: control.hovered && control.enabled
            PropertyChanges {

                target: img
                source: control.icon_radioHover
            }
        },
        State {
            when: control.checked && !control.enabled
            PropertyChanges {
                target: img
                source: control.icon_radioCheckedDisable
            }
        },
        State {
            when: !control.checked && !control.enabled
            PropertyChanges {
                target: img
                source: control.icon_radioUncheckedDisable
            }
        }
    ]

    contentItem: CheckLabel {
        leftPadding: control.indicator
                     && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator
                      && control.mirrored ? control.indicator.width + control.spacing : 0

        text: control.text
        font: control.font
        color: control.enabled ? fontColor : fontColorDisabled
    }
}
