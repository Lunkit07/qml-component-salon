import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI
LkPopup {
    id: control
    // 图标
    property string iconUrl: CustStyle.questionIcon
    // 一级文本
    property string firstText: ""
    // 一级文本颜色
    property string firstTextColor: CustStyle.textColorEmphasis
    // 二级文本
    property string secondText: ""
    // 二级文本颜色
    property string secondTextColor: CustStyle.textColorEmphasis
    // 确认按钮文本
    property string confirmBtnText: qsTranslate("QObject","确认")
    // 取消按钮文本
    property string cancelBtnText: qsTranslate("QObject","取消")
    // 确认按钮显示
    property bool confirmBtnShow: true
    // 取消按钮显示
    property bool cancelBtnShow: true
    // 当前的显示状态 "ERROR"、"WARNING" 其余或空均为二次确认弹窗
    property string statusType

    titleFontPixelSize: CustStyle.fontSizeBig
    titleTextColor: CustStyle.textColorTitle
    titleFontWeight: 500
    titleIconUrl: ""

    contentBar: Rectangle {
        Row {
            anchors.fill: parent
            spacing: 20
            Image {
                id: icon
                width: 22
                height: 22
                visible: control.iconUrl !== ""
                source: control.iconUrl
            }
            Column {
                width: parent.width - icon.width - parent.spacing
                height: parent.height
                spacing: 15
                Text {
                    color: control.firstTextColor
                    font.pixelSize: CustStyle.fontSizeBig
                    font.weight: 500
                    text: control.firstText
                    wrapMode: Text.WordWrap
                    width: parent.width - icon.width - parent.spacing
                }

                Text {
                    color: control.secondTextColor
                    font.pixelSize: CustStyle.fontSizeMid
                    font.weight: 400
                    text: control.secondText
                }
            }
        }
    }
    bottomBar: Rectangle {
        RowLayout {
            anchors.fill: parent
            anchors.rightMargin: 16
            spacing: 8
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            LkSecondBtn {
                text: control.cancelBtnText
                visible: control.cancelBtnShow
                onClicked: {
                    control.close()
                    control.canceled()
                }
                leftPadding: 0
                rightPadding: 0
                Layout.preferredWidth: 60
                Layout.preferredHeight: 32
                radius: 4
            }

            LkPrimaryBtn {
                text: control.confirmBtnText
                visible: control.confirmBtnShow
                onClicked: {
                    control.close()
                    control.confirmed()
                }
                leftPadding: 0
                rightPadding: 0
                Layout.preferredWidth: 60
                Layout.preferredHeight: 32
                radius: 4
            }
        }
    }

    onCanceled: {

        control.close()
    }

    /*
    * status:string  "WARNING","ERROR"
    * title: 标题
    * firstText: 简述
    * secondText: 详细内容
    */
    function showPopup(status, title, firstText, secondText, confirmBtnText = qsTranslate("QObject","是"), cancelBtnText = qsTranslate("QObject","否")) {
        control.title = title
        control.firstText = firstText
        control.secondText = secondText

        if(status === "WARNING") {
            control.iconUrl =  CustStyle.warningIcon
            control.firstTextColor =  CustStyle.colorPopupWarning
            control.secondTextColor =  CustStyle.textColorEmphasis
            control.confirmBtnShow = true
            control.cancelBtnShow = false
            control.confirmBtnText = qsTranslate("QObject","确定")
        } else if(status === "ERROR") {
            control.iconUrl = CustStyle.errorIcon
            control.firstTextColor = CustStyle.colorPopupError
            control.secondTextColor = CustStyle.textColorEmphasis
            control.cancelBtnShow = false
            control.confirmBtnText = qsTranslate("QObject","确定")
        } else {//默认二次弹窗的风格
            control.confirmBtnText = confirmBtnText
            control.cancelBtnText = cancelBtnText
            control.confirmBtnShow = true
            control.cancelBtnShow = true
        }
        control.open()
    }
}

