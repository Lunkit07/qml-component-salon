import QtQuick
import QtQuick.Controls
import QtQml
import QtQuick.Layouts

import LunkitUI
import LunkitUI.Controls

Rectangle{
    id: control
    implicitWidth: 300
    implicitHeight: 34
    property alias labelText: textLabel.text
    property alias labelHAlignment: textLabel.horizontalAlignment
    property alias labelPixelSize: textLabel.font.pixelSize
    property alias labelColor: textLabel.color
    property int labelWidth: 100


    property alias textField: inputField
    property alias textFieldText: inputField.text
    property alias textFieldPlaceholderText: inputField.placeholderText
    property alias textFieldReg: inputField.validator
    property alias textFieldAcceptableInput: inputField.acceptableInput
    property alias textFieldColor: inputField.color
    property alias textFieldPasswordCharacter: inputField.passwordCharacter
    property alias textFieldPasswordMaskDelay: inputField.passwordMaskDelay
    property alias textFieldEchoMode: inputField.echoMode
    property alias textFieldHAlignment: inputField.horizontalAlignment
    property alias textFieldReadOnly: inputField.readOnly

    property alias in_enabled: inputField.enabled
    property alias in_errBorderColor: inputField.isFailText

    signal sig_textFieldModified(var val)
    signal sig_textFieldTextChanged(var val)
    signal sig_textEdit(var val)

    property alias textFocusFlag: inputField.focus
    property alias textEnabledFlag: inputField.enabled

    property alias isFailText: inputField.isFailText
    function setColorIsFail(isFail)
    {
        isFailText = isFail
    }

    function filterSpecialCharacters(originStr){
        return originStr.replace("【", "")
        .replace("】", "")
        .replace("、", "")
        .replace("。", "")
        .replace("《", "")
        .replace("》", "")
    }

    property alias errorTipText: _errorTip.text
    property alias errorTipVisible: _errorTip.visible

    color: "transparent"
    RowLayout{
        anchors.fill: parent
        spacing: 6

        Label{
            id: textLabel
            Layout.preferredWidth : control.labelWidth
            Layout.fillHeight: true
            text: "text"
            color: "#6A7A8B"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }
        LkTextEdit {
            id: inputField
            Layout.fillWidth: true
            Layout.fillHeight: true
            inputMethodHints: Qt.ImhDigitsOnly
            font.pixelSize: 14
            color: "#3A4450"
            bgColor: "#FFFFFF"
            selectByMouse: true
            text: ""
            placeholderText: ""
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            focus: false
            onEditingFinished: {
                control.sig_textFieldModified(inputField.text)
            }
            onTextChanged: {
                sig_textFieldTextChanged(inputField.text)
            }
            onTextEdited: {
                sig_textEdit(inputField.text)
            }

            LkToolTip{
                id:_errorTip
                visible: false
                y:inputField.y+inputField.height
            }
        }
    }
}
