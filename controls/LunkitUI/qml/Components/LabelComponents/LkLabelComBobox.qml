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

    property alias m_comboBox:combobox
    property alias comboCurrentIndex: combobox.currentIndex
    property alias comboCurrentText: combobox.currentText
    property alias comboModel:combobox.model

    signal comboboxActivated(var text,var index);
    signal comboboxCurrentTextChanged(var text,var index);
    signal comboboxCurrentIndexChanged(var text,var index);
    signal comboboxPressedChanged();

    color: "transparent"

    property alias comboFocusFlag: combobox.focus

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
        LkComboBox {
           id: combobox
           Layout.fillWidth: true
           Layout.fillHeight: true
           inputMethodHints: Qt.ImhDigitsOnly
           font.pixelSize: 14
           // displayTextHAlignment: Text.AlignLeft
           bgColor: "#FFFFFF"
           onCurrentTextChanged: {
               comboboxCurrentTextChanged(comboCurrentText,comboCurrentIndex)
           }
           onCurrentIndexChanged: {
               comboboxCurrentIndexChanged(comboCurrentText,comboCurrentIndex)
           }
           onActivated: {
               comboboxActivated(comboCurrentText,comboCurrentIndex)

               // 处理完activated后 设置 focus 属性为 false 移除焦点
               combobox.focus = false
           }
           onPressedChanged: {
                comboboxPressedChanged()
           }
       }
    }
}
