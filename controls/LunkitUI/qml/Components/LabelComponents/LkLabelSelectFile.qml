import QtQuick

import QtQuick.Controls
import QtQml 
import QtQuick.Layouts

import Qt.labs.platform 1.1 as TPlat1

import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components

Rectangle{

    id: control
    implicitWidth: 300
    implicitHeight: 34
    property alias labelText: textLabel.text
    property alias labelHAlignment: textLabel.horizontalAlignment
    property alias labelPixelSize: textLabel.font.pixelSize
    property alias labelColor: textLabel.color
    property string title: qsTr("选择路径")
    property int labelWidth: 100

    property alias textFieldPlaceholderText: textField.placeholderText
    property alias textFieldText: textField.text

    property alias textFieldEnabled: textField.enabled

    property alias m_textField: textField

    signal sig_increase();
    signal sig_decrease();
    signal sig_editingFinished(var text);
    signal sig_accepted(var text);
    signal sig_textEdited(var text);

    color: "transparent"
    property var nameFilters: ["tsapp Files (*.tsapp)","All Files (*)"]

    property int layoutLRMargin: 16

    signal sig_selectPath(var path);

    RowLayout{
        anchors.fill: parent
        anchors.leftMargin: layoutLRMargin
        anchors.rightMargin: layoutLRMargin
        spacing: 0
        Label{
            id: textLabel
            Layout.preferredWidth : control.labelWidth
            Layout.fillHeight: true
            Layout.rightMargin: 0
            text: "text"
            color: "#6A7A8B"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            renderType: Text.QtRendering
        }

        LkFileSelector{
            id: textField
            Layout.fillHeight: true
            Layout.fillWidth: true
            projectDialog.title:control.title
            projectDialog.nameFilters: control.nameFilters
            onEditingFinished: {
                control.sig_selectPath(text)
            }
        }
    }
}
