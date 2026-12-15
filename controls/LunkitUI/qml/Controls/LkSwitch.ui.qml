import QtQuick
import QtQuick.Controls
import LunkitUI

Switch {
    id: control
    font.pixelSize: 14
    spacing: 8
    leftPadding: 0
    //TODO 控制文本居左居右的属性
    property bool textAlignmentRight: false
    property color textcolor: CustStyle.textColorTitle

    checked: true

    property var indicatorW: 44
    property var indicatorH: 22
    indicator: Rectangle {
        id: indicatorRect
        implicitWidth: indicatorW
        implicitHeight: indicatorH
        x: textAlignmentRight ? control.width - width - control.rightPadding : control.leftPadding
        y: parent.height / 2 - height / 2
        radius: width > height ? height / 2 : width / 2
        //        color:{
        //            if(enabled)
        //                return control.checked? CustStyle.colorSwitchOpenBackgroundBtn : CustStyle.colorSwitchCloseBackgroundBtn
        //            else
        //                return control.checked? CustStyle.colorSwitchOpenBackgroundDisibledBtn : CustStyle.colorSwitchCloseBackgroundDisibledBtn
        //        }
        border.width: 0

        Rectangle {
            id: subRect
            x: control.checked ? parent.width - width - 2 : 2
            y: (parent.height - height) / 2
            width: indicatorRect.width > indicatorRect.height ? indicatorRect.height / 3
                                                                * 2 : indicatorRect.width / 3 * 2
            height: indicatorRect.width > indicatorRect.height ? indicatorRect.height / 3
                                                                 * 2 : indicatorRect.width / 3 * 2
            radius: width > height ? height / 2 : width / 2
            //            color:{
            //                if(enabled)
            //                    return control.checked?CustStyle.colorSwitchOpenCircleBtn: CustStyle.colorSwitchCloseCircleBtn
            //                else
            //                    return control.checked? CustStyle.colorSwitchOpenCircleDisibledBtn : CustStyle.colorSwitchCloseCircleDisibledBtn
            //            }
            border.width: 0
        }
    }

    states: [
        State {
            when: control.checked && control.enabled
            PropertyChanges {
                target: indicatorRect
                color: CustStyle.colorSwitchOpenBackgroundBtn
            }
            PropertyChanges {
                target: subRect
                color: CustStyle.colorSwitchOpenCircleBtn
            }
        },
        State {
            when: control.checked && !control.enabled
            PropertyChanges {
                target: indicatorRect
                color: CustStyle.colorSwitchOpenBackgroundDisibledBtn
            }
            PropertyChanges {
                target: subRect
                color: CustStyle.colorSwitchOpenCircleDisibledBtn
            }
        },
        State {
            when: !control.checked && control.enabled
            PropertyChanges {
                target: indicatorRect
                color: CustStyle.colorSwitchCloseBackgroundBtn
            }
            PropertyChanges {
                target: subRect
                color: CustStyle.colorSwitchCloseCircleBtn
            }
        },
        State {
            when: !control.checked && !control.enabled
            PropertyChanges {
                target: indicatorRect
                color: CustStyle.colorSwitchCloseBackgroundDisibledBtn
            }
            PropertyChanges {
                target: subRect
                color: CustStyle.colorSwitchCloseCircleDisibledBtn
            }
        }
    ]

    contentItem: Text {
        id: switchText
        text: control.text
        font: control.font
        opacity: enabled ? 1.0 : 0.3
        color: textcolor
        verticalAlignment: Text.AlignVCenter

        rightPadding: textAlignmentRight ? control.indicator.width + control.spacing : 0

        leftPadding: !textAlignmentRight ? control.indicator.width + control.spacing : 0
        renderType: Text.QtRendering
    }
}
