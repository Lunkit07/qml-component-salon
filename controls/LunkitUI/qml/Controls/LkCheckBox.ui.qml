import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import LunkitUI

T.CheckBox {
    id: control
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(
                        implicitBackgroundHeight + topInset + bottomInset,
                        implicitContentHeight + topPadding + bottomPadding,
                        implicitIndicatorHeight + topPadding + bottomPadding)

    property int checkBoxSize: 16
    // property int fontSize: 12;
    property color fontColor: CustStyle.textColorTitle
    property color fontColorDisabled: CustStyle.placeholderTextColor
    property real fontOpacity: 1

    property url indicatorCheckedIconPath: "qrc:/LunkitUI/assets/icons/checked.svg"
    property url indicatorCheckedDisableIconPath: "qrc:/LunkitUI/assets/icons/checkedDisable.svg"
    property url indicatorHoverUnCheckedIconPath: "qrc:/LunkitUI/assets/icons/hoverChecked.svg"
    property url indicatorUnCheckedIconPath: "qrc:/LunkitUI/assets/icons/unChecked.svg"
    property url indicatorUnCheckedDisableIconPath: "qrc:/LunkitUI/assets/icons/unCheckedDisable.svg"
    property url indicatorPartiallyCheckedIconPath: "qrc:/LunkitUI/assets/icons/PartiallyChecked.svg"
    property url indicatorPartiallyCheckedDisableIconPath: "qrc:/LunkitUI/assets/icons/PartiallyCheckedDisable.svg"

    //是否显示占位字符串
    property bool isShowText: false
    property string showText: ""
    property color showTextFontColor: CustStyle.placeholderTextColor

    //内部img
    property alias inner_img: _checkImg
    leftPadding: 0
    rightPadding: 0
    spacing: 8

    width: implicitWidth
    height: 32

    indicator: Item {
        anchors.fill: parent
        Image {
            id: _checkImg
            width: checkBoxSize
            height: checkBoxSize
            visible: isShowText === false
            x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding) : control.leftPadding
                              + (control.availableWidth - width) / 2
            y: control.topPadding + (control.availableHeight - height) / 2

            anchors.verticalCenter: parent.verticalCenter
            //            source: {
            //                if(control.checkState === Qt.Checked)
            //                {
            //                    return control.enabled ? indicatorCheckedIconPath : indicatorCheckedDisableIconPath
            //                }
            //                else if(control.checkState === Qt.Unchecked)
            //                {
            //                    return control.enabled ? control.hovered? indicatorHoverUnCheckedIconPath:indicatorUnCheckedIconPath : indicatorUnCheckedDisableIconPath
            //                }
            //                else{
            //                    return control.enabled ? indicatorPartiallyCheckedIconPath : indicatorPartiallyCheckedDisableIconPath
            //                }
            //            }
        }
        Text {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            font.pixelSize: CustStyle.fontSizeMid
            color: showTextFontColor
            visible: isShowText === true
            text: showText
        }
    }

    states: [
        State {
            when: control.checkState === Qt.Checked && control.enabled
            PropertyChanges {
                target: _checkImg
                source: control.indicatorCheckedIconPath
            }
        },
        State {
            when: control.checkState === Qt.Checked && !control.enabled
            PropertyChanges {

                target: _checkImg
                source: control.indicatorCheckedDisableIconPath
            }
        },
        State {
            when: control.checkState === Qt.Unchecked && control.enabled
                  && !control.hovered
            PropertyChanges {
                target: _checkImg
                source: control.indicatorUnCheckedIconPath
            }
        },
        State {
            when: control.checkState === Qt.Unchecked && !control.enabled
            PropertyChanges {
                target: _checkImg
                source: control.indicatorUnCheckedDisableIconPath
            }
        },
        State {
            when: control.checkState === Qt.PartiallyChecked && control.enabled
            PropertyChanges {
                target: _checkImg
                source: control.indicatorPartiallyCheckedIconPath
            }
        },
        State {
            when: control.checkState === Qt.PartiallyChecked && !control.enabled
            PropertyChanges {
                target: _checkImg
                source: control.indicatorPartiallyCheckedDisableIconPath
            }
        },
        State {
            when: control.hovered && control.enabled
                  && control.checkState === Qt.Unchecked
            PropertyChanges {
                target: _checkImg
                source: control.indicatorHoverUnCheckedIconPath
            }
        }
    ]

    contentItem: Text {
        // anchors.top: control.top
        // width: control.width - 30
        // height: control.height
        color: control.enabled ? fontColor : fontColorDisabled
        text: control.text
        font.pixelSize: CustStyle.fontSizeMid
        leftPadding: control.indicator
                     && !control.mirrored ? (_checkImg.visible ? checkBoxSize : 0)
                                            + control.spacing : 0
        rightPadding: control.indicator
                      && control.mirrored ? (_checkImg.visible ? checkBoxSize : 0)
                                            + control.spacing : 0

        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        opacity: fontOpacity
    }
}
