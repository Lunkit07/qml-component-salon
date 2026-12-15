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

    property alias decimals: doubleSpinbox.decimals
    property alias min: doubleSpinbox.from
    property alias max: doubleSpinbox.to
    property alias value: doubleSpinbox.value
    property alias stepSize: doubleSpinbox.stepSize
    property alias text: doubleSpinbox.text
    signal signalDoubleValueChanged(string currentText,string type)
    // property alias max: doubleSpinbox.max
    // property alias min: doubleSpinbox.min
    // property alias spbValue: doubleSpinbox.spbValue
    // property alias realValue: doubleSpinbox.realValue

    property alias isFailText: doubleSpinbox.isFailText
    function setColorIsFail(isFail)
    {
        isFailText = isFail
    }

    property alias errorTipText: doubleSpinbox.toolTipText
    property alias errorTipVisible: doubleSpinbox.toolTipVisible

    signal sig_increase();
    signal sig_decrease();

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
        LkDoubleSpinbox{
            id: doubleSpinbox
            Layout.fillWidth: true
            Layout.fillHeight: true
            bgColorDefault: "#ffffff"

            // LkToolTip{
            //     id:_errorTip
            //     visible: false
            //     y:doubleSpinbox.y+doubleSpinbox.height
            // }

            onSignalValueChanged: function(currentText,type)
            {
                signalDoubleValueChanged(currentText,type)
            }
            onSig_increase: {
                control.sig_increase()
            }
            onSig_decrease: {
                control.sig_decrease()
            }
        }
    }
}
