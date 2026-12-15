import QtQuick 2.15
import QtQuick.Controls 2.15
import Qt.labs.platform as TPlat1

import LunkitUI.Popup
import LunkitUI.Controls
import LunkitUI

LkTextEdit{
    id:_textEdit
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    placeholderText:"请选择文件"
    // readOnly: true
    rightPadding: 1+_Btn.width+10
    // leftPadding: 10
    property bool showErrorBorder: false
    property alias projectDialog: chooseProjectDialog

    Rectangle{
        width: 1
        height: parent.height - 2
        anchors.verticalCenter: parent.verticalCenter
        border.color: !enabled ? CustStyle.borderColorDisable : isFailText ? CustStyle.colorWarn : _textEdit.activeFocus ? CustStyle.colorPrimary : _textEdit.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        anchors.right: _Btn.left
        z:parent.z-1
    }

    LkToolBtn{
        id:_Btn
        width: 32
        height: 32
        icon.width: 16
        icon.height: 16
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        iconUrl:"qrc:/LunkitUI/assets/icons/folder.svg"
        bgColorHovered:"transparent"
        bgColorPress:"transparent"
        iconColorPress:"#0176F6"
        iconColorHovered: "#67ADFA"
        onClicked: chooseProjectDialog.open()
        z:parent.z+1
    }
    Rectangle{
        anchors.fill: parent
        color: "transparent"
        border.color: "#EB5E12"
        radius: 4
        visible:showErrorBorder
    }


    LkFileDialog{
        id:chooseProjectDialog
        objectName: "LkFileSelector_FileDialog"
        title: qsTr("选择路径")
        fileMode: TPlat1.FileDialog.OpenFile
        nameFilters: ["(*.json *.tsapp)"]
        onAccepted: {
            _textEdit.text = chooseProjectDialog.getLocalPath()
            _textEdit.editingFinished()
        }
    }

    LkToolTip{
        visible: _textEdit.hovered && _textEdit.enabled && _textEdit.text !== ""
        text: _textEdit.text
    }
}

