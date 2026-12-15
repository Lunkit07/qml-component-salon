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

    property alias max: spinBox.to
    property alias min: spinBox.from
    property alias realValue: spinBox.value
    property alias stepSize: spinBox.stepSize

    property alias isFailText: spinBox.in_errBorderColor
    function setColorIsFail(isFail)
    {
        isFailText = isFail
    }

    property alias errorTipText: _errorTip.text
    property alias errorTipVisible: _errorTip.visible

    signal sig_increase();
    signal sig_decrease();
    signal sig_editingFinished(var text);
    signal sig_accepted(var text);
    signal sig_textEdited(var text);
    signal signalValueChanged(var text)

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
        LkIntSpinbox{
            id: spinBox
            Layout.fillWidth: true
            Layout.fillHeight: true
            bgColor: "#ffffff"
            LkToolTip{
                id:_errorTip
                visible: false
                y:spinBox.y+spinBox.height
            }
            onSig_increase: {
                control.sig_increase()
            }
            onSig_decrease: {
                control.sig_decrease()
            }
            onSig_editingFinished: function(text) {
                control.sig_editingFinished(text)
            }
            onSig_accepted: function(text) {
                control.sig_accepted(text)
            }
            onSig_textEdited: function(text) {
                control.sig_textEdited(text)
            }
            onSignalValueChanged: function(text){
                control.signalValueChanged(text)
            }
        }
    }

}
