import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Popup

LkTextEdit {
    id: _textEdit
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    placeholderText: selectFolder ? "请选择文件夹" : "请选择文件或文件夹"
    rightPadding: 1 + _Btn.width + 10
    leftPadding: 10
    property bool showErrorBorder: false
    property bool selectFolder: false

    Rectangle {
        width: 1
        height: parent.height - 2
        anchors.verticalCenter: parent.verticalCenter
        border.color: !enabled ? CustStyle.borderColorDisable : isFailText ? CustStyle.colorWarn : _textEdit.activeFocus ? CustStyle.colorPrimary : _textEdit.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        anchors.right: _Btn.left
        z: parent.z - 1
    }

    LkToolBtn {
        id: _Btn
        width: 32
        height: 32
        icon.width: 16
        icon.height: 16
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        iconUrl: "qrc:/LunkitUI/assets/icons/folder.svg"
        bgColorHovered: "transparent"
        bgColorPress: "transparent"
        iconColorPress: "#0176F6"
        iconColorHovered: "#67ADFA"
        onClicked: {
            if (_textEdit.selectFolder)
                chooseFolderDialog.open()
            else
                chooseFileDialog.open()
        }
        z: parent.z + 1
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: "#EB5E12"
        radius: 4
        visible: showErrorBorder
    }

    LkFileDialog {
        id: chooseFileDialog
        title: qsTr("选择文件")
        onAccepted: {
            _textEdit.text = chooseFileDialog.getLocalPath()
            _textEdit.editingFinished()
        }
    }

    FolderDialog {
        id: chooseFolderDialog
        title: qsTr("选择文件夹")
        onAccepted: {
            var str = chooseFolderDialog.selectedFolder.toString()
            var regStr = Qt.platform.os === "windows" ? "file:///" : "file://"
            _textEdit.text = str.replace(regStr, "")
            _textEdit.editingFinished()
        }
    }

    LkToolTip {
        visible: _textEdit.hovered && _textEdit.enabled && _textEdit.text !== ""
        text: _textEdit.text
    }
}
