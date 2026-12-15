import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

import LunkitUI
import LunkitUI.Controls

LkTextEdit {
    id: aff
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    hoverEnabled: true
    clip: true
    bottomPadding: 0
    topPadding: 0
    rightPadding: 28
    leftPadding: 30
    selectionColor: CustStyle.colorPrimary
    selectedTextColor: "white"
    selectByMouse: true
    property string searchIcon: "qrc:/LunkitUI/assets/icons/search.svg"
    placeholderText: "搜索"
    validator: RegularExpressionValidator {
        regularExpression: /^[^【】《》。、]{0,64}$/
    }

    onTextEdited: {
        text = text.replace(/[【】《》，。、！@#￥%……&*（）+!@#$%^&*()+]/g, "")
        doSearch()
    }

    verticalAlignment: Text.AlignVCenter
    font.pixelSize: CustStyle.fontSizeMid
    opacity: enabled ? 1 : 0.3

    property string focusBorderColor: CustStyle.colorPrimary
    property string borderColor: "#D1D5DD"
    property string disabledBorder: "#D4D6D9"
    property string bgColor: "#FFFFFF"
    property int editInterval: 150  // 编辑延时，避免输入过程中一直搜索

    // 搜索逻辑，外部收到后实现
    signal sig_doSearchHandle()

    function doSearch() {
        _serachTimer.restart()
    }

    Timer {
        id: _serachTimer
        interval: aff.editInterval
        onTriggered: {
            sig_doSearchHandle()
        }
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 32
        color: aff.enabled ? aff.bgColor : CustStyle.bgColorDisable
        radius: 4
        border.width: 1
        border.color: !aff.enabled ? aff.disabledBorder
                      : (aff.activeFocus ? aff.focusBorderColor
                         : (aff.hovered ? "#67ADFA" : aff.borderColor))

        LkImageBtn {
            id: searchBtn
            height: 16
            width: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 8

            iconNormal: searchIcon
            iconHovered: searchIcon
            iconChecked: searchIcon
            iconPress: searchIcon
            iconDisabled: searchIcon
            onClicked: {
                doSearch()
            }
        }
    }

    LkToolBtn {
        objectName: "LkSearchTextField_clearBtn"
        height: 18
        width: 18
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 6
        visible: aff.enabled && aff.text.length > 0 && (aff.activeFocus || aff.hovered)
        iconUrl: "qrc:/LunkitUI/assets/icons/searchClose.svg"
        icon.width: 12
        icon.height: 12
        onClicked: {
            aff.clear()
            doSearch()
        }
    }
}
